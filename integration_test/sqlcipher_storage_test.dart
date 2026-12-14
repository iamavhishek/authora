import 'dart:io';

import 'package:authora/data/services/account_transfer_codec.dart';
import 'package:authora/data/services/sqlcipher_account_database.dart';
import 'package:authora/data/services/sqlcipher_account_vault.dart';
import 'package:authora/data/services/sqlcipher_executor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'support/test_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'native SQLCipher encrypts 100 accounts, reopens with raw key and rejects wrong key',
    (tester) async {
      final folder = await getTemporaryDirectory();
      final file = File(
        path.join(
          folder.path,
          'sqlcipher-native-${DateTime.now().microsecondsSinceEpoch}.db',
        ),
      );
      final key = Uint8List.fromList(List.generate(32, (index) => index + 1));
      var db = SqlCipherAccountDatabase(
        createSqlCipherExecutor(file.path, key),
      );
      final sample = const AccountTransferCodec().demo().accounts.single;
      final accounts = List.generate(
        100,
        (index) => sample.copyWith(
          id: 'native-$index',
          label: 'sqlcipher-private-$index',
        ),
      );
      try {
        final timer = Stopwatch()..start();
        await db.writeVault(accounts, ['Private native tag'], () {});
        timer.stop();
        expect((await db.readVault()).accounts, accounts);
        var checks = 0;
        await expectLater(
          db.writeVault(
            [accounts.first.copyWith(label: 'Must roll back')],
            [],
            () {
              if (++checks == 2) throw StateError('Session expired');
            },
          ),
          throwsStateError,
        );
        expect((await db.readVault()).accounts, accounts);
        await db.close();
        final bytes = await file.readAsBytes();
        expect(
          String.fromCharCodes(bytes.take(16)),
          isNot(startsWith('SQLite format 3')),
        );
        expect(
          String.fromCharCodes(bytes),
          isNot(contains('sqlcipher-private-0')),
        );
        expect(String.fromCharCodes(bytes), isNot(contains(sample.secret)));
        db = SqlCipherAccountDatabase(createSqlCipherExecutor(file.path, key));
        final opening = Stopwatch()..start();
        expect((await db.readVault()).accounts, accounts);
        opening.stop();
        // Timings include native SQLCipher, Drift and queries.
        debugPrint(
          'SQLCipher native 100 accounts: write ${timer.elapsedMilliseconds}ms, reopen/read ${opening.elapsedMilliseconds}ms',
        );
        await db.close();
        final wrong = Uint8List.fromList(key)..[0] ^= 1;
        db = SqlCipherAccountDatabase(
          createSqlCipherExecutor(file.path, wrong),
        );
        await expectLater(db.readVault(), throwsA(isA<Exception>()));
      } finally {
        await db.close();
        key.fillRange(0, key.length, 0);
        for (final suffix in ['', '-wal', '-shm', '-journal']) {
          final artifact = File('${file.path}$suffix');
          if (await artifact.exists()) await artifact.delete();
        }
      }
    },
  );

  testWidgets(
    'native account-store migration and remembered key unlock preserve 100 accounts',
    (tester) async {
      final folder = await getTemporaryDirectory();
      final file = File(
        path.join(
          folder.path,
          'sqlcipher-store-${DateTime.now().microsecondsSinceEpoch}.db',
        ),
      );
      final vault = SqlCipherAccountVault(
        open: (key) async =>
            SqlCipherAccountDatabase(createSqlCipherExecutor(file.path, key)),
      );
      final app = TestAppHarness();
      try {
        await app.initialize(sqlCipherVault: vault);
        await app.security.setupVaultPassword(() async => 'Vault123!');
        final sample = (await app.store.read()).single;
        final records = List.generate(
          100,
          (index) => sample.copyWith(
            id: 'store-$index',
            notes: 'Private native note $index',
            tags: ['Work'],
          ),
        );
        await app.store.writeWithTags(records, ['Work', 'Unused']);
        app.guard.lock();
        app.keyReads.clear();
        final opening = Stopwatch()..start();
        expect(await app.security.unlockAccounts(), isTrue);
        await app.security.finalizeAccountUnlock();
        expect(await app.store.read(), records);
        expect(await app.store.readTags(), ['Work', 'Unused']);
        opening.stop();
        expect(app.keyReads, isEmpty);
        debugPrint(
          'SQLCipher native account-store 100-account key unlock/read: ${opening.elapsedMilliseconds}ms',
        );
        app.guard.lock();
        await vault.close();
        final data = String.fromCharCodes(await file.readAsBytes());
        expect(data, isNot(contains(sample.secret)));
        expect(data, isNot(contains('Private native note')));
      } finally {
        app.dispose();
        await vault.close();
        for (final suffix in ['', '-wal', '-shm', '-journal']) {
          final artifact = File('${file.path}$suffix');
          if (await artifact.exists()) await artifact.delete();
        }
      }
    },
  );

  testWidgets(
    'native SQLCipher migration preserves an existing device-key vault',
    (tester) async {
      final folder = await getTemporaryDirectory();
      final file = File(
        path.join(
          folder.path,
          'sqlcipher-device-key-${DateTime.now().microsecondsSinceEpoch}.db',
        ),
      );
      final vault = SqlCipherAccountVault(
        open: (key) async =>
            SqlCipherAccountDatabase(createSqlCipherExecutor(file.path, key)),
      );
      final app = TestAppHarness();
      try {
        await app.initialize(sqlCipherVault: vault);
        final expected = await app.store.read();

        // This is the format created by an older release for a vault that
        // used the device key but did not have a user vault password.
        await app.store.setAuthenticationRequired(false);
        expect(await app.store.usesSqlCipher(), isFalse);

        expect(await app.store.read(), expected);
        expect(await app.store.usesSqlCipher(), isTrue);
        expect(app.accountData['authly.accounts.v1'], isNull);

        app.guard.lock();
        app.guard.unlock();
        await app.store.prepareUnlock();
        expect(await app.store.read(), expected);

        await vault.close();
        final data = String.fromCharCodes(await file.readAsBytes());
        expect(data, isNot(contains(expected.single.secret)));
      } finally {
        app.dispose();
        await vault.close();
        for (final suffix in ['', '-wal', '-shm', '-journal']) {
          final artifact = File('${file.path}$suffix');
          if (await artifact.exists()) await artifact.delete();
        }
      }
    },
  );
}
