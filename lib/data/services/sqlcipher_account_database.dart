import 'dart:convert';

import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:drift/drift.dart';

part 'sqlcipher_account_database.g.dart';

class VaultAccounts extends Table {
  TextColumn get id => text()();
  TextColumn get record => text()();
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

class VaultMetadata extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [VaultAccounts, VaultMetadata])
class SqlCipherAccountDatabase extends _$SqlCipherAccountDatabase {
  SqlCipherAccountDatabase(super.executor);
  @override
  int get schemaVersion => 1;

  Future<({List<AuthenticatorAccount> accounts, List<String> tags})>
  readVault() async {
    final rows = await (select(
      vaultAccounts,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    final tags = await (select(
      vaultMetadata,
    )..where((row) => row.key.equals('tags'))).getSingleOrNull();
    return (
      accounts: rows
          .map(
            (row) => AuthenticatorAccount.fromJson(
              jsonDecode(row.record) as Map<String, dynamic>,
            ),
          )
          .toList(),
      tags: tags == null
          ? const <String>[]
          : (jsonDecode(tags.value) as List).cast<String>(),
    );
  }

  Future<void> writeVault(
    List<AuthenticatorAccount> accounts,
    List<String> tags,
    void Function() checkSession,
  ) async {
    final ids = accounts.map((account) => account.id).toSet();
    if (ids.length != accounts.length) {
      throw const FormatException('Duplicate account ID.');
    }
    await transaction(() async {
      checkSession();
      final old = {
        for (final row in await select(vaultAccounts).get()) row.id: row,
      };
      await batch((batch) {
        for (var i = 0; i < accounts.length; i++) {
          final account = accounts[i];
          final json = jsonEncode(account.toJson());
          if (old[account.id]?.record != json ||
              old[account.id]?.position != i) {
            batch.insert(
              vaultAccounts,
              VaultAccountsCompanion.insert(
                id: account.id,
                record: json,
                position: i,
              ),
              mode: InsertMode.insertOrReplace,
            );
          }
        }
        batch.insert(
          vaultMetadata,
          VaultMetadataCompanion.insert(key: 'tags', value: jsonEncode(tags)),
          mode: InsertMode.insertOrReplace,
        );
        batch.insert(
          vaultMetadata,
          VaultMetadataCompanion.insert(key: 'initialized', value: 'true'),
          mode: InsertMode.insertOrReplace,
        );
      });
      await (delete(vaultAccounts)..where((row) => row.id.isNotIn(ids))).go();
      checkSession();
    });
  }
}
