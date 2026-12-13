import 'dart:convert';

import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/domain/models/account_transfer.dart';
import 'package:authora/domain/models/authenticator_account.dart';
import 'package:authora/domain/models/authenticator_config.dart';
import 'package:authora/domain/models/hash_algorithm.dart';
import 'package:qr/qr.dart';

class AccountTransferCodec {
  const AccountTransferCodec();

  static const maxBytes = 5 * 1024 * 1024;
  static const maxAccounts = 1000;
  static const maxNotes = 10000;
  static const maxIdLength = 256;
  static const _sqlHeader =
      '-- Authora backup v1\n'
      'CREATE TABLE tokn_metadata (format TEXT NOT NULL, version INTEGER NOT NULL, tags_json TEXT NOT NULL);\n'
      'CREATE TABLE tokn_accounts (name TEXT NOT NULL, account TEXT NOT NULL, data_json TEXT NOT NULL);\n';
  static const invalidFile =
      'Use a valid Authora .authora, JSON or SQL export (version 1).';

  AccountTransfer demo() => AccountTransfer(
    [
      AuthenticatorAccount(
        id: 'demo-account',
        issuer: 'Example service',
        label: 'you@example.com',
        // Public RFC test key. Never use the demo key for a real account.
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        config: const TotpConfig(
          algorithm: HashAlgorithm.sha1,
          digits: 6,
          periodSeconds: 30,
        ),
        createdAt: DateTime.utc(2026),
        tags: const ['Personal'],
        notes:
            'DEMO ONLY: replace the example key with your own enrollment key.',
      ),
    ],
    ['Personal', 'Work'],
  );

  Map<String, dynamic> _record(AuthenticatorAccount account) =>
      account.copyWith(clearDeletedAt: true).toJson();

  Map<String, dynamic> _envelope(AccountTransfer backup) => {
    'format': 'tokn-backup',
    'version': 1,
    'tags': backup.tags,
    'accounts': backup.accounts.map(_record).toList(),
  };

  /// Rejects a backup that [decode] would refuse, before any format is
  /// written. This keeps a backup created here restorable by Authora.
  void validateForExport(AccountTransfer backup) {
    if (backup.accounts.length > maxAccounts) {
      throw const FormatException(
        'A backup can hold at most 1,000 accounts.',
      );
    }
    for (final account in backup.accounts) {
      if (account.notes.length > maxNotes) {
        throw FormatException(
          'Notes for account ${account.issuer} (${account.label}) are too '
          'long. Notes can be at most 10,000 characters.',
        );
      }
      if (account.id.length > maxIdLength) {
        throw const FormatException('An account ID is too long to export.');
      }
    }
    final encoded = utf8.encode(jsonEncode(_envelope(backup)));
    if (encoded.length > maxBytes) {
      throw const FormatException(
        'The backup is too large. Keep it under 5 MB.',
      );
    }
  }

  String encode(AccountTransfer backup, TransferFormat format) {
    final records = backup.accounts.map(_record).toList();
    final envelope = _envelope(backup);
    switch (format) {
      case TransferFormat.authora:
        throw const FormatException(
          'Use password encryption for .authora files.',
        );
      case TransferFormat.json:
        return const JsonEncoder.withIndent('  ').convert(envelope);
      case TransferFormat.sql:
        final output = StringBuffer(_sqlHeader)
          ..writeln(
            "INSERT INTO tokn_metadata VALUES ('tokn-backup', 1, ${_sqlString(jsonEncode(backup.tags))});",
          );
        for (final record in records) {
          output.writeln(
            'INSERT INTO tokn_accounts VALUES '
            '(${_sqlString(record['issuer'] as String)}, '
            '${_sqlString(record['label'] as String)}, '
            '${_sqlString(jsonEncode(record))});',
          );
        }
        return output.toString();
      case TransferFormat.html:
        return _html(backup.accounts);
      case TransferFormat.txt:
        final output = StringBuffer();
        for (var index = 0; index < backup.accounts.length; index++) {
          final account = backup.accounts[index];
          final uri = Uri.parse(
            AuthenticatorRepository.enrollmentUriForAccount(account),
          );
          output.writeln(
            uri.replace(
              queryParameters: {
                ...uri.queryParameters,
                'codeDisplay': jsonEncode({
                  'pinned': false,
                  'trashed': false,
                  'lastUsedAt': 0,
                  'tapCount': 0,
                  'tags': account.tags,
                  'note': account.notes,
                  'position': index,
                  'iconSrc': 'customIcon',
                  'iconID': '',
                }),
              },
            ),
          );
        }
        return output.toString();
    }
  }

  AccountTransfer decode(String content, TransferFormat format) {
    try {
      if (utf8.encode(content).length > maxBytes) {
        throw const FormatException(invalidFile);
      }
      if (format == TransferFormat.html || format == TransferFormat.txt) {
        throw const FormatException(invalidFile);
      }
      final Object? raw = format == TransferFormat.json
          ? jsonDecode(content)
          : _decodeSql(content);
      if (raw is! Map<String, dynamic> ||
          !_keys(raw, {'format', 'version', 'tags', 'accounts'}) ||
          raw['format'] != 'tokn-backup' ||
          raw['version'] is! int ||
          raw['version'] != 1 ||
          raw['accounts'] is! List) {
        throw const FormatException(invalidFile);
      }
      final tags = _tags(raw['tags']);
      final records = raw['accounts'] as List;
      if (records.length > maxAccounts) {
        throw const FormatException(invalidFile);
      }
      final ids = <String>{};
      final accounts = <AuthenticatorAccount>[];
      for (final record in records) {
        if (record is! Map<String, dynamic> ||
            !_keys(record, {
              'schemaVersion',
              'id',
              'issuer',
              'label',
              'secret',
              'config',
              'createdAt',
              'deletedAt',
              'tags',
              'notes',
              if (record.containsKey('iconSlug')) 'iconSlug',
            }) ||
            record['schemaVersion'] is! int ||
            record['schemaVersion'] != 2 ||
            record['deletedAt'] != null ||
            record['id'] is! String ||
            (record['id'] as String).length > 256 ||
            !ids.add(record['id'] as String) ||
            record['notes'] is! String ||
            (record['notes'] as String).length > 10000) {
          throw const FormatException(invalidFile);
        }
        _tags(record['tags']);
        final config = record['config'];
        if (config is! Map<String, dynamic>) {
          throw const FormatException(invalidFile);
        }
        final account = AuthenticatorAccount.fromJson(record);
        if (account.config is LegacyConfig) {
          // Removed legacy kinds are dropped from old backups.
          continue;
        }
        // Require the explicit canonical configuration, not permissive legacy
        // defaults, coerced numbers, unknown fields or stored-PIN flags.
        if (jsonEncode(config) != jsonEncode(account.config.toJson())) {
          // JSON key order is irrelevant.
          final canonical = account.config.toJson();
          if (!_keys(config, canonical.keys.toSet()) ||
              canonical.entries.any(
                (entry) =>
                    config[entry.key] != entry.value ||
                    config[entry.key].runtimeType != entry.value.runtimeType,
              )) {
            throw const FormatException(invalidFile);
          }
        }
        SecureAccountStore.validateAccount(account);
        accounts.add(account);
      }
      return AccountTransfer(accounts, tags);
    } catch (_) {
      // Never include untrusted input, keys or parser details in UI/log errors.
      throw const FormatException(invalidFile);
    }
  }

  static bool _keys(Map<String, dynamic> map, Set<String> keys) =>
      map.length == keys.length && map.keys.every(keys.contains);

  static List<String> _tags(Object? raw) {
    if (raw is! List ||
        raw.length > 1000 ||
        raw.any(
          (tag) => tag is! String || tag.trim().isEmpty || tag.length > 64,
        )) {
      throw const FormatException(invalidFile);
    }
    return List<String>.from(raw);
  }

  static String _sqlString(String value) => "'${value.replaceAll("'", "''")}'";

  Map<String, dynamic> _decodeSql(String content) {
    // This parser recognizes only our data statements. No SQL is executed.
    // Normalize line endings only for files whose statements were re-saved with
    // CRLF (e.g. by a Windows editor). A raw CR+LF inside a quoted value of an
    // untouched export must survive, or the record would no longer match its
    // own JSON copy.
    var source =
        content.startsWith('-- Authora backup v1\r\n') ||
            content.startsWith('-- Tokn backup v1\r\n')
        ? content.replaceAll('\r\n', '\n')
        : content;
    // Preserve imports from the previous app name without changing records.
    if (source.startsWith('-- Tokn backup v1\n')) {
      source =
          '-- Authora backup v1\n${source.substring('-- Tokn backup v1\n'.length)}';
    }
    if (!source.startsWith(_sqlHeader)) {
      throw const FormatException(invalidFile);
    }
    var offset = _sqlHeader.length;
    List<String> row(String prefix, int columns) {
      if (!source.startsWith(prefix, offset)) {
        throw const FormatException(invalidFile);
      }
      offset += prefix.length;
      final values = <String>[];
      for (var i = 0; i < columns; i++) {
        if (i > 0) {
          if (!source.startsWith(', ', offset)) {
            throw const FormatException(invalidFile);
          }
          offset += 2;
        }
        if (!source.startsWith("'", offset)) {
          throw const FormatException(invalidFile);
        }
        offset++;
        final value = StringBuffer();
        var closed = false;
        while (offset < source.length) {
          final char = source[offset++];
          if (char == "'") {
            if (source.startsWith("'", offset)) {
              offset++;
              value.write("'");
            } else {
              closed = true;
              break;
            }
          } else {
            value.write(char);
          }
        }
        if (!closed) throw const FormatException(invalidFile);
        values.add(value.toString());
      }
      if (!source.startsWith(');', offset)) {
        throw const FormatException(invalidFile);
      }
      offset += 2;
      if (source.startsWith('\n', offset)) offset++;
      return values;
    }

    final metadata = row(
      "INSERT INTO tokn_metadata VALUES ('tokn-backup', 1, ",
      1,
    );
    final records = <Map<String, dynamic>>[];
    while (offset < source.length &&
        source.substring(offset).trim().isNotEmpty) {
      if (records.length >= maxAccounts) {
        throw const FormatException(invalidFile);
      }
      final fields = row('INSERT INTO tokn_accounts VALUES (', 3);
      final record = jsonDecode(fields[2]);
      if (record is! Map<String, dynamic> ||
          record['issuer'] != fields[0] ||
          record['label'] != fields[1]) {
        throw const FormatException(invalidFile);
      }
      records.add(record);
    }
    return {
      'format': 'tokn-backup',
      'version': 1,
      'tags': jsonDecode(metadata.single),
      'accounts': records,
    };
  }

  static const _escape = HtmlEscape(HtmlEscapeMode.element);
  static const _attrEscape = HtmlEscape(HtmlEscapeMode.attribute);

  String _html(List<AuthenticatorAccount> accounts) {
    final count = accounts.length;
    final countLabel = count == 1 ? '1 account' : '$count accounts';
    final output = StringBuffer('''<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="light dark">
<meta name="robots" content="noindex,nofollow">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; img-src data:; base-uri 'none'">
<title>Authora · Account export</title><style>
:root{color-scheme:light dark;--bg:#f3f5f7;--glow:#dff3ea;--panel:#fff;--panel-soft:#f8fafb;--ink:#17202c;--muted:#5d6b7a;--line:#dde3e9;--accent:#0b8f64;--accent-strong:#087a55;--accent-soft:#e7f5ef;--warning:#a34d05;--warning-soft:#fff6e9;--warning-line:#f0c58f;--shadow:0 1px 2px rgba(15,23,42,.05),0 16px 40px rgba(15,23,42,.07);--radius:22px}
@media (prefers-color-scheme:dark){:root{--bg:#0d1218;--glow:#0f2a22;--panel:#161d25;--panel-soft:#1b232c;--ink:#f1f4f7;--muted:#a2adba;--line:#2a3541;--accent:#41d39a;--accent-strong:#2bbd86;--accent-soft:#122a22;--warning:#f9c46b;--warning-soft:#2a2113;--warning-line:#5b4721;--shadow:0 1px 2px rgba(0,0,0,.35),0 20px 50px rgba(0,0,0,.28)}}
*{box-sizing:border-box}html{-webkit-text-size-adjust:100%}
body{margin:0;min-height:100vh;font:16px/1.6 ui-sans-serif,system-ui,-apple-system,"Segoe UI",Roboto,"Helvetica Neue",Arial,sans-serif;color:var(--ink);background:radial-gradient(70rem 35rem at 8% -12%,var(--glow),transparent 60%),radial-gradient(50rem 30rem at 100% 0%,var(--accent-soft),transparent 55%),var(--bg);-webkit-font-smoothing:antialiased;text-rendering:optimizeLegibility}
.page{width:min(1120px,100%);margin:0 auto;padding:56px 28px 72px}
.top{padding:0 0 32px}
.brand{display:flex;align-items:center;gap:12px;font-weight:700;letter-spacing:-.01em}
.mark{display:grid;place-items:center;width:38px;height:38px;border-radius:12px;background:linear-gradient(145deg,var(--accent),var(--accent-strong));color:#fff;font-weight:800;font-size:18px;box-shadow:0 8px 20px rgba(11,143,100,.25)}
.eyebrow{margin:28px 0 8px;font-size:12px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:var(--accent)}
h1{margin:0;font-size:clamp(34px,5vw,48px);line-height:1.05;letter-spacing:-.035em}
.lede{max-width:56ch;margin:14px 0 0;color:var(--muted);font-size:17px}
.meta{display:flex;flex-wrap:wrap;gap:8px;margin-top:20px}
.chip{display:inline-flex;align-items:center;gap:6px;padding:6px 11px;border:1px solid var(--line);border-radius:999px;background:var(--panel);color:var(--muted);font-size:12px;font-weight:600}
.warning{display:flex;gap:14px;align-items:flex-start;margin:0 0 36px;padding:18px 20px;border:1px solid var(--warning-line);border-radius:18px;background:var(--warning-soft);color:var(--warning)}
.warning-mark{display:grid;place-items:center;flex:0 0 auto;width:28px;height:28px;border-radius:50%;background:var(--warning);color:var(--warning-soft);font-weight:800;font-size:15px}
.warning h2{margin:0 0 4px;font-size:15px;line-height:1.35;color:var(--warning)}
.warning p{margin:0;font-size:14px;line-height:1.55;color:var(--ink);opacity:.82}
.section-head{display:flex;align-items:baseline;justify-content:space-between;gap:16px;margin:0 0 14px}
.section-head h2{margin:0;font-size:13px;font-weight:700;letter-spacing:.12em;text-transform:uppercase;color:var(--muted)}
.count{font-size:12px;font-weight:600;color:var(--muted)}
.accounts{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:20px}
.account{display:flex;flex-direction:column;background:var(--panel);border:1px solid var(--line);border-radius:var(--radius);padding:22px;box-shadow:var(--shadow);break-inside:avoid;transition:transform .18s ease,box-shadow .18s ease}
.account-head{display:flex;align-items:flex-start;justify-content:space-between;gap:12px}
.identity{min-width:0}
h3{margin:0;font-size:19px;line-height:1.3;letter-spacing:-.015em;overflow-wrap:anywhere}
.account-label{margin:3px 0 0;color:var(--muted);font-size:14px;overflow-wrap:anywhere}
.kind{flex:0 0 auto;padding:4px 9px;border-radius:999px;background:var(--accent-soft);color:var(--accent-strong);font-size:11px;font-weight:800;letter-spacing:.08em}
.qr{display:grid;place-items:center;margin:20px 0 16px;padding:16px;border:1px solid var(--line);border-radius:18px;background:#fff}
.qr svg{width:190px;height:190px;max-width:100%;display:block}
.scan{margin:10px 0 0;text-align:center;color:#66727f;font-size:12px;font-weight:600}
.facts{display:grid;grid-template-columns:repeat(auto-fit,minmax(0,1fr));gap:8px;margin:0 0 14px;padding:12px;border-radius:14px;background:var(--panel-soft);border:1px solid var(--line)}
.facts div{min-width:0}
.facts dt{margin:0;color:var(--muted);font-size:10px;font-weight:700;letter-spacing:.08em;text-transform:uppercase}
.facts dd{margin:2px 0 0;font-size:13px;font-weight:600;overflow-wrap:anywhere}
.tags{display:flex;flex-wrap:wrap;gap:6px;margin:0 0 12px;padding:0;list-style:none}
.tags li{padding:4px 9px;border-radius:999px;border:1px solid var(--line);background:var(--panel-soft);color:var(--muted);font-size:12px}
.notes{margin-top:auto;padding-top:12px;border-top:1px solid var(--line)}
.notes h4{margin:0 0 4px;color:var(--muted);font-size:10px;font-weight:700;letter-spacing:.08em;text-transform:uppercase}
.notes p{margin:0;white-space:pre-wrap;overflow-wrap:anywhere;font-size:13px;color:var(--muted)}
.empty{grid-column:1/-1;margin:0;padding:28px;border:1px dashed var(--line);border-radius:var(--radius);text-align:center;color:var(--muted)}
.foot{margin-top:40px;padding-top:18px;border-top:1px solid var(--line);color:var(--muted);font-size:12px}
.foot p{margin:0}
@media (hover:hover){.account:hover{transform:translateY(-2px);box-shadow:0 2px 4px rgba(15,23,42,.06),0 22px 54px rgba(15,23,42,.12)}}
@media (max-width:640px){.page{padding:32px 16px 48px}.accounts{grid-template-columns:1fr;gap:14px}h1{font-size:34px}.account{padding:18px;border-radius:18px}.qr svg{width:170px;height:170px}}
@media (prefers-reduced-motion:reduce){*{transition:none!important}}
@media print{:root{color-scheme:light;--bg:#fff;--panel:#fff;--panel-soft:#fff;--ink:#111;--muted:#444;--line:#ccc;--accent:#0b6b4d;--accent-strong:#0b6b4d;--accent-soft:#fff;--shadow:none;--warning-soft:#fff;--warning-line:#bbb;--warning:#7a3a00}body{background:#fff}.page{width:100%;max-width:none;padding:0}.top{padding:0 0 18px}.mark{box-shadow:none}.accounts{grid-template-columns:repeat(2,minmax(0,1fr));gap:10px}.account{padding:14px;border-radius:10px}.qr{margin:12px 0 10px;padding:10px;border-radius:10px}.qr svg{width:140px;height:140px}.facts{padding:8px;margin-bottom:8px}.foot{display:none}}
</style></head><body><div class="page">
<header class="top">
  <div class="brand"><span class="mark" aria-hidden="true">A</span><span>Authora</span></div>
  <p class="eyebrow">Private account backup</p>
  <h1>Account export</h1>
  <p class="lede">Scan a QR code with Authora to restore that account on a device.</p>
  <div class="meta"><span class="chip">$countLabel</span><span class="chip">HTML · unencrypted</span></div>
</header>
<aside class="warning" role="note">
  <span class="warning-mark" aria-hidden="true">!</span>
  <div>
    <h2>Private backup</h2>
    <p>These QR codes contain your enrollment keys. Anyone with this file can generate your codes. Keep it safe. Stored PINs are not included. HTML cannot be imported into Authora.</p>
  </div>
</aside>
<section aria-labelledby="accounts-title">
  <div class="section-head"><h2 id="accounts-title">Accounts</h2><span class="count">$countLabel</span></div>
  <div class="accounts">
''');
    if (accounts.isEmpty) {
      output.write('<p class="empty">No accounts in this export.</p>');
    }
    for (final account in accounts) {
      output.write(_accountCard(account));
    }
    output.write('''  </div>
</section>
<footer class="foot"><p>Generated by Authora. Keep this unencrypted file private.</p></footer>
</div></body></html>''');
    return output.toString();
  }

  String _accountCard(AuthenticatorAccount account) {
    final label = account.label.trim();
    final labelMarkup = label.isEmpty
        ? ''
        : '<p class="account-label">${_escape.convert(account.label)}</p>';
    final description = label.isEmpty
        ? 'Enrollment QR code for ${account.issuer}'
        : 'Enrollment QR code for ${account.issuer} (${account.label})';
    final qr = _svg(
      AuthenticatorRepository.enrollmentUriForAccount(account),
      _attrEscape.convert(description),
    );
    final facts = _facts(account);
    final factsMarkup = facts.isEmpty
        ? ''
        : '<dl class="facts">${facts.map((fact) => '<div><dt>${_escape.convert(fact.$1)}</dt><dd>${_escape.convert(fact.$2)}</dd></div>').join()}</dl>';
    final tags = account.tags.where((tag) => tag.trim().isNotEmpty);
    final tagsMarkup = tags.isEmpty
        ? ''
        : '<ul class="tags" aria-label="Tags">${tags.map((tag) => '<li>${_escape.convert(tag)}</li>').join()}</ul>';
    final notesMarkup = account.notes.trim().isEmpty
        ? ''
        : '<section class="notes"><h4>Notes</h4><p>${_escape.convert(account.notes)}</p></section>';
    return '<article class="account">'
        '<header class="account-head"><div class="identity">'
        '<h3>${_escape.convert(account.issuer)}</h3>$labelMarkup</div>'
        '<span class="kind">${_escape.convert(account.kind.toUpperCase())}</span>'
        '</header>'
        '<div class="qr">$qr<p class="scan">Scan with Authora</p></div>'
        '$factsMarkup$tagsMarkup$notesMarkup'
        '</article>';
  }

  List<(String, String)> _facts(AuthenticatorAccount account) =>
      switch (account.config) {
        TotpConfig(:final algorithm, :final digits, :final periodSeconds) => [
          ('Algorithm', algorithm.wireName.toUpperCase()),
          ('Digits', '$digits'),
          ('Period', '${periodSeconds}s'),
        ],
        HotpConfig(:final algorithm, :final digits, :final counter) => [
          ('Algorithm', algorithm.wireName.toUpperCase()),
          ('Digits', '$digits'),
          ('Counter', '$counter'),
        ],
        SteamConfig(:final periodSeconds) => [
          ('Format', 'Steam Guard'),
          ('Period', '${periodSeconds}s'),
        ],
        LegacyConfig() => const [],
      };

  String _svg(String uri, String label) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(uri)));
    final side = image.moduleCount + 8;
    final path = StringBuffer();
    for (var row = 0; row < image.moduleCount; row++) {
      for (var col = 0; col < image.moduleCount; col++) {
        if (image.isDark(row, col)) {
          path.write('M${col + 4} ${row + 4}h1v1h-1z');
        }
      }
    }
    return '<svg xmlns="http://www.w3.org/2000/svg" role="img" aria-label="$label" '
        'viewBox="0 0 $side $side" shape-rendering="crispEdges">'
        '<rect width="$side" height="$side" fill="white"/>'
        '<path d="$path" fill="black"/></svg>';
  }
}
