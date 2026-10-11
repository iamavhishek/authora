import 'dart:convert';

import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/services/remembered_vault_password.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

void main() {
  late _Storage storage;
  late _Storage protected;
  late Map<String, String> values;
  late Map<String, String> protectedValues;
  late RememberedVaultPassword remembered;

  void bind(_Storage target, Map<String, String> data) {
    when(() => target.read(key: any(named: 'key')))
        .thenAnswer((call) async => data[call.namedArguments[#key]]);
    when(
      () => target.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((call) async {
      data[call.namedArguments[#key] as String] =
          call.namedArguments[#value] as String;
    });
    when(
      () => target.containsKey(key: any(named: 'key')),
    ).thenAnswer((call) async => data.containsKey(call.namedArguments[#key]));
    when(() => target.delete(key: any(named: 'key'))).thenAnswer((call) async {
      data.remove(call.namedArguments[#key]);
    });
  }

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    storage = _Storage();
    protected = _Storage();
    values = {RememberedVaultPassword.legacyKey: 'Vault123!'};
    protectedValues = {};
    bind(storage, values);
    bind(protected, protectedValues);
    remembered = RememberedVaultPassword(
      storage,
      NativeInteractionTracker(),
      protectedStorage: protected,
    );
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('biometric record contains no password and every read uses protected storage', () async {
    await remembered.write('Vault123!', RememberedUnlock.biometric);
    expect(values.containsKey(RememberedVaultPassword.legacyKey), isFalse);
    expect(
      values[RememberedVaultPassword.recordKey],
      isNot(contains('Vault123!')),
    );
    clearInteractions(protected);
    expect(await remembered.read(RememberedUnlock.biometric), 'Vault123!');
    expect(await remembered.read(RememberedUnlock.biometric), 'Vault123!');
    verify(() => protected.read(key: RememberedVaultPassword.recordKey))
        .called(2);
    when(() => protected.read(key: RememberedVaultPassword.recordKey))
        .thenThrow(StateError('Canceled'));
    await expectLater(
      remembered.read(RememberedUnlock.biometric),
      throwsStateError,
    );
  });

  test(
    'Android credential setup authenticates through one protected write only',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await remembered.write('Vault123!', RememberedUnlock.biometric);
      verify(
        () => protected.write(
          key: RememberedVaultPassword.recordKey,
          value: 'Vault123!',
        ),
      ).called(1);
      verify(
        () => protected.containsKey(key: RememberedVaultPassword.recordKey),
      ).called(1);
      verifyNever(() => protected.read(key: RememberedVaultPassword.recordKey));
    },
  );

  test(
    'failed Android protected write preserves the legacy credential',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      when(
        () => protected.write(
          key: RememberedVaultPassword.recordKey,
          value: 'Vault123!',
        ),
      ).thenThrow(StateError('Canceled'));
      await expectLater(
        remembered.write('Vault123!', RememberedUnlock.biometric),
        throwsStateError,
      );
      expect(values[RememberedVaultPassword.legacyKey], 'Vault123!');
      expect(values.containsKey(RememberedVaultPassword.recordKey), isFalse);
    },
  );

  test('dual mode keeps a separate PIN path without bypassing biometric cancellation', () async {
    await remembered.write(
      'Vault123!',
      RememberedUnlock.biometric,
      pinFallback: true,
    );
    expect(await remembered.hasProtectedBiometricRecord(), isTrue);
    when(() => protected.read(key: RememberedVaultPassword.recordKey))
        .thenThrow(StateError('Canceled'));
    await expectLater(
      remembered.read(RememberedUnlock.biometric),
      throwsStateError,
    );
    clearInteractions(protected);
    expect(await remembered.read(RememberedUnlock.pin), 'Vault123!');
    verifyNever(() => protected.read(key: RememberedVaultPassword.recordKey));
    await remembered.write('Vault123!', RememberedUnlock.pin);
    expect(await remembered.hasProtectedBiometricRecord(), isFalse);
    expect(protectedValues, isEmpty);
  });

  test(
    'failed protected verification preserves legacy migration source',
    () async {
      when(() => protected.read(key: RememberedVaultPassword.recordKey))
          .thenAnswer((_) async => null);
      await expectLater(
        remembered.write('Vault123!', RememberedUnlock.biometric),
        throwsStateError,
      );
      expect(values[RememberedVaultPassword.legacyKey], 'Vault123!');
      expect(values.containsKey(RememberedVaultPassword.recordKey), isFalse);
    },
  );

  test('unsupported biometric platform stores no password and requires manual unlock', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await remembered.write('Vault123!', RememberedUnlock.biometric);
    expect(values.values.any((v) => v.contains('Vault123!')), isFalse);
    expect(await remembered.read(RememberedUnlock.biometric), isNull);
    verifyNever(
      () => protected.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    );
  });

  test(
    'device mode preserves automatic access and removes protected copy',
    () async {
      await remembered.write('Vault123!', RememberedUnlock.biometric);
      await remembered.write('Vault123!', RememberedUnlock.device);
      expect(await remembered.read(RememberedUnlock.device), 'Vault123!');
      expect(protectedValues, isEmpty);
      expect(await remembered.read(RememberedUnlock.biometric), isNull);
      expect(await remembered.hasProtectedBiometricRecord(), isFalse);
    },
  );

  test(
    'PIN mode stores the password in secure storage without PIN wrapping',
    () async {
      await remembered.write('Vault123!', RememberedUnlock.pin);
      final record = jsonDecode(
        values[RememberedVaultPassword.recordKey]!,
      ) as Map<String, dynamic>;
      expect(record, {'mode': 'pin', 'password': 'Vault123!'});
      expect(await remembered.read(RememberedUnlock.pin), 'Vault123!');
      expect(await remembered.needsPinMigration(), isFalse);
      expect(values.containsKey(RememberedVaultPassword.legacyKey), isFalse);
    },
  );
}
