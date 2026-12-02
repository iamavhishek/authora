import 'dart:async';
import 'dart:io';

import 'package:authora/data/services/sqlcipher_account_database.dart';
import 'package:authora/data/services/sqlcipher_executor.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Owns the encrypted connection. Its database file is separate from the
/// legacy vault so migration can be verified before switching the pointer.
class SqlCipherAccountVault {
  static bool get supported =>
      !kIsWeb &&
      {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.windows,
      }.contains(defaultTargetPlatform);
  SqlCipherAccountVault({
    Future<SqlCipherAccountDatabase> Function(Uint8List)? open,
    Future<String> Function()? databasePath,
  }) : _open = open ?? _openNative,
       _databasePath = databasePath ?? _defaultDatabasePath;
  final Future<SqlCipherAccountDatabase> Function(Uint8List) _open;
  final Future<String> Function() _databasePath;
  SqlCipherAccountDatabase? _database;
  Future<void> _closing = Future.value();
  int _epoch = 0;
  final _operations = <Future<void>>{};

  static Future<String> _defaultDatabasePath() async {
    final folder = await getApplicationSupportDirectory();
    return path.join(folder.path, 'tokn_sqlcipher.db');
  }

  static Future<SqlCipherAccountDatabase> _openNative(Uint8List key) async {
    return SqlCipherAccountDatabase(
      createSqlCipherExecutor(await _defaultDatabasePath(), key),
    );
  }

  /// Whether the encrypted database file exists on disk.
  ///
  /// Only checks the filesystem: it never reads or decrypts the database, so it
  /// is safe to call before the app-access challenge. When the location cannot
  /// be determined the file is treated as present so a working install is never
  /// classified as orphaned.
  Future<bool> databaseFileExists() async {
    try {
      return await File(await _databasePath()).exists();
    } catch (_) {
      return true;
    }
  }

  SqlCipherAccountDatabase get database =>
      _database ?? (throw StateError('The encrypted database is locked.'));
  bool get isOpen => _database != null;

  Future<T> run<T>(
    Future<T> Function(SqlCipherAccountDatabase) operation,
  ) async {
    final db = database;
    final epoch = _epoch;
    final finished = Completer<void>();
    _operations.add(finished.future);
    try {
      final result = await operation(db);
      if (epoch != _epoch) throw StateError('Database access expired.');
      return result;
    } finally {
      finished.complete();
      _operations.remove(finished.future);
    }
  }

  Future<void> open(Uint8List key) async {
    final epoch = _epoch;
    await _closing;
    if (epoch != _epoch) throw StateError('Database access expired.');
    if (_database != null) return;
    final copy = Uint8List.fromList(key);
    SqlCipherAccountDatabase? db;
    try {
      db = await _open(copy);
      await db.customSelect('SELECT count(*) FROM sqlite_master').get();
      if (epoch != _epoch) throw StateError('Database access expired.');
      _database = db;
    } catch (_) {
      await db?.close();
      rethrow;
    } finally {
      copy.fillRange(0, copy.length, 0);
    }
  }

  void lock() {
    _epoch++;
    final db = _database;
    _database = null;
    final pending = List<Future<void>>.of(_operations);
    if (db != null) {
      // Let an active transaction roll back before closing its connection.
      // New operations are rejected immediately by the cleared pointer. A
      // close failure must not poison the chain: the connection is being
      // discarded, and the next open() has to work without a restart.
      _closing = _closing.then((_) async {
        try {
          await Future.wait(pending);
          await db.close();
        } catch (_) {
          // Ignore: the connection is already unusable and discarded.
        }
      });
    }
  }

  Future<void> close() async {
    lock();
    await _closing;
  }
}
