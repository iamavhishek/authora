import 'dart:convert';

import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/domain/models/auth_account.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late AccountAccessGuard accessGuard;
  late _MockSecureStorage storage;
  late SecureAccountStore store;

  setUp(() {
    accessGuard = AccountAccessGuard();
    storage = _MockSecureStorage();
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
      when(() => storage.read(key: 'authly.accounts.v1.pending'))
          .thenAnswer((_) async => null);
      when(() => storage.read(key: 'authly.accounts.v1'))
          .thenAnswer((_) async => null);
      expect(await store.read(), isEmpty);
      verifyNever(() => storage.read(key: 'authly.accounts.v1.staging'));
    },
  );

  test('rejects an account read completed after locking', () async {
    accessGuard.unlock();
    when(() => storage.read(key: 'authly.accounts.v1.pending'))
        .thenAnswer((_) async => null);
    when(() => storage.read(key: 'authly.accounts.v1')).thenAnswer((_) async {
      accessGuard.lock();
      return '[]';
    });
    await expectLater(store.read(), throwsStateError);
  });

  test('recovers an interrupted write from validated staging data', () async {
    const account = AuthAccount(
      id: 'id',
      issuer: 'Example',
      label: 'user@example.com',
      secret: 'JBSWY3DPEHPK3PXP',
    );
    final encoded = jsonEncode([account.toJson()]);
    accessGuard.unlock();
    when(
      () => storage.read(key: 'authly.accounts.v1.pending'),
    ).thenAnswer((_) async => 'true');
    when(
      () => storage.read(key: 'authly.accounts.v1.staging'),
    ).thenAnswer((_) async => encoded);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => storage.delete(key: any(named: 'key')),
    ).thenAnswer((_) async {});

    final accounts = await store.read();

    expect(accounts, [account]);
    verify(
      () => storage.write(key: 'authly.accounts.v1', value: encoded),
    ).called(1);
    verify(
      () => storage.delete(key: 'authly.accounts.v1.staging'),
    ).called(1);
    verify(
      () => storage.delete(key: 'authly.accounts.v1.pending'),
    ).called(1);
  });

  test('accepts a valid eight-character Base32 secret from storage', () async {
    const account = AuthAccount(
      id: '2fas-test',
      issuer: '2FAS',
      label: 'Test token',
      secret: '2FASTEST',
    );
    accessGuard.unlock();
    when(() => storage.read(key: 'authly.accounts.v1.pending'))
        .thenAnswer((_) async => null);
    when(() => storage.read(key: 'authly.accounts.v1'))
        .thenAnswer((_) async => jsonEncode([account.toJson()]));

    expect(await store.read(), [account]);
  });

  test('reports corruption when no valid staging data exists', () async {
    accessGuard.unlock();
    when(
      () => storage.read(key: 'authly.accounts.v1.pending'),
    ).thenAnswer((_) async => null);
    when(
      () => storage.read(key: 'authly.accounts.v1'),
    ).thenAnswer((_) async => '{corrupt');
    when(
      () => storage.read(key: 'authly.accounts.v1.staging'),
    ).thenAnswer((_) async => null);

    await expectLater(store.read(), throwsFormatException);
  });
}
