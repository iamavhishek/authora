import 'dart:convert';

import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/services/account_transfer_codec.dart';
import 'package:auth_app/data/services/enrollment_parser.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr/qr.dart';

void main() {
  const codec = AccountTransferCodec();
  final demo = codec.demo();

  test('Authora extension and legacy Tokn SQL backups remain compatible', () {
    expect(TransferFormat.authora.extension, 'authora');
    expect(TransferFormat.authora.mimeType, 'application/vnd.authora.backup');
    final legacy = codec
        .encode(demo, TransferFormat.sql)
        .replaceFirst('-- Authora backup v1', '-- Tokn backup v1');
    expect(codec.decode(legacy, TransferFormat.sql).accounts, demo.accounts);
  });

  test('text export writes one encoded enrollment URI per account', () {
    final accounts = [
      demo.accounts.single.copyWith(
        issuer: 'Example & service',
        label: 'नाम user@example.com',
        notes: 'First line\nSecond line',
        tags: ['Work', 'Personal'],
        storedPin: '1234',
      ),
      demo.accounts.single.copyWith(
        id: 'hotp',
        config: const HotpConfig(
          algorithm: HashAlgorithm.sha256,
          digits: 8,
          counter: 42,
        ),
      ),
    ];
    final text = codec.encode(
      AccountTransfer(accounts, []),
      TransferFormat.txt,
    );
    final lines = const LineSplitter().convert(text);
    expect(lines, hasLength(2));
    for (var index = 0; index < lines.length; index++) {
      expect(lines[index], startsWith('otpauth://'));
      final uri = Uri.parse(lines[index]);
      final metadata = jsonDecode(uri.queryParameters['codeDisplay']!) as Map;
      expect(metadata['note'], accounts[index].notes);
      expect(metadata['tags'], accounts[index].tags);
      expect(metadata['position'], index);
      expect(metadata['trashed'], false);
      expect(uri.queryParameters.containsKey('pin'), false);
      final parsed = const EnrollmentParser().parse(lines[index]);
      expect(parsed.failure, isNull);
      expect(parsed.draft!.account.issuer, accounts[index].issuer);
      expect(parsed.draft!.account.label, accounts[index].label);
      expect(parsed.draft!.account.secret, accounts[index].secret);
      expect(
        parsed.draft!.account.config.toJson(),
        accounts[index].config.toJson(),
      );
    }
    expect(TransferFormat.txt.extension, 'txt');
    expect(TransferFormat.txt.mimeType, 'text/plain');
  });

  for (final format in [TransferFormat.json, TransferFormat.sql]) {
    test('${format.name} round trips metadata and counters', () {
      final accounts = [
        demo.accounts.single.copyWith(
          issuer: "O'Brien <service>",
          label: 'नाम@example.com',
          notes: "Line one\n'); DROP TABLE tokn_accounts; --\nLine three",
        ),
        demo.accounts.single.copyWith(
          id: 'hotp',
          config: const HotpConfig(
            algorithm: HashAlgorithm.sha256,
            digits: 8,
            counter: 987654321,
          ),
        ),
      ];
      final backup = AccountTransfer(accounts, ['Personal', 'Unused tag']);
      final restored = codec.decode(codec.encode(backup, format), format);
      expect(restored.accounts, accounts);
      expect(restored.tags, backup.tags);
    });

    test('${format.name} strips stored PINs but keeps mOTP parameters', () {
      final account = demo.accounts.single.copyWith(
        secret: '0123456789abcdef',
        storedPin: '1234',
        config: const MotpConfig(
          pinPolicy: MotpPinPolicy.stored,
          hasStoredPin: true,
        ),
      );
      final encoded = codec.encode(AccountTransfer([account], []), format);
      final restored = codec.decode(encoded, format).accounts.single;
      expect(restored.storedPin, isNull);
      expect((restored.config as MotpConfig).hasStoredPin, isFalse);
      expect(
        (restored.config as MotpConfig).pinPolicy,
        MotpPinPolicy.askEveryTime,
      );
      expect(encoded, isNot(contains('storedPin')));
    });

    test(
      '${format.name} empty account list retains independent tag catalog',
      () {
        final backup = AccountTransfer([], ['Unused']);
        final restored = codec.decode(codec.encode(backup, format), format);
        expect(restored.accounts, isEmpty);
        expect(restored.tags, ['Unused']);
      },
    );
  }

  test('HTML escapes names and notes and renders the exact enrollment QR', () {
    final account = demo.accounts.single.copyWith(
      issuer: '<script>alert(1)</script>',
      label: '<img onerror="bad">',
      notes: '<iframe>do not execute</iframe>',
    );
    final html = codec.encode(
      AccountTransfer([account], []),
      TransferFormat.html,
    );
    expect(html, contains('&lt;script&gt;'));
    expect(html, isNot(contains('<script>')));
    expect(html, isNot(contains('<iframe>')));
    expect(html, contains('Content-Security-Policy'));
    final qr = QrImage(
      QrCode(
        payload: QrPayload.fromString(
          AuthenticatorRepository.enrollmentUriForAccount(account),
        ),
      ),
    );
    final expected = <String>{};
    for (var r = 0; r < qr.moduleCount; r++) {
      for (var c = 0; c < qr.moduleCount; c++) {
        if (qr.isDark(r, c)) expected.add('M${c + 4} ${r + 4}h1v1h-1z');
      }
    }
    final actual = RegExp(r'M\d+ \d+h1v1h-1z')
        .allMatches(html)
        .map((match) => match.group(0)!)
        .toSet();
    expect(actual, expected);
    expect(
      () => codec.decode(html, TransferFormat.html),
      throwsFormatException,
    );
  });

  test(
    'SQL rejects arbitrary SQL and extra commands rather than executing it',
    () {
      final sql = codec.encode(demo, TransferFormat.sql);
      for (final input in [
        'SELECT * FROM accounts;',
        '$sql\nDROP TABLE tokn_accounts;',
        sql.replaceFirst('tokn-backup', 'other-backup'),
        sql.replaceFirst('Example service', 'Different name'),
        sql.substring(0, sql.length - 3),
      ]) {
        expect(
          () => codec.decode(input, TransferFormat.sql),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'JSON rejects unbranded data, newer formats and extra credential fields',
    () {
      final original = jsonDecode(
        codec.encode(demo, TransferFormat.json),
      ) as Map<String, dynamic>;
      final invalid = <Map<String, dynamic>>[
        {'accounts': []},
        {...original, 'format': 'other'},
        {...original, 'version': 2},
        {...original, 'version': 1.0},
        {...original, 'unexpected': true},
      ];
      for (final value in invalid) {
        expect(
          () => codec.decode(jsonEncode(value), TransferFormat.json),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'JSON rejects invalid account and config values without exposing keys',
    () {
      final changes = <void Function(Map<String, dynamic>)>[
        (a) => a['secret'] = 'PRIVATE INVALID KEY',
        (a) => a['storedPin'] = '1234',
        (a) => a['schemaVersion'] = 3,
        (a) => a['deletedAt'] = '2026-01-01T00:00:00.000Z',
        (a) => a['createdAt'] = 'invalid date',
        (a) => a['tags'] = [false],
        (a) => a['notes'] = 42,
        (a) => (a['config'] as Map)['digits'] = 6.0,
        (a) => (a['config'] as Map)['periodSeconds'] = -1,
        (a) => (a['config'] as Map)['algorithm'] = 'sha999',
        (a) => (a['config'] as Map)['unexpected'] = true,
        (a) => (a['config'] as Map).remove('periodSeconds'),
      ];
      for (final change in changes) {
        final data = jsonDecode(
          codec.encode(demo, TransferFormat.json),
        ) as Map<String, dynamic>;
        change((data['accounts'] as List).single as Map<String, dynamic>);
        expect(
          () => codec.decode(jsonEncode(data), TransferFormat.json),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'safe message',
              AccountTransferCodec.invalidFile,
            ),
          ),
        );
      }
    },
  );

  test('rejects duplicate IDs, excessive counts and large inputs', () {
    final data = jsonDecode(
      codec.encode(demo, TransferFormat.json),
    ) as Map<String, dynamic>;
    final account = (data['accounts'] as List).single;
    data['accounts'] = [account, account];
    expect(
      () => codec.decode(jsonEncode(data), TransferFormat.json),
      throwsFormatException,
    );
    data['accounts'] = List.filled(1001, account);
    expect(
      () => codec.decode(jsonEncode(data), TransferFormat.json),
      throwsFormatException,
    );
    expect(
      () => codec.decode(
        ' ' * (AccountTransferCodec.maxBytes + 1),
        TransferFormat.json,
      ),
      throwsFormatException,
    );
  });
}
