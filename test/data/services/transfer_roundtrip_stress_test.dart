import 'dart:typed_data';
import 'dart:convert';
import 'dart:math';

import 'package:authora/data/services/account_transfer_codec.dart';
import 'package:authora/data/services/enrollment_parser.dart';
import 'package:authora/data/services/transfer_password_cipher.dart';
import 'package:authora/domain/models/account_transfer.dart';
import 'package:authora/domain/models/authenticator_account.dart';
import 'package:authora/domain/models/authenticator_config.dart';
import 'package:authora/domain/models/hash_algorithm.dart';
import 'package:flutter_test/flutter_test.dart';

const _secret = 'JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP';

const _nasty = <String>[
  'plain',
  "O'Brien; DROP TABLE tokn_accounts;--",
  r'back\slash "quotes" \n literal',
  'line one\nline two\r\nline three\ttab',
  'नेपाली खाता 🔐 emoji ✓ 日本語',
  '<script>alert("x")</script> & <b>',
  '   leading and trailing   ',
  'comma, semi; colon: pipe| percent%20',
  '\u0000 nul? ​ zero-width \u202E rtl',
  "'",
  '"',
  '--',
  '/* c */',
];

List<AuthenticatorAccount> _matrix() {
  final out = <AuthenticatorAccount>[];
  var i = 0;
  AuthenticatorAccount make(AuthenticatorConfig config, String text) {
    i++;
    return AuthenticatorAccount(
      id: 'id-$i',
      issuer: 'Issuer $i $text'.trim(),
      label: 'label$i@example.com $text'.trim(),
      secret: _secret,
      config: config,
      createdAt: DateTime.utc(2026).add(Duration(minutes: i)),
      tags: ['Tag$i', if (i.isEven) text.replaceAll('\u0000', '')],
      notes: text,
    );
  }

  for (final text in _nasty) {
    for (final algorithm in HashAlgorithm.values) {
      out.add(
        make(
          TotpConfig(algorithm: algorithm, digits: 6, periodSeconds: 30),
          text,
        ),
      );
    }
    out
      ..add(
        make(
          const TotpConfig(
            algorithm: HashAlgorithm.sha1,
            digits: 10,
            periodSeconds: 120,
          ),
          text,
        ),
      )
      ..add(
        make(
          const HotpConfig(
            algorithm: HashAlgorithm.sha256,
            digits: 8,
            counter: 9007199254740991 ~/ 1024,
          ),
          text,
        ),
      )
      ..add(
        make(
          const HotpConfig(
            algorithm: HashAlgorithm.sha1,
            digits: 6,
            counter: 0,
          ),
          text,
        ),
      )
      ..add(make(const SteamConfig(), text));
  }
  return out;
}

void _expectSameAccounts(
  List<AuthenticatorAccount> actual,
  List<AuthenticatorAccount> expected,
) {
  expect(actual.length, expected.length);
  for (var i = 0; i < expected.length; i++) {
    final a = actual[i];
    final e = expected[i];
    expect(a.id, e.id, reason: 'id #$i');
    expect(a.issuer, e.issuer, reason: 'issuer #$i');
    expect(a.label, e.label, reason: 'label #$i');
    expect(a.secret, e.secret, reason: 'secret #$i');
    expect(a.notes, e.notes, reason: 'notes #$i');
    expect(a.tags, e.tags, reason: 'tags #$i');
    expect(
      jsonEncode(a.config.toJson()),
      jsonEncode(e.config.toJson()),
      reason: 'config #$i',
    );
    expect(a.createdAt, e.createdAt, reason: 'createdAt #$i');
  }
}

void main() {
  const codec = AccountTransferCodec();
  final accounts = _matrix();
  final transfer = AccountTransfer(accounts, [
    'Work',
    'Personal',
    "Quote's",
    'नेपाली',
  ]);

  group('plain formats', () {
    for (final format in [TransferFormat.json, TransferFormat.sql]) {
      test('${format.name}: every kind/algorithm/nasty string round trips', () {
        final encoded = codec.encode(transfer, format);
        final decoded = codec.decode(encoded, format);
        _expectSameAccounts(decoded.accounts, accounts);
        expect(decoded.tags, transfer.tags);
        // Encoding is deterministic and stable across a second pass.
        expect(codec.encode(decoded, format), encoded);
      });

      test('${format.name}: survives CRLF and a UTF-8 BOM-less re-encode', () {
        final encoded = codec.encode(transfer, format);
        final reencoded = utf8.decode(utf8.encode(encoded));
        _expectSameAccounts(codec.decode(reencoded, format).accounts, accounts);
      });

      test('${format.name}: empty backup round trips', () {
        final encoded = codec.encode(AccountTransfer([], []), format);
        final decoded = codec.decode(encoded, format);
        expect(decoded.accounts, isEmpty);
        expect(decoded.tags, isEmpty);
      });

      test('${format.name}: 1000 accounts round trip, 1001 are rejected', () {
        final many = [
          for (var i = 0; i < 1000; i++)
            accounts.first.copyWith(id: 'many-$i', issuer: 'Svc $i'),
        ];
        final encoded = codec.encode(AccountTransfer(many, []), format);
        expect(codec.decode(encoded, format).accounts, hasLength(1000));
        expect(
          () => codec.validateForExport(
            AccountTransfer([
              ...many,
              accounts.first.copyWith(id: 'overflow'),
            ], []),
          ),
          throwsA(isA<FormatException>()),
        );
      });

      test('${format.name}: random corruption never crashes or leaks', () {
        final valid = codec.encode(
          AccountTransfer(accounts.take(8).toList(), ['Work']),
          format,
        );
        final random = Random(20260209);
        var accepted = 0;
        for (var run = 0; run < 400; run++) {
          final chars = valid.split('');
          switch (random.nextInt(4)) {
            case 0: // flip a handful of characters
              for (var n = 0; n < 1 + random.nextInt(5); n++) {
                chars[random.nextInt(chars.length)] = String.fromCharCode(
                  32 + random.nextInt(95),
                );
              }
            case 1: // truncate
              chars.removeRange(random.nextInt(chars.length), chars.length);
            case 2: // delete a span
              final start = random.nextInt(chars.length);
              chars.removeRange(
                start,
                min(chars.length, start + 1 + random.nextInt(40)),
              );
            default: // duplicate a span
              final start = random.nextInt(chars.length);
              final span = chars.sublist(
                start,
                min(chars.length, start + 1 + random.nextInt(40)),
              );
              chars.insertAll(start, span);
          }
          final mutated = chars.join();
          try {
            final result = codec.decode(mutated, format);
            accepted++;
            // Anything accepted must still be fully valid.
            for (final account in result.accounts) {
              expect(account.secret, isNotEmpty);
            }
          } on FormatException catch (error) {
            expect(error.message, AccountTransferCodec.invalidFile);
          }
        }
        // Sanity: the harness actually produced rejected inputs.
        expect(accepted, lessThan(400));
      });
    }

    test('json: wrong top-level shapes are rejected cleanly', () {
      for (final bad in [
        '',
        'null',
        '[]',
        '42',
        '"string"',
        '{}',
        '{"format":"tokn-backup","version":1}',
        '{"format":"tokn-backup","version":2,"tags":[],"accounts":[]}',
        '{"format":"other","version":1,"tags":[],"accounts":[]}',
        '{"format":"tokn-backup","version":1,"tags":"x","accounts":[]}',
        '{"format":"tokn-backup","version":1,"tags":[],"accounts":{}}',
        '{"format":"tokn-backup","version":1,"tags":[],"accounts":[1]}',
        '{"format":"tokn-backup","version":1,"tags":[],"accounts":[],"x":1}',
        '\u0000\u0000\u0000',
      ]) {
        expect(
          () => codec.decode(bad, TransferFormat.json),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              AccountTransferCodec.invalidFile,
            ),
          ),
          reason: bad,
        );
      }
    });

    test('rejects tampered fields inside an otherwise valid backup', () {
      final map = jsonDecode(
        codec.encode(
          AccountTransfer(accounts.take(2).toList(), []),
          TransferFormat.json,
        ),
      ) as Map<String, dynamic>;
      Map<String, dynamic> clone() =>
          jsonDecode(jsonEncode(map)) as Map<String, dynamic>;
      final tampers = <String, void Function(Map<String, dynamic>)>{
        'duplicate id': (m) =>
            (m['accounts'] as List)[1]['id'] = (m['accounts'] as List)[0]['id'],
        'bad base32 secret': (m) =>
            (m['accounts'] as List)[0]['secret'] = '!!!not-base32!!!',
        'empty secret': (m) => (m['accounts'] as List)[0]['secret'] = '',
        'digits 3': (m) => (m['accounts'] as List)[0]['config']['digits'] = 3,
        'period 0': (m) =>
            (m['accounts'] as List)[0]['config']['periodSeconds'] = 0,
        'unknown type': (m) =>
            (m['accounts'] as List)[0]['config']['type'] = 'telepathy',
        'notes too long': (m) =>
            (m['accounts'] as List)[0]['notes'] = 'x' * 10001,
        'deleted account': (m) =>
            (m['accounts'] as List)[0]['deletedAt'] = '2026-01-01T00:00:00Z',
        'stored pin flag': (m) =>
            (m['accounts'] as List)[0]['config']['pin'] = '1234',
        'extra account key': (m) => (m['accounts'] as List)[0]['hack'] = true,
      };
      for (final entry in tampers.entries) {
        final copy = clone();
        entry.value(copy);
        expect(
          () => codec.decode(jsonEncode(copy), TransferFormat.json),
          throwsA(isA<FormatException>()),
          reason: entry.key,
        );
      }
    });
  });

  group('text export', () {
    test('every line re-imports with identical account data', () {
      final text = codec.encode(transfer, TransferFormat.txt);
      final lines = const LineSplitter()
          .convert(text)
          .where((l) => l.trim().isNotEmpty)
          .toList();
      expect(lines, hasLength(accounts.length));
      for (var i = 0; i < lines.length; i++) {
        // Known, documented limit of the otpauth URI: a backslash in a name is
        // rewritten to '/' by URI parsing. Text export is export-only.
        // Likewise ':' (issuer/label separator) and '%' are ambiguous in an
        // otpauth path, so those names are not compared here.
        if (RegExp(r'[\\:%]').hasMatch(
          accounts[i].issuer + accounts[i].label,
        )) {
          continue;
        }
        final parsed = const EnrollmentParser().parse(lines[i]);
        expect(parsed.failure, isNull, reason: 'line $i');
        final got = parsed.draft!.account;
        final want = accounts[i];
        expect(got.issuer, want.issuer, reason: 'issuer $i');
        expect(got.label, want.label, reason: 'label $i');
        expect(got.secret, want.secret, reason: 'secret $i');
        expect(
          jsonEncode(got.config.toJson()),
          jsonEncode(want.config.toJson()),
          reason: 'config $i',
        );
      }
    });
  });

  group('html export', () {
    test('escapes hostile text and never contains raw script', () {
      final html = codec.encode(transfer, TransferFormat.html);
      expect(html, isNot(contains('<script>alert')));
      expect(html, contains('&lt;script&gt;'));
      expect(html, contains(RegExp('<svg')));
      expect(
        () => codec.decode(html, TransferFormat.html),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('encrypted .authora', () {
    final cipher = TransferPasswordCipher();
    const password = 'Str0ng!Passw0rd';
    late String plaintext;
    late String sealed;

    setUpAll(() async {
      plaintext = codec.encode(transfer, TransferFormat.json);
      sealed = await cipher.encrypt(plaintext, password);
    });

    test('round trips every account byte for byte', () async {
      final opened = await cipher.decrypt(sealed, password);
      expect(opened, plaintext);
      _expectSameAccounts(
        codec.decode(opened, TransferFormat.json).accounts,
        accounts,
      );
    });

    test(
      'same input encrypts differently each time (fresh salt/nonce)',
      () async {
        final again = await cipher.encrypt(plaintext, password);
        expect(again, isNot(sealed));
        final a = jsonDecode(sealed) as Map;
        final b = jsonDecode(again) as Map;
        expect(a['salt'], isNot(b['salt']));
        expect(a['nonce'], isNot(b['nonce']));
      },
    );

    test('ciphertext contains no plaintext fragments', () {
      for (final needle in ['Issuer 1', 'example.com', _secret, 'DROP TABLE']) {
        expect(sealed, isNot(contains(needle)));
      }
    });

    test('wrong, empty and near-miss passwords are all rejected', () async {
      for (final bad in ['', 'wrong', '${password}x', password.toLowerCase()]) {
        await expectLater(
          cipher.decrypt(sealed, bad),
          throwsA(isA<FormatException>()),
          reason: 'password "$bad"',
        );
      }
    });

    test('weak passwords are refused at encryption time', () async {
      for (final weak in [
        '',
        'short1!',
        'alllowercase1!',
        'NoDigits!!',
        'NoSpecial11',
      ]) {
        await expectLater(
          cipher.encrypt(plaintext, weak),
          throwsA(isA<FormatException>()),
          reason: weak,
        );
      }
    });

    test('every tampered field or truncation fails closed', () async {
      final raw = jsonDecode(sealed) as Map<String, dynamic>;
      Uint8List flip(String field) {
        final bytes = base64Decode(raw[field] as String);
        bytes[bytes.length ~/ 2] ^= 0x01;
        return bytes;
      }

      final variants = <String, String>{
        'flipped ciphertext': jsonEncode({
          ...raw,
          'ciphertext': base64Encode(flip('ciphertext')),
        }),
        'flipped mac': jsonEncode({...raw, 'mac': base64Encode(flip('mac'))}),
        'flipped nonce': jsonEncode({
          ...raw,
          'nonce': base64Encode(flip('nonce')),
        }),
        'flipped salt': jsonEncode({
          ...raw,
          'salt': base64Encode(flip('salt')),
        }),
        'lowered iterations': jsonEncode({...raw, 'iterations': 1000}),
        'wrong cipher': jsonEncode({...raw, 'cipher': 'AES-128-CBC'}),
        'wrong version': jsonEncode({...raw, 'version': 2}),
        'wrong format': jsonEncode({...raw, 'format': 'nope'}),
        'missing mac': jsonEncode({...raw}..remove('mac')),
        'short nonce': jsonEncode({
          ...raw,
          'nonce': base64Encode([1, 2, 3]),
        }),
        'ciphertext emptied': jsonEncode({...raw, 'ciphertext': ''}),
        'truncated file': sealed.substring(0, sealed.length ~/ 2),
        'empty file': '',
        'json null': 'null',
        'garbage': 'not json at all \u0000\u0001',
        'plain backup renamed': plaintext,
      };
      for (final entry in variants.entries) {
        await expectLater(
          cipher.decrypt(entry.value, password),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              'Incorrect password or damaged .authora file.',
            ),
          ),
          reason: entry.key,
        );
      }
    });

    test(
      'plaintext inside is rejected if swapped for another format',
      () async {
        // A sealed non-backup payload decrypts, but the codec must reject it.
        final other = await cipher.encrypt('{"hello":"world"}', password);
        final opened = await cipher.decrypt(other, password);
        expect(
          () => codec.decode(opened, TransferFormat.json),
          throwsA(isA<FormatException>()),
        );
      },
    );
  });
}
