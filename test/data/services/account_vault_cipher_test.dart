import 'dart:convert';

import 'package:auth_app/data/services/transfer_password_cipher.dart';

import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/account_vault_cipher.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/domain/models/auth_account.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

_Storage _memoryStorage(Map<String, String> data) {
  final storage = _Storage();
  when(() => storage.containsKey(key: any(named: 'key')))
      .thenAnswer((call) async => data.containsKey(call.namedArguments[#key]));
  when(() => storage.read(key: any(named: 'key')))
      .thenAnswer((call) async => data[call.namedArguments[#key]]);
  when(
    () => storage.write(
      key: any(named: 'key'),
      value: any(named: 'value'),
    ),
  ).thenAnswer((call) async {
    data[call.namedArguments[#key] as String] =
        call.namedArguments[#value] as String;
  });
  when(() => storage.delete(key: any(named: 'key'))).thenAnswer((call) async {
    data.remove(call.namedArguments[#key]);
  });
  return storage;
}

void main() {
  late Map<String, String> accountData, protectedKeys, deviceKeys;
  late _Storage storage, protectedStorage, deviceStorage;
  late AccountAccessGuard guard;
  late AccountVaultCipher cipher;
  late SecureAccountStore store;
  const account = AuthAccount(
    id: 'id',
    issuer: 'Example',
    label: 'user',
    secret: 'JBSWY3DPEHPK3PXP',
  );
  // The legacy v1 fixture above migrates to this v2 account on first read.
  const migrated = AuthenticatorAccount(
    id: 'id',
    issuer: 'Example',
    label: 'user',
    secret: 'JBSWY3DPEHPK3PXP',
    config: TotpConfig(
      algorithm: HashAlgorithm.sha1,
      digits: 6,
      periodSeconds: 30,
    ),
  );

  setUp(() {
    accountData = {
      'authly.accounts.v1': jsonEncode([account.toJson()]),
    };
    protectedKeys = {};
    deviceKeys = {};
    storage = _memoryStorage(accountData);
    protectedStorage = _memoryStorage(protectedKeys);
    deviceStorage = _memoryStorage(deviceKeys);
    guard = AccountAccessGuard()..unlock();
    cipher = AccountVaultCipher(
      nativeInteractionTracker: NativeInteractionTracker(),
      protectedStorage: protectedStorage,
      deviceStorage: deviceStorage,
    );
    store = SecureAccountStore(guard, storage: storage, vaultCipher: cipher);
  });

  test(
    'onboarding password encrypts the vault and is needed after locking',
    () async {
      await store.setVaultPassword('Vault123!');
      expect(await store.requiresPassword(), isTrue);
      expect(await store.read(), [migrated]);
      final exported = await store.encryptExport('portable account keys');
      expect(
        await TransferPasswordCipher().decrypt(exported, 'Vault123!'),
        'portable account keys',
      );
      final payload = accountData['authly.accounts.v1']!;
      expect(payload, isNot(contains(account.secret)));
      expect(deviceKeys.values.single, startsWith('tokn-password-key-v1:'));
      expect(deviceKeys.values.single, isNot(contains('Vault123!')));

      guard.lock();
      await expectLater(store.prepareUnlock(), throwsStateError);
      await expectLater(
        store.prepareUnlock(password: 'Wrong123!'),
        throwsFormatException,
      );
      await store.prepareUnlock(password: 'Vault123!');
      guard.unlock();
      expect(await store.read(), [migrated]);
      await store.write([migrated.copyWith(label: 'updated')]);
      guard.lock();
      await store.prepareUnlock(password: 'Vault123!');
      guard.unlock();
      expect((await store.read()).single.label, 'updated');
    },
  );

  test(
    'password protection remains when device authentication changes',
    () async {
      await store.setVaultPassword('Vault123!');
      await store.setAuthenticationRequired(true);
      expect(await store.requiresPassword(), isTrue);
      expect(await store.requiresAuthentication(), isTrue);
      expect(protectedKeys.values.single, startsWith('tokn-password-key-v1:'));
      await store.setAuthenticationRequired(false);
      expect(protectedKeys, isEmpty);
      expect(deviceKeys.values.single, contains('deviceUnlock'));
      expect(await store.requiresPassword(), isTrue);
      guard.lock();
      await store.prepareUnlock(password: 'Vault123!');
      guard.unlock();
      expect(await store.read(), [migrated]);
    },
  );

  test(
    'protected vault reopens without a password and restores export password',
    () async {
      await store.setVaultPassword('Vault123!');
      await store.setAuthenticationRequired(true);
      await store.setBiometricUnlock(true, password: 'Vault123!');
      expect(protectedKeys.values.single, isNot(contains('Vault123!')));
      expect(deviceKeys, isEmpty);
      guard.lock();
      clearInteractions(protectedStorage);
      await store.prepareUnlock(biometric: true);
      verify(() => protectedStorage.read(key: any(named: 'key'))).called(1);
      guard.unlock();
      expect(await store.read(), [migrated]);
      final exported = await store.encryptExport('portable');
      expect(
        await TransferPasswordCipher().decrypt(exported, 'Vault123!'),
        'portable',
      );
      guard.lock();
      await expectLater(
        store.prepareUnlock(password: 'Wrong123!'),
        throwsFormatException,
      );
    },
  );

  test('legacy vault password recovery recreates local credentials and rejects wrong passwords', () async {
    await store.setVaultPassword('Vault123!');
    await store.setAuthenticationRequired(true);
    final before = Map<String, String>.of(protectedKeys);
    clearInteractions(protectedStorage);
    await expectLater(
      store.setBiometricUnlock(true, password: 'Wrong123!'),
      throwsFormatException,
    );
    expect(protectedKeys, before);
    verifyNever(
      () => protectedStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    );
    expect(await store.read(), [migrated]);
    await store.setBiometricUnlock(true, password: 'Vault123!');
    expect(protectedKeys.values.single, contains('deviceUnlock'));
    await store.setBiometricUnlock(false);
    expect(protectedKeys.values.single, isNot(contains('deviceUnlock')));
    guard.lock();
    await expectLater(store.prepareUnlock(biometric: true), throwsStateError);
    await store.prepareUnlock(password: 'Vault123!');
    guard.unlock();
    expect(await store.read(), [migrated]);
    expect(protectedKeys.values.single, contains('deviceUnlock'));
  });

  test(
    'cancelled protected read never restores password or account access',
    () async {
      await store.setVaultPassword('Vault123!');
      await store.setAuthenticationRequired(true);
      guard.lock();
      when(() => protectedStorage.read(key: any(named: 'key')))
          .thenThrow(StateError('Authentication cancelled'));
      await expectLater(store.prepareUnlock(), throwsStateError);
      await expectLater(cipher.encryptExport('secret'), throwsStateError);
      expect(guard.isUnlocked, isFalse);
    },
  );

  test('tampered encrypted quick-unlock password is rejected', () async {
    await store.setVaultPassword('Vault123!');
    await store.setAuthenticationRequired(true);
    await store.setBiometricUnlock(true, password: 'Vault123!');
    final id = protectedKeys.keys.single;
    const prefix = 'tokn-password-key-v1:';
    final record = jsonDecode(
      protectedKeys[id]!.substring(prefix.length),
    ) as Map<String, dynamic>;
    final quick = record['deviceUnlock'] as Map<String, dynamic>;
    final bytes = base64Decode(quick['ciphertext'] as String);
    bytes[0] ^= 1;
    quick['ciphertext'] = base64Encode(bytes);
    protectedKeys[id] = '$prefix${jsonEncode(record)}';
    guard.lock();
    await expectLater(
      store.prepareUnlock(biometric: true),
      throwsA(isA<Exception>()),
    );
    await expectLater(cipher.encryptExport('secret'), throwsStateError);
    // The independent password wrapper remains usable for recovery.
    await store.prepareUnlock(password: 'Vault123!');
    guard.unlock();
    expect(await store.read(), [migrated]);
  });

  test(
    'password setup rejects weak passwords without modifying accounts',
    () async {
      final before = Map<String, String>.of(accountData);
      await expectLater(store.setVaultPassword('weak'), throwsFormatException);
      expect(accountData, before);
      expect(await store.requiresPassword(), isFalse);
    },
  );

  test('migration preserves accounts and stores only ciphertext in account records', () async {
    await store.setAuthenticationRequired(true);
    expect(
      accountData['authly.accounts.v1'],
      startsWith(AccountVaultCipher.prefix),
    );
    expect(
      accountData.values.any((value) => value.contains(account.secret)),
      isFalse,
    );
    expect(await store.read(), [migrated]);
    expect(await store.requiresAuthentication(), isTrue);
    expect(protectedKeys.length, 1);
    expect(deviceKeys, isEmpty);
  });

  test(
    'tag catalog remains encrypted, survives reopening and auth-mode changes',
    () async {
      await store.setAuthenticationRequired(true);
      await store.createTag('Private work');
      expect(
        accountData.values.any((value) => value.contains('Private work')),
        isFalse,
      );
      final reopened = SecureAccountStore(
        guard,
        storage: storage,
        vaultCipher: cipher,
      );
      expect(await reopened.readTags(), ['Private work']);
      await reopened.write([migrated]);
      expect(await reopened.readTags(), ['Private work']);
      await reopened.setAuthenticationRequired(false);
      expect(await reopened.readTags(), ['Private work']);
      expect(
        accountData.values.any((value) => value.contains('Private work')),
        isFalse,
      );
      guard.lock();
      await expectLater(reopened.readTags(), throwsStateError);
      await expectLater(reopened.createTag('Secret'), throwsStateError);
    },
  );

  test('locked settings inspection never unwraps the account key', () async {
    await store.setAuthenticationRequired(true);
    guard.lock();
    clearInteractions(protectedStorage);
    expect(await store.requiresAuthentication(), isTrue);
    await expectLater(store.read(), throwsStateError);
    verifyNever(() => protectedStorage.read(key: any(named: 'key')));
  });

  test('Android setup performs one protected write without a second authentication read', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await store.setAuthenticationRequired(true);
    verify(
      () => protectedStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).called(1);
    verify(() => protectedStorage.containsKey(key: any(named: 'key')))
        .called(1);
    verifyNever(() => protectedStorage.read(key: any(named: 'key')));
  });

  test('lock clears the cached key and the next session needs native authorization', () async {
    await store.setAuthenticationRequired(true);
    guard.lock();
    when(() => protectedStorage.read(key: any(named: 'key')))
        .thenThrow(StateError('Authentication cancelled'));
    guard.unlock();
    await expectLater(store.read(), throwsStateError);
  });

  test(
    'every unlock unwraps the protected key exactly once even when cached',
    () async {
      await store.setAuthenticationRequired(true);
      clearInteractions(protectedStorage);
      await store.prepareUnlock();
      await store.prepareUnlock();
      verify(() => protectedStorage.read(key: any(named: 'key'))).called(2);
    },
  );

  test(
    'missing authenticated vault cannot count as successful authentication',
    () async {
      accountData.clear();
      await expectLater(store.prepareUnlock(), throwsStateError);
      verifyNever(() => protectedStorage.read(key: any(named: 'key')));
    },
  );

  test('cancelled migration preserves the original account data', () async {
    final original = accountData['authly.accounts.v1'];
    when(
      () => protectedStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenThrow(StateError('Authentication cancelled'));
    await expectLater(store.setAuthenticationRequired(true), throwsStateError);
    expect(accountData['authly.accounts.v1'], original);
    expect(await store.read(), [migrated]);
    expect(await store.requiresAuthentication(), isFalse);
  });

  test(
    'disabling app lock rotates the key and deletes the obsolete protected key',
    () async {
      await store.setAuthenticationRequired(true);
      await store.setAuthenticationRequired(false);
      expect(await store.read(), [migrated]);
      expect(await store.requiresAuthentication(), isFalse);
      expect(protectedKeys, isEmpty);
      expect(deviceKeys.length, 1);
      await store.setAuthenticationRequired(true);
      expect(deviceKeys, isEmpty);
    },
  );

  test('altered ciphertext is rejected', () async {
    final encrypted = await cipher.encrypt('[]', authenticated: true);
    final envelope = cipher.envelope(encrypted);
    final bytes = base64Decode(envelope['ciphertext'] as String);
    bytes[0] ^= 1;
    envelope['ciphertext'] = base64Encode(bytes);
    await expectLater(
      cipher.decrypt('${AccountVaultCipher.prefix}${jsonEncode(envelope)}'),
      throwsA(isA<Exception>()),
    );
  });

  test(
    'changing the protection label cannot use the unprotected key store',
    () async {
      final encrypted = await cipher.encrypt('[]', authenticated: true);
      final envelope = cipher.envelope(encrypted)..['authenticated'] = false;
      await expectLater(
        cipher.decrypt('${AccountVaultCipher.prefix}${jsonEncode(envelope)}'),
        throwsStateError,
      );
    },
  );
}
