import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as ffi;

class SqlCipherStorageException implements Exception {
  const SqlCipherStorageException();
  @override
  String toString() => 'Encrypted database access failed.';
}

/// Opens Drift over bundled SQLCipher, with statement logging disabled.
QueryExecutor createSqlCipherExecutor(String path, Uint8List key) {
  if (key.length != 32) {
    throw ArgumentError('A 256-bit database key is required.');
  }
  final copy = Uint8List.fromList(key);
  return NativeDatabase.createInBackground(
    File(path),
    setup: (database) {
      try {
        // Raw 256-bit key: SQLCipher performs no password KDF.
        final hex = copy
            .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
            .join();
        database.execute("PRAGMA key = \"x'$hex'\"");
        final version = database.select('PRAGMA cipher_version');
        final value = version.length == 1 && version.single.length == 1
            ? version.single.values.single
            : null;
        if (value is! String || !RegExp(r'^\d+\.\d+').hasMatch(value)) {
          throw const SqlCipherStorageException();
        }
        database.select('SELECT count(*) FROM sqlite_master');
        database.execute('PRAGMA cipher_memory_security = ON');
        database.select('PRAGMA journal_mode = WAL');
        database.execute('PRAGMA synchronous = NORMAL');
        database.execute('PRAGMA temp_store = MEMORY');
        database.execute('PRAGMA cache_size = -2000');
        database.execute('PRAGMA busy_timeout = 5000');
      } catch (_) {
        throw const SqlCipherStorageException();
      } finally {
        copy.fillRange(0, copy.length, 0);
      }
    },
  ).interceptWith(_CipherErrors(copy));
}

// Native SQLite errors can contain SQL or bound values. Sanitize these while
// preserving application exceptions used to cancel and roll back transactions.
class _CipherErrors extends QueryInterceptor {
  _CipherErrors(this.key);
  final Uint8List key;

  Future<T> _safe<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on ffi.SqliteException {
      throw const SqlCipherStorageException();
    }
  }

  @override
  Future<bool> ensureOpen(
    QueryExecutor executor,
    QueryExecutorUser user,
  ) async {
    try {
      return await _safe(() => executor.ensureOpen(user));
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  @override
  Future<void> close(QueryExecutor inner) async {
    key.fillRange(0, key.length, 0);
    await _safe(inner.close);
  }

  @override
  Future<void> commitTransaction(TransactionExecutor inner) =>
      _safe(inner.send);
  @override
  Future<void> rollbackTransaction(TransactionExecutor inner) =>
      _safe(inner.rollback);
  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) => _safe(() => executor.runBatched(statements));
  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _safe(() => executor.runCustom(statement, args));
  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _safe(() => executor.runInsert(statement, args));
  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _safe(() => executor.runUpdate(statement, args));
  @override
  Future<int> runDelete(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _safe(() => executor.runDelete(statement, args));
  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _safe(() => executor.runSelect(statement, args));
}
