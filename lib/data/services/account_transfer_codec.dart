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
    var source = content.replaceAll('\r\n', '\n');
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

  String _html(List<AuthenticatorAccount> accounts) {
    const escape = HtmlEscape();
    final output = StringBuffer('''<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; img-src data:; base-uri 'none'">
<title>Authora account export</title><style>
body{font:16px system-ui,sans-serif;margin:0;background:#f3f4f6;color:#17202c}
main{max-width:960px;margin:auto;padding:32px}h1{font-size:28px}p{overflow-wrap:anywhere}
.warning{padding:16px;border:1px solid #ab491d;border-radius:12px;background:#fff5eb}
.accounts{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,280px),1fr));gap:16px;margin-top:24px}
article{background:white;border:1px solid #dce0e5;border-radius:16px;padding:24px;break-inside:avoid}
h2{font-size:20px;margin:0 0 8px}svg{width:200px;height:200px;max-width:100%;display:block;margin:24px auto}
.account{color:#45566c;margin:0}.tags{font-size:13px}.notes{white-space:pre-wrap;font-size:14px}
@media print{body{background:white}main{padding:0}article{border-radius:0}.warning{background:white}}
</style></head><body><main><h1>Authora account export</h1>
<p class="warning">Private backup: these QR codes contain your enrollment keys. Anyone with this file can generate your codes. Keep it safe. Stored PINs are not included. HTML cannot be imported into Authora.</p>
<div class="accounts">''');
    for (final account in accounts) {
      output.write(
        '<article><h2>${escape.convert(account.issuer)}</h2>'
        '<p class="account">${escape.convert(account.label)}</p>'
        '${_svg(AuthenticatorRepository.enrollmentUriForAccount(account))}'
        '<p>${escape.convert(account.kind.toUpperCase())}</p>'
        '<p class="tags">${escape.convert(account.tags.join(' · '))}</p>'
        '<p class="notes">${escape.convert(account.notes)}</p></article>',
      );
    }
    output.write('</div></main></body></html>');
    return output.toString();
  }

  String _svg(String uri) {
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
    return '<svg xmlns="http://www.w3.org/2000/svg" role="img" aria-label="Enrollment QR code" '
        'viewBox="0 0 $side $side" shape-rendering="crispEdges">'
        '<rect width="$side" height="$side" fill="white"/>'
        '<path d="$path" fill="black"/></svg>';
  }
}
