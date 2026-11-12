import 'dart:io';

import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/services/account_access_guard.dart';
import 'package:authora/data/services/account_vault_cipher.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/data/services/sqlcipher_account_database.dart';
import 'package:authora/data/services/sqlcipher_account_vault.dart';
import 'package:authora/data/services/sqlcipher_executor.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app PIN unlocks a vault on a phone without a screen lock', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    expect(
      await LocalAuthentication().isDeviceSupported(),
      isFalse,
      reason: 'This regression test requires an Android phone without a screen lock.',
    );

    final folder = await Directory((await getTemporaryDirectory()).path)
        .createTemp('authora-app-pin-');
    final file = File(path.join(folder.path, 'vault.db'));
    final namespace =
        'authora.app-pin.${DateTime.now().microsecondsSinceEpoch}';
    FlutterSecureStorage storage(String suffix) => FlutterSecureStorage(
      aOptions: AndroidOptions(
        storageNamespace: '$namespace.$suffix',
        resetOnError: false,
      ),
    );
    final metadata = storage('metadata');
    final keys = storage('keys');
    final settings = storage('settings');
    final tracker = NativeInteractionTracker();
    final guard = AccountAccessGuard()..unlock();
    final vault = SqlCipherAccountVault(
      open: (key) async =>
          SqlCipherAccountDatabase(createSqlCipherExecutor(file.path, key)),
    );
    final store = SecureAccountStore(
      guard,
      storage: metadata,
      vaultCipher: AccountVaultCipher(
        nativeInteractionTracker: tracker,
        deviceStorage: keys,
      ),
      sqlCipherVault: vault,
    );
    final security = SecurityService(
      storage: settings,
      nativeInteractionTracker: tracker,
      accountStore: store,
    );
    addTearDown(() async {
      guard.lock();
      await vault.close();
      await metadata.deleteAll();
      await keys.deleteAll();
      await settings.deleteAll();
      tracker.dispose();
      await folder.delete(recursive: true);
    });

    const password = 'DeviceTest123!';
    const pin = '174829';
    expect(await security.setupVaultPassword(() async => password), isTrue);

    guard.lock();
    expect(await security.unlockAccounts(), isFalse);
    expect(await security.unlockWithPassword(() async => password), isTrue);

    await security.setAppPin(pin);
    guard.lock();
    var pinPrompts = 0;
    security.setPinAuthentication(() async {
      pinPrompts++;
      return (await security.verifyAppPin(pin)).verified;
    });

    expect(await security.unlockAccounts(), isTrue);
    expect(pinPrompts, 1);
  });
}
