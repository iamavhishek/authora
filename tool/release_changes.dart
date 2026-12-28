// Lists commits since the last release, with git SHAs, for writing a changelog.
//
//   dart run tool/release_changes.dart                  # since latest v* tag
//   dart run tool/release_changes.dart --since v1.0.1   # since any ref/sha
//   dart run tool/release_changes.dart --format json    # for agents/scripts
//   dart run tool/release_changes.dart --out changes.md
//
// Baseline: the latest `v*` tag reachable from HEAD. Tag each release
// (`git tag -a v1.0.1 -m "Authora 1.0.1"`) so the next run starts there.
import 'dart:convert';
import 'dart:io';

const _sep = '\x1e'; // record separator between commits
const _fld = '\x1f'; // field separator inside a commit

class Commit {
  Commit(
    this.sha,
    this.shortSha,
    this.date,
    this.author,
    this.subject,
    this.body,
  );
  final String sha, shortSha, date, author, subject, body;
  final files = <Map<String, Object?>>[];
  int get added => files.fold(0, (a, f) => a + (f['added'] as int));
  int get removed => files.fold(0, (a, f) => a + (f['removed'] as int));

  static final _type = RegExp(r'^(\w+)(\([^)]*\))?(!)?:\s*(.*)$');
  String get type =>
      _type.firstMatch(subject)?.group(1)?.toLowerCase() ?? 'other';
  String get scope {
    final s = _type.firstMatch(subject)?.group(2);
    return s == null ? '' : s.substring(1, s.length - 1);
  }

  bool get breaking =>
      _type.firstMatch(subject)?.group(3) != null ||
      body.contains('BREAKING CHANGE');
  String get title => _type.firstMatch(subject)?.group(4) ?? subject;

  Map<String, Object?> toJson() => {
    'sha': sha,
    'short_sha': shortSha,
    'date': date,
    'author': author,
    'type': type,
    if (scope.isNotEmpty) 'scope': scope,
    'breaking': breaking,
    'subject': subject,
    if (body.trim().isNotEmpty) 'body': body.trim(),
    'insertions': added,
    'deletions': removed,
    'files': files,
  };
}

String _git(List<String> args) {
  final r = Process.runSync('git', args, stdoutEncoding: utf8);
  if (r.exitCode != 0) {
    stderr.writeln('git ${args.join(' ')} failed:\n${r.stderr}');
    exit(2);
  }
  return (r.stdout as String).trim();
}

String? _latestTag() {
  final r = Process.runSync('git', [
    'describe',
    '--tags',
    '--abbrev=0',
    '--match',
    'v*',
    'HEAD',
  ]);
  return r.exitCode == 0 ? (r.stdout as String).trim() : null;
}

String _pubspecVersion(String ref) {
  final r = Process.runSync('git', ['show', '$ref:pubspec.yaml']);
  if (r.exitCode != 0) return '?';
  final m = RegExp(
    r'^version:\s*(\S+)',
    multiLine: true,
  ).firstMatch(r.stdout as String);
  return m?.group(1) ?? '?';
}

List<Commit> _commits(String range) {
  final out = _git([
    'log',
    range,
    '--no-merges',
    '--numstat',
    '--format=$_sep%H$_fld%h$_fld%as$_fld%an$_fld%s$_fld%b$_fld',
  ]);
  final commits = <Commit>[];
  for (final rec in out.split(_sep).where((r) => r.trim().isNotEmpty)) {
    final f = rec.split(_fld);
    final c = Commit(f[0], f[1], f[2], f[3], f[4], f[5]);
    for (final line in f[6].split('\n').where((l) => l.trim().isNotEmpty)) {
      final p = line.split('\t');
      if (p.length < 3) continue;
      c.files.add({
        'path': p[2],
        'added': int.tryParse(p[0]) ?? 0, // binary files report '-'
        'removed': int.tryParse(p[1]) ?? 0,
      });
    }
    commits.add(c);
  }
  return commits;
}

const _order = [
  ['feat', 'Features'],
  ['fix', 'Fixes'],
  ['perf', 'Performance'],
  ['refactor', 'Refactors'],
  ['docs', 'Docs'],
  ['test', 'Tests'],
  ['build', 'Build'],
  ['ci', 'CI'],
  ['chore', 'Chores'],
  ['style', 'Style'],
];

String _markdown(String base, String head, List<Commit> commits) {
  final b = StringBuffer()
    ..writeln('# Changes since $base')
    ..writeln()
    ..writeln('- Range: `$base..$head` (${commits.length} commits)')
    ..writeln(
      '- pubspec version: `${_pubspecVersion(base)}` -> '
      '`${_pubspecVersion('HEAD')}`',
    )
    ..writeln('- Uncommitted changes are NOT included; commit first.')
    ..writeln();
  final known = _order.map((e) => e[0]).toSet();
  final groups = <String, List<Commit>>{};
  for (final c in commits) {
    groups
        .putIfAbsent(known.contains(c.type) ? c.type : 'other', () => [])
        .add(c);
  }
  for (final e in [
    ..._order,
    ['other', 'Other (unprefixed)'],
  ]) {
    final list = groups[e[0]];
    if (list == null) continue;
    b.writeln('## ${e[1]}');
    for (final c in list) {
      final scope = c.scope.isEmpty ? '' : '**${c.scope}:** ';
      final brk = c.breaking ? ' **BREAKING**' : '';
      b.writeln(
        '- `${c.shortSha}` $scope${c.title}$brk '
        '(+${c.added}/-${c.removed}, ${c.files.length} files, ${c.date})',
      );
      final body = c.body.trim();
      if (body.isNotEmpty) {
        for (final l in body.split('\n')) {
          b.writeln('  > $l');
        }
      }
    }
    b.writeln();
  }
  // Hot spots: most-touched paths, to spot themes.
  final touched = <String, int>{};
  for (final c in commits) {
    for (final f in c.files) {
      touched.update(f['path'] as String, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  final top = touched.entries.toList()
    ..sort((a, z) => z.value.compareTo(a.value));
  b.writeln('## Most-touched files');
  for (final e in top.take(10)) {
    b.writeln('- ${e.value}x `${e.key}`');
  }
  b
    ..writeln()
    ..writeln(
      'Inspect a commit: `git show <sha>`; '
      'whole range: `git diff $base..$head --stat`.',
    );
  return b.toString();
}

void main(List<String> argv) {
  String? since, out;
  var format = 'md';
  for (var i = 0; i < argv.length; i++) {
    switch (argv[i]) {
      case '--since':
        since = argv[++i];
      case '--format':
        format = argv[++i];
      case '--out':
        out = argv[++i];
      default:
        stderr.writeln(
          'usage: release_changes.dart [--since REF] '
          '[--format md|json] [--out FILE]',
        );
        exit(64);
    }
  }
  since ??= _latestTag();
  if (since == null) {
    stderr.writeln(
      'No v* tag found. Tag the release baseline first, e.g.\n'
      '  git tag -a v1.0.1 -m "Authora 1.0.1" <sha>\n'
      'or pass --since <ref>.',
    );
    exit(1);
  }
  final head = _git(['rev-parse', '--short', 'HEAD']);
  final commits = _commits('$since..HEAD');
  final text = format == 'json'
      ? const JsonEncoder.withIndent('  ').convert({
          'base': since,
          'base_version': _pubspecVersion(since),
          'head': head,
          'head_version': _pubspecVersion('HEAD'),
          'commits': commits.map((c) => c.toJson()).toList(),
        })
      : _markdown(since, head, commits);
  if (out != null) {
    File(out).writeAsStringSync('$text\n');
    stderr.writeln('wrote $out (${commits.length} commits)');
  } else {
    stdout.writeln(text);
  }
}
