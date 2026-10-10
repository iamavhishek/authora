import 'dart:convert';

import 'package:cryptography/cryptography.dart' hide HashAlgorithm;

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
      final original = cipher.envelope(accountData['authly.accounts.v1']!);
      final wrappedKey = deviceKeys.values.single;
      await store.setAuthenticationRequired(true);
      expect(protectedKeys.values.single, wrappedKey);
      expect(await store.requiresPassword(), isTrue);
      expect(await store.requiresAuthentication(), isTrue);
      expect(protectedKeys.values.single, startsWith('tokn-password-key-v1:'));
      await store.setAuthenticationRequired(false);
      final updated = cipher.envelope(accountData['authly.accounts.v1']!);
      for (final field in ['keyId', 'ciphertext', 'nonce', 'mac']) {
        expect(updated[field], original[field]);
      }
      expect(deviceKeys.values.single, wrappedKey);
      expect(protectedKeys, isEmpty);
      expect(deviceKeys.values.single, isNot(contains('deviceUnlock')));
      expect(await store.requiresPassword(), isTrue);
      guard.lock();
      await store.prepareUnlock(password: 'Vault123!');
      guard.unlock();
      expect(await store.read(), [migrated]);
      await store.write([migrated.copyWith(label: 'after toggle')]);
      guard.lock();
      await store.prepareUnlock(password: 'Vault123!');
      guard.unlock();
      expect((await store.read()).single.label, 'after toggle');
    },
  );

  test(
    'device authentication cannot release a password-protected key',
    () async {
      await store.setVaultPassword('Vault123!');
      expect(deviceKeys.values.single, isNot(contains('deviceUnlock')));
      guard.lock();
      await expectLater(store.prepareUnlock(), throwsStateError);
      await expectLater(
        store.prepareUnlock(password: 'Wrong123!'),
        throwsFormatException,
      );
      await store.prepareUnlock(password: 'Vault123!');
      guard.unlock();
      expect(await store.read(), [migrated]);
    },
  );

  test(
    'legacy shortcut is ignored and removed after password unlock',
    () async {
      await store.setVaultPassword('Vault123!');
      await store.setAuthenticationRequired(true);
      final id = protectedKeys.keys.single;
      const prefix = 'tokn-password-key-v1:';
      final record = jsonDecode(
        protectedKeys[id]!.substring(prefix.length),
      ) as Map<String, dynamic>;
      final encodedKey = await TransferPasswordCipher().decrypt(
        jsonEncode(record),
        'Vault123!',
      );
      final key = SecretKey(base64Decode(encodedKey));
      final box = await AesGcm.with256bits().encrypt(
        utf8.encode('Vault123!'),
        secretKey: key,
        aad: utf8.encode('tokn-device-unlock-v1:$id'),
      );
      record['deviceUnlock'] = {
        'key': encodedKey,
        'nonce': base64Encode(box.nonce),
        'ciphertext': base64Encode(box.cipherText),
        'mac': base64Encode(box.mac.bytes),
      };
      protectedKeys[id] = '$prefix${jsonEncode(record)}';
      final original = cipher.envelope(accountData['authly.accounts.v1']!);
      guard.lock();
      expect(await store.recoverLegacyPassword(), 'Vault123!');
      await expectLater(store.prepareUnlock(), throwsStateError);
      await store.prepareUnlock(password: 'Vault123!');
      await store.finishPasswordUnlock(store.accessEpoch);
      expect(protectedKeys, isEmpty);
      expect(deviceKeys.values.single, isNot(contains('deviceUnlock')));
      final updated = cipher.envelope(accountData['authly.accounts.v1']!);
      for (final field in ['keyId', 'ciphertext', 'nonce', 'mac']) {
        expect(updated[field], original[field]);
      }
      expect(await store.read(), [migrated]);
      guard.lock();
      await store.prepareUnlock(password: 'Vault123!');
      guard.unlock();
      expect(await store.read(), [migrated]);
    },
  );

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
    'disabling app lock moves the key and deletes the obsolete protected copy',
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

  test('failed key move preserves the current vault and protection', () async {
    await store.setAuthenticationRequired(true);
    final original = accountData['authly.accounts.v1'];
    when(
      () => deviceStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenThrow(StateError('Storage unavailable'));
    await expectLater(store.setAuthenticationRequired(false), throwsStateError);
    expect(accountData['authly.accounts.v1'], original);
    expect(await store.requiresAuthentication(), isTrue);
    expect(protectedKeys, isNotEmpty);
    expect(await store.read(), [migrated]);
  });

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
