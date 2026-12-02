import 'package:authora/app.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/account_access_guard.dart';
import 'package:authora/data/services/account_vault_cipher.dart';
import 'package:authora/data/services/remembered_vault_password.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/data/services/sqlcipher_account_vault.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

class _DeviceAuthentication extends Mock implements LocalAuthentication {}

FlutterSecureStorage _memoryStorage(
  Map<String, String?> data, {
  void Function(String)? onRead,
  bool Function()? failWrite,
}) {
  final storage = _Storage();
  when(() => storage.read(key: any(named: 'key'))).thenAnswer((call) async {
    final key = call.namedArguments[#key] as String;
    onRead?.call(key);
    return data[key];
  });
  when(
    () => storage.write(
      key: any(named: 'key'),
      value: any(named: 'value'),
    ),
  ).thenAnswer((call) async {
    if (failWrite?.call() ?? false) {
      throw StateError('Protected storage is unavailable.');
    }
    data[call.namedArguments[#key] as String] =
        call.namedArguments[#value] as String?;
  });
  when(() => storage.delete(key: any(named: 'key')))
      .thenAnswer((call) async => data.remove(call.namedArguments[#key]));
  when(() => storage.containsKey(key: any(named: 'key')))
      .thenAnswer((call) async => data.containsKey(call.namedArguments[#key]));
  when(() => storage.deleteAll()).thenAnswer((_) async => data.clear());
  return storage;
}

class TestAppHarness {
  final accountData = <String, String?>{};
  final rememberedData = <String, String?>{};
  final legacyRememberedData = <String, String?>{};
  final keyData = <String, String?>{};
  final accountReads = <String>[];
  final keyReads = <String>[];
  final settingsReads = <String>[];
  final settingsData = <String, String?>{
    'authly.locale': 'en',
    'authly.screen_privacy.enabled': 'false',
  };
  final guard = AccountAccessGuard()..unlock();
  final tracker = NativeInteractionTracker();

  /// When true, writes to the protected convenience-credential store fail.
  bool failRememberedWrites = false;

  /// When true, the mocked OS authentication prompt always fails/cancels.
  bool denyDeviceAuthentication = false;
  late final SecureAccountStore store;
  late final AuthenticatorRepository accounts;
  late final SecurityRepository security;
  late final LocalAuthentication deviceAuthentication;

  static const publicTestSecret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';

  Future<void> initialize({
    bool deviceAuthenticationAvailable = false,
    bool secureScreenLock = true,
    bool canUseProtectedCredential = true,
    SqlCipherAccountVault? sqlCipherVault,
  }) async {
    final keys = _memoryStorage(keyData, onRead: keyReads.add);
    store = SecureAccountStore(
      guard,
      storage: _memoryStorage(accountData, onRead: accountReads.add),
      sqlCipherVault: sqlCipherVault,
      vaultCipher: AccountVaultCipher(
        nativeInteractionTracker: tracker,
        protectedStorage: keys,
        deviceStorage: keys,
      ),
    );
    accounts = AuthenticatorRepository(store: store);
    final authentication = _DeviceAuthentication();
    deviceAuthentication = authentication;
    when(authentication.getAvailableBiometrics).thenAnswer(
      (_) async =>
          deviceAuthenticationAvailable ? [BiometricType.fingerprint] : [],
    );
    when(authentication.isDeviceSupported).thenAnswer(
      (_) async => secureScreenLock || deviceAuthenticationAvailable,
    );
    when(
      () => authentication.authenticate(
        localizedReason: any(named: 'localizedReason'),
        persistAcrossBackgrounding: any(named: 'persistAcrossBackgrounding'),
        biometricOnly: true,
      ),
    ).thenAnswer(
      (_) async => !denyDeviceAuthentication && deviceAuthenticationAvailable,
    );
    when(
      () => authentication.authenticate(
        localizedReason: any(named: 'localizedReason'),
        persistAcrossBackgrounding: any(named: 'persistAcrossBackgrounding'),
        biometricOnly: any(named: 'biometricOnly', that: isFalse),
      ),
    ).thenAnswer(
      (_) async =>
          !denyDeviceAuthentication &&
          (deviceAuthenticationAvailable || secureScreenLock),
    );
    final settings = _memoryStorage(settingsData, onRead: settingsReads.add);
    security = SecurityRepository(
      SecurityService(
        storage: settings,
        rememberedPassword: RememberedVaultPassword(
          settings,
          tracker,
          protectedStorage: _memoryStorage(
            rememberedData,
            failWrite: () => failRememberedWrites,
          ),
          protectedResetStorage: _memoryStorage(rememberedData),
          legacyProtectedStorage: _memoryStorage(legacyRememberedData),
          legacyProtectedResetStorage: _memoryStorage(legacyRememberedData),
          localAuthentication: authentication,
          canUseProtectedCredential: () async => canUseProtectedCredential,
        ),
        localAuthentication: authentication,
        nativeInteractionTracker: tracker,
        accountStore: store,
      ),
    );
    await accounts.addFromUri(
      'otpauth://totp/Integration%20service:integration@example.test?secret=$publicTestSecret&issuer=Integration%20service',
    );
  }

  AuthoraApp get app => AuthoraApp(
    authenticatorRepository: accounts,
    securityRepository: security,
    accountAccessGuard: guard,
    nativeInteractionTracker: tracker,
  );

  void dispose() {
    guard.lock();
    tracker.dispose();
  }
}
