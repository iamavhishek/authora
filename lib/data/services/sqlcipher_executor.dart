import 'package:drift/backends.dart';
import 'package:drift/drift.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

class SqlCipherStorageException implements Exception {
  const SqlCipherStorageException();
  @override
  String toString() => 'Encrypted database access failed.';
}

/// Drift adapter for the native SQLCipher plugin. Statement logging stays off.
class SqlCipherExecutor extends DelegatedDatabase {
  SqlCipherExecutor(String path, Uint8List key)
    : super(_CipherDelegate(path, key), logStatements: false);
  @override
  bool get isSequential => true;
}

class _CipherDelegate extends DatabaseDelegate {
  _CipherDelegate(this.path, Uint8List key) : key = Uint8List.fromList(key) {
    if (key.length != 32) {
      throw ArgumentError('A 256-bit database key is required.');
    }
  }
  final String path;
  final Uint8List key;
  sql.Database? _database;
  @override
  bool get isOpen => _database != null;
  @override
  late final DbVersionDelegate versionDelegate = _Version(this);
  @override
  TransactionDelegate get transactionDelegate => const NoTransactionDelegate();
  sql.Database get database => _database!;
  @override
  Future<void> open(QueryExecutorUser user) async {
    try {
      // SQLCipher interprets this exact blob-literal form as a raw 32-byte
      // key, avoiding password derivation on each database open.
      final hex = key
          .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
          .join();
      final db = await sql.openDatabase(
        path,
        password: "x'$hex'",
        singleInstance: false,
      );
      try {
        final version = await db.rawQuery('PRAGMA cipher_version');
        final value = version.length == 1 && version.single.length == 1
            ? version.single.values.single
            : null;
        if (version.isEmpty ||
            value is! String ||
            !RegExp(r'^\d+\.\d+').hasMatch(value)) {
          throw StateError('SQLCipher is unavailable.');
        }
        await db.rawQuery('SELECT count(*) FROM sqlite_master');
        await db.execute('PRAGMA cipher_memory_security = ON');
        _database = db;
      } catch (_) {
        await db.close();
        rethrow;
      }
    } catch (_) {
      throw const SqlCipherStorageException();
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  @override
  Future<void> close() async {
    key.fillRange(0, key.length, 0);
    final db = _database;
    _database = null;
    await db?.close();
  }

  @override
  Future<void> runCustom(String statement, List<Object?> args) =>
      _safe(() => database.execute(statement, args));
  @override
  Future<int> runInsert(String statement, List<Object?> args) =>
      _safe(() => database.rawInsert(statement, args));
  @override
  Future<QueryResult> runSelect(String statement, List<Object?> args) async =>
      _safe(
        () async =>
            QueryResult.fromRows(await database.rawQuery(statement, args)),
      );
  @override
  Future<int> runUpdate(String statement, List<Object?> args) =>
      _safe(() => database.rawUpdate(statement, args));

  Future<T> _safe<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } catch (_) {
      throw const SqlCipherStorageException();
    }
  }

  @override
  Future<void> runBatched(BatchedStatements statements) async {
    final batch = database.batch();
    for (final application in statements.arguments) {
      batch.execute(
        statements.statements[application.statementIndex],
        application.arguments,
      );
    }
    // Drift owns the surrounding transaction; apply sends one native call.
    await _safe(() => batch.apply(noResult: true));
  }
}

class _Version extends DynamicVersionDelegate {
  _Version(this.delegate);
  final _CipherDelegate delegate;
  @override
  Future<int> get schemaVersion async =>
      (await delegate.database.rawQuery('PRAGMA user_version'))
              .single
              .values
              .single
          as int;
  @override
  Future<void> setSchemaVersion(int version) =>
      delegate.database.execute('PRAGMA user_version = $version');
}
