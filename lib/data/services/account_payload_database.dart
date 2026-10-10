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
}
