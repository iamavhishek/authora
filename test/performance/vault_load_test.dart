import 'dart:convert';
import 'dart:io';

import 'package:authora/data/services/otp/base32_codec.dart';
import 'package:authora/data/services/remembered_vault_password.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/data/services/sqlcipher_account_database.dart';
import 'package:authora/data/services/sqlcipher_account_vault.dart';
import 'package:authora/data/services/sqlcipher_executor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../integration_test/support/test_app.dart';
import '../support/qr_stress_fixture.dart';

class _NoPhoneLock extends Mock implements LocalAuthentication {}

double _median(List<double> samples) {
  final sorted = [...samples]..sort();
  return sorted[sorted.length ~/ 2];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final count in [1, 10, 100, 1000, 10000]) {
    test('password-only SQLCipher vault with $count synthetic keys', () async {
      final folder = await Directory.systemTemp.createTemp('authora-load-');
      final file = File(path.join(folder.path, 'vault.db'));
      final vault = SqlCipherAccountVault(
        open: (key) async => SqlCipherAccountDatabase(
          createSqlCipherExecutor(file.path, key),
        ),
      );
      final app = TestAppHarness();
      addTearDown(() async {
        app.dispose();
        await vault.close();
        await folder.delete(recursive: true);
        debugDefaultTargetPlatformOverride = null;
      });
      await app.initialize(sqlCipherVault: vault);
      final sample = (await app.store.read()).single;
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
      final authentication = _NoPhoneLock();
      when(authentication.isDeviceSupported).thenAnswer((_) async => false);
      final settings = <String, String>{};
      final security = SecurityService(
        storage: stressStorage(settings),
        localAuthentication: authentication,
        nativeInteractionTracker: app.tracker,
        accountStore: app.store,
      );
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final timer = Stopwatch()..start();
      expect(
        await security.setupVaultPassword(() async => 'LoadTest123!'),
        isTrue,
      );
      final setupMs = timer.elapsedMicroseconds / 1000;
      expect(settings.containsKey(RememberedVaultPassword.recordKey), isFalse);

      timer.reset();
      await app.store.writeWithTags(accounts, ['Load test', 'Unused']);
      final writeMs = timer.elapsedMicroseconds / 1000;
      expect(await app.store.read(), accounts);
      accounts[count ~/ 2] = accounts[count ~/ 2].copyWith(
        notes: 'Updated note',
      );
      timer.reset();
      await app.store.write(accounts);
      final updateMs = timer.elapsedMicroseconds / 1000;

      final warmReads = <double>[];
      final unlocks = <double>[];
      final coldReads = <double>[];
      for (var repetition = 0; repetition < 3; repetition++) {
        timer.reset();
        final warm = await app.store.read();
        warmReads.add(timer.elapsedMicroseconds / 1000);
        expect(warm, accounts);
        app.guard.lock();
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
        final restored = await app.store.read();
        coldReads.add(timer.elapsedMicroseconds / 1000);
        expect(restored, accounts);
        expect(await app.store.readTags(), ['Load test', 'Unused']);
        expect(
          settings.containsKey(RememberedVaultPassword.recordKey),
          isFalse,
        );
      }
      app.guard.lock();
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
      // Host debug timings; credential/metadata storage is mocked, while
      // password KDF, vault encryption, SQLCipher and disk I/O are real.
      // No latency threshold: these results depend on the host and build mode.
      debugPrint(
        'VAULT_LOAD_RESULT ${jsonEncode({
          'keys': count,
          'samples': 3,
          'setup_ms': setupMs,
          'write_ms': writeMs,
          'update_ms': updateMs,
          'warm_read_median_ms': _median(warmReads),
          'password_unlock_median_ms': _median(unlocks),
          'post_unlock_read_median_ms': _median(coldReads),
          'database_bytes': bytes.length,
        })}',
      );
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
