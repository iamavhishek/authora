import 'dart:convert';

import 'package:authora/domain/models/authenticator_account.dart';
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
    final legacyIds = <String>[];
    final accounts = <AuthenticatorAccount>[];
    for (final row in rows) {
      final json = jsonDecode(row.record) as Map<String, dynamic>;
      final config = json['config'];
      final type = config is Map ? config['type'] : null;
      if (type == 'motp' || type == 'yaotp') {
        legacyIds.add(row.id);
        continue;
      }
      accounts.add(AuthenticatorAccount.fromJson(json));
    }
    if (legacyIds.isNotEmpty) {
      // One-time removal of unsupported Mobile-OTP/Yandex accounts. The
      // encrypted DB remains consistent; a delete failure is retried on the
      // next read because the rows are skipped either way.
      try {
        await (delete(
          vaultAccounts,
        )..where((row) => row.id.isIn(legacyIds))).go();
      } catch (_) {}
    }
    final tags = await (select(
      vaultMetadata,
    )..where((row) => row.key.equals('tags'))).getSingleOrNull();
    return (
      accounts: accounts,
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
