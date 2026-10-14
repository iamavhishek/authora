import 'dart:io';

import 'package:authora/data/services/account_transfer_codec.dart';
import 'package:authora/data/services/sqlcipher_account_database.dart';
import 'package:authora/data/services/sqlcipher_executor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

void main() {
  test(
    'native SQLCipher encrypts 100 accounts, reopens with raw key and rejects wrong key',
    () async {
      final folder = await Directory.systemTemp.createTemp('authora-cipher-');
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
        await folder.delete();
      }
    },
  );
}
