import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'account_payload_database.g.dart';

class EncryptedVaultRecords extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [EncryptedVaultRecords])
class AccountPayloadDatabase extends _$AccountPayloadDatabase {
  AccountPayloadDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'tokn_accounts'));

  @override
  int get schemaVersion => 1;

  Future<String?> readValue(String key) async => (await (select(
    encryptedVaultRecords,
  )..where((row) => row.key.equals(key))).getSingleOrNull())?.value;

  Future<void> writeValue(String key, String value) async {
    await into(encryptedVaultRecords).insertOnConflictUpdate(
      EncryptedVaultRecordsCompanion.insert(key: key, value: value),
    );
  }

  Future<void> deleteValue(String key) async {
    await (delete(
      encryptedVaultRecords,
    )..where((row) => row.key.equals(key))).go();
  }

  Future<Map<String, String>> readValues(Set<String> keys) async {
    final result = <String, String>{};
    final requested = keys.toList();
    // Stay below SQLite's bind-variable limit on older installations.
    for (var offset = 0; offset < requested.length; offset += 400) {
      final rows = await (select(
        encryptedVaultRecords,
      )..where((row) => row.key.isIn(requested.skip(offset).take(400)))).get();
      result.addEntries(rows.map((row) => MapEntry(row.key, row.value)));
    }
    return result;
  }

  Future<void> writeValues(Map<String, String> values) async {
    if (values.isEmpty) return;
    await batch(
      (batch) => batch.insertAllOnConflictUpdate(
        encryptedVaultRecords,
        values.entries
            .map(
              (entry) => EncryptedVaultRecordsCompanion.insert(
                key: entry.key,
                value: entry.value,
              ),
            )
            .toList(),
      ),
    );
  }
}
