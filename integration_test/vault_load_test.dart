import 'dart:convert';
import 'dart:io';

import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/services/account_access_guard.dart';
import 'package:authora/data/services/account_transfer_codec.dart';
import 'package:authora/data/services/account_vault_cipher.dart';
import 'package:authora/data/services/otp/base32_codec.dart';
import 'package:authora/data/services/remembered_vault_password.dart';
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

double _median(List<double> samples) {
  final sorted = [...samples]..sort();
  return sorted[sorted.length ~/ 2];
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final results = <Map<String, Object>>[];
  for (final count in [1, 10, 100, 1000, 10000]) {
    testWidgets('native password-only vault with $count synthetic keys', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text('Testing $count synthetic keys'),
            ),
          ),
        ),
      );
      // Check the actual phone; neither authentication nor storage is mocked.
      expect(
        await LocalAuthentication().isDeviceSupported(),
        isFalse,
        reason: 'This regression test targets an Android phone without a screen lock.',
      );
      final folder = await Directory((await getTemporaryDirectory()).path)
          .createTemp('authora-load-');
      final file = File(path.join(folder.path, 'vault.db'));
      final namespace =
          'authora.load.$count.${DateTime.now().microsecondsSinceEpoch}';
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
      final sample = const AccountTransferCodec().demo().accounts.single;
      final accounts = List.generate(
        count,
        (index) => sample.copyWith(
          id: 'load-$index',
          label: 'synthetic-load-user-$index',
          secret: Base32Codec.encode(utf8.encode('synthetic-test-key-$index')),
          notes: 'Synthetic private note $index',
          tags: ['Load test'],
        ),
      );
      final timer = Stopwatch()..start();
      expect(
        await security.setupVaultPassword(() async => 'LoadTest123!'),
        isTrue,
      );
      final setupMs = timer.elapsedMicroseconds / 1000;
      expect(
        await settings.containsKey(key: RememberedVaultPassword.recordKey),
        isFalse,
      );
      timer.reset();
      await store.writeWithTags(accounts, ['Load test', 'Unused']);
      final writeMs = timer.elapsedMicroseconds / 1000;
      expect(await store.read(), accounts);
      accounts[count ~/ 2] = accounts[count ~/ 2].copyWith(
        notes: 'Updated note',
      );
      timer.reset();
      await store.write(accounts);
      final updateMs = timer.elapsedMicroseconds / 1000;
      final warmReads = <double>[];
      final unlocks = <double>[];
      final coldReads = <double>[];
      for (var repetition = 0; repetition < 3; repetition++) {
        timer.reset();
        final warm = await store.read();
        warmReads.add(timer.elapsedMicroseconds / 1000);
        expect(warm, accounts);
        guard.lock();
        expect(vault.isOpen, isFalse);
        expect(await security.unlockAccounts(), isFalse);
        var prompts = 0;
        timer.reset();
        expect(
          await security.unlockWithPassword(() async {
            prompts++;
            return 'LoadTest123!';
          }),
          isTrue,
        );
        await security.finalizeAccountUnlock();
        unlocks.add(timer.elapsedMicroseconds / 1000);
        expect(prompts, 1);
        timer.reset();
        final restored = await store.read();
        coldReads.add(timer.elapsedMicroseconds / 1000);
        expect(restored, accounts);
        expect(await store.readTags(), ['Load test', 'Unused']);
        expect(
          await settings.containsKey(key: RememberedVaultPassword.recordKey),
          isFalse,
        );
      }
      guard.lock();
      expect(
        await security.unlockWithPassword(() async => 'WrongPassword1!'),
        isFalse,
      );
      expect(vault.isOpen, isFalse);
      await vault.close();
      final bytes = await file.readAsBytes();
      final raw = latin1.decode(bytes);
      expect(raw, isNot(startsWith('SQLite format 3')));
      expect(raw, isNot(contains(accounts.first.secret)));
      expect(raw, isNot(contains(accounts.last.secret)));
      expect(raw, isNot(contains('synthetic-load-user-')));
      expect(raw, isNot(contains('Synthetic private note')));
      final result = <String, Object>{
        'keys': count,
        'samples': 3,
        'setup_ms': setupMs,
        'write_ms': writeMs,
        'update_ms': updateMs,
        'warm_read_median_ms': _median(warmReads),
        'password_unlock_median_ms': _median(unlocks),
        'post_unlock_read_median_ms': _median(coldReads),
        'database_bytes': bytes.length,
      };
      results.add(result);
      binding.reportData = {'vault_load_results': results};
      debugPrint('DEVICE_VAULT_LOAD_RESULT ${jsonEncode(result)}');
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}
