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
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

class _DeviceAuthentication extends Mock implements LocalAuthentication {}

FlutterSecureStorage _memoryStorage(
  Map<String, String?> data, {
  void Function(String)? onRead,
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
    data[call.namedArguments[#key] as String] =
        call.namedArguments[#value] as String?;
  });
  when(() => storage.delete(key: any(named: 'key')))
      .thenAnswer((call) async => data.remove(call.namedArguments[#key]));
  when(() => storage.containsKey(key: any(named: 'key')))
      .thenAnswer((call) async => data.containsKey(call.namedArguments[#key]));
  return storage;
}

class TestAppHarness {
  final accountData = <String, String?>{};
  final rememberedData = <String, String?>{};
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
  late final SecureAccountStore store;
  late final AuthenticatorRepository accounts;
  late final SecurityRepository security;

  static const publicTestSecret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';

  Future<void> initialize({
    bool deviceAuthenticationAvailable = false,
    bool secureScreenLock = true,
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
    final deviceAuthentication = _DeviceAuthentication();
    when(deviceAuthentication.getAvailableBiometrics).thenAnswer(
      (_) async =>
          deviceAuthenticationAvailable ? [BiometricType.fingerprint] : [],
    );
    when(deviceAuthentication.isDeviceSupported).thenAnswer(
      (_) async => secureScreenLock || deviceAuthenticationAvailable,
    );
    when(
      () => deviceAuthentication.authenticate(
        localizedReason: any(named: 'localizedReason'),
        persistAcrossBackgrounding: any(named: 'persistAcrossBackgrounding'),
        biometricOnly: true,
      ),
    ).thenAnswer((_) async => deviceAuthenticationAvailable);
    final settings = _memoryStorage(settingsData, onRead: settingsReads.add);
    security = SecurityRepository(
      SecurityService(
        storage: settings,
        rememberedPassword: RememberedVaultPassword(
          settings,
          tracker,
          protectedStorage: _memoryStorage(rememberedData),
          localAuthentication: deviceAuthentication,
        ),
        localAuthentication: deviceAuthentication,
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
