import 'dart:convert';

import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

/// In-memory fake so migration write-through can be verified end to end.
class _FakeStorage {
  _FakeStorage(this.storage, this.backing);
  final _MockSecureStorage storage;
  final Map<String, String?> backing;

  void wire() {
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((invocation) async {
      final key = invocation.namedArguments[const Symbol('key')] as String;
      return backing[key];
    });
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      final key = invocation.namedArguments[const Symbol('key')] as String;
      final value = invocation.namedArguments[const Symbol('value')] as String?;
      backing[key] = value;
    });
    when(
      () => storage.delete(key: any(named: 'key')),
    ).thenAnswer((invocation) async {
      final key = invocation.namedArguments[const Symbol('key')] as String;
      backing.remove(key);
    });
  }
}

AuthenticatorAccount _totpAccount({
  String id = 'id',
  String secret = 'JBSWY3DPEHPK3PXP',
}) => AuthenticatorAccount(
  id: id,
  issuer: 'Example',
  label: 'user@example.com',
  secret: secret,
  config: const TotpConfig(
    algorithm: HashAlgorithm.sha1,
    digits: 6,
    periodSeconds: 30,
  ),
);

String _envelope(List<AuthenticatorAccount> accounts) => jsonEncode({
  'schemaVersion': 2,
  'accounts': accounts.map((a) => a.toJson()).toList(),
});

void main() {
  late AccountAccessGuard accessGuard;
  late _MockSecureStorage storage;
  late SecureAccountStore store;
  late Map<String, String?> backing;
  test(
    'raw Yandex keys and expanded TOTP digits survive vault round trip',
    () async {
      const accounts = [
        AuthenticatorAccount(
          id: 'raw-yandex',
          issuer: 'Yandex',
          label: 'user',
          secret: 'LA2V6KMCGYMWWVEW64RNP3JA3I',
          config: YaotpConfig(pinLength: 4),
        ),
        AuthenticatorAccount(
          id: 'ten-digits',
          issuer: 'Example',
          label: 'user',
          secret: 'JBSWY3DPEHPK3PXP',
          config: TotpConfig(
            algorithm: HashAlgorithm.sha1,
            digits: 10,
            periodSeconds: 30,
          ),
        ),
      ];
      accessGuard.unlock();
      await store.write(accounts);
      final loaded = await store.read();
      expect(
        loaded.map((account) => account.toJson()).toList(),
        accounts.map((account) => account.toJson()).toList(),
      );
    },
  );
  test('mOTP stored PIN must have exactly four digits', () {
    const account = AuthenticatorAccount(
      id: 'motp',
      issuer: 'Example',
      label: 'user',
      secret: '7ac61d4736f51a2b',
      config: MotpConfig(pinPolicy: MotpPinPolicy.stored, hasStoredPin: true),
      storedPin: '12345',
    );
    expect(
      () => SecureAccountStore.validateAccount(account),
      throwsFormatException,
    );
  });

  setUp(() {
    accessGuard = AccountAccessGuard();
    storage = _MockSecureStorage();
    backing = {};
    _FakeStorage(storage, backing).wire();
    store = SecureAccountStore(accessGuard, storage: storage);
  });

  test('denies secure account reads while locked', () async {
    await expectLater(store.read(), throwsStateError);
    verifyNever(() => storage.read(key: any(named: 'key')));
  });

  test(
    'does not resurrect orphan staging data when primary is absent',
    () async {
      accessGuard.unlock();
      expect(await store.read(), isEmpty);
      verifyNever(() => storage.read(key: 'authly.accounts.v1.staging'));
    },
  );

  test('rejects an account read completed after locking', () async {
    backing['authly.accounts.v1'] = _envelope([_totpAccount()]);
    accessGuard.unlock();
    // Lock inside the primary read: the read must fail its session check.
    when(
      () => storage.read(key: 'authly.accounts.v1'),
    ).thenAnswer((_) async {
      accessGuard.lock();
      return backing['authly.accounts.v1'];
    });
    await expectLater(store.read(), throwsStateError);
  });

  test('recovers an interrupted write from validated staging data', () async {
    final account = _totpAccount();
    final encoded = _envelope([account]);
    backing['authly.accounts.v1.pending'] = 'true';
    backing['authly.accounts.v1.staging'] = encoded;
    accessGuard.unlock();

    final accounts = await store.read();

    expect(accounts, [account]);
    expect(backing['authly.accounts.v1'], encoded);
    expect(backing.containsKey('authly.accounts.v1.staging'), isFalse);
    expect(backing.containsKey('authly.accounts.v1.pending'), isFalse);
  });

  test('accepts a v2 envelope from storage', () async {
    final account = _totpAccount(id: '2fas-test');
    backing['authly.accounts.v1'] = _envelope([account]);
    accessGuard.unlock();

    expect(await store.read(), [account]);
  });

  test('migrates a v1 list payload to the v2 envelope', () async {
    backing['authly.accounts.v1'] = jsonEncode([
      {
        'id': 'legacy-1',
        'issuer': 'Example',
        'label': 'user@example.com',
        'secret': 'JBSWY3DPEHPK3PXP',
        'digits': 6,
        'period': 30,
        'algorithm': 'SHA1',
        'deletedAt': null,
      },
    ]);
    accessGuard.unlock();

    final accounts = await store.read();

    expect(accounts, hasLength(1));
    expect(accounts.single.id, 'legacy-1');
    final config = accounts.single.config;
    expect(config, isA<TotpConfig>());
    expect((config as TotpConfig).algorithm, HashAlgorithm.sha1);
    // The primary payload is now a v2 envelope.
    final written = jsonDecode(backing['authly.accounts.v1']!) as Map;
    expect(written['schemaVersion'], 2);
    expect((written['accounts'] as List).single['id'], 'legacy-1');
    // A second read is stable (idempotent migration).
    expect(await store.read(), accounts);
  });

  test('reports corruption when no valid staging data exists', () async {
    backing['authly.accounts.v1'] = '{corrupt';
    accessGuard.unlock();

    await expectLater(store.read(), throwsFormatException);
  });

  test(
    'failed migration staging verification preserves original primary',
    () async {
      final original = jsonEncode([
        {
          'id': 'legacy',
          'issuer': 'Example',
          'label': 'user',
          'secret': '2FASTEST',
          'digits': 6,
          'period': 30,
          'algorithm': 'SHA1',
        },
      ]);
      backing['authly.accounts.v1'] = original;
      when(() => storage.read(key: 'authly.accounts.v1.staging'))
          .thenAnswer((_) async => '{corrupt');
      accessGuard.unlock();
      await expectLater(store.read(), throwsFormatException);
      expect(backing['authly.accounts.v1'], original);
      expect(backing['authly.accounts.v1.pending'], isNull);
    },
  );

  test('rejects v2 entries with invalid config', () async {
    backing['authly.accounts.v1'] = jsonEncode({
      'schemaVersion': 2,
      'accounts': [
        {
          'schemaVersion': 2,
          'id': 'bad',
          'issuer': 'Example',
          'label': 'user@example.com',
          'secret': 'JBSWY3DPEHPK3PXP',
          'config': {
            'type': 'totp',
            'algorithm': 'sha1',
            'digits': 6,
            'periodSeconds': 5,
          },
          'createdAt': null,
          'deletedAt': null,
        },
      ],
    });
    accessGuard.unlock();

    await expectLater(store.read(), throwsFormatException);
  });
}
