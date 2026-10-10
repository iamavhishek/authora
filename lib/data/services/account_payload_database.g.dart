// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_payload_database.dart';

// ignore_for_file: type=lint
class $EncryptedVaultRecordsTable extends EncryptedVaultRecords
    with TableInfo<$EncryptedVaultRecordsTable, EncryptedVaultRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EncryptedVaultRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'encrypted_vault_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<EncryptedVaultRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  EncryptedVaultRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EncryptedVaultRecord(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $EncryptedVaultRecordsTable createAlias(String alias) {
    return $EncryptedVaultRecordsTable(attachedDatabase, alias);
  }
}

class EncryptedVaultRecord extends DataClass
    implements Insertable<EncryptedVaultRecord> {
  final String key;
  final String value;
  const EncryptedVaultRecord({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  EncryptedVaultRecordsCompanion toCompanion(bool nullToAbsent) {
    return EncryptedVaultRecordsCompanion(key: Value(key), value: Value(value));
  }

  factory EncryptedVaultRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EncryptedVaultRecord(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  EncryptedVaultRecord copyWith({String? key, String? value}) =>
      EncryptedVaultRecord(key: key ?? this.key, value: value ?? this.value);
  EncryptedVaultRecord copyWithCompanion(EncryptedVaultRecordsCompanion data) {
    return EncryptedVaultRecord(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EncryptedVaultRecord(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EncryptedVaultRecord &&
          other.key == this.key &&
          other.value == this.value);
}

class EncryptedVaultRecordsCompanion
    extends UpdateCompanion<EncryptedVaultRecord> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const EncryptedVaultRecordsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EncryptedVaultRecordsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<EncryptedVaultRecord> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EncryptedVaultRecordsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return EncryptedVaultRecordsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EncryptedVaultRecordsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AccountPayloadDatabase extends GeneratedDatabase {
  _$AccountPayloadDatabase(QueryExecutor e) : super(e);
  $AccountPayloadDatabaseManager get managers =>
      $AccountPayloadDatabaseManager(this);
  late final $EncryptedVaultRecordsTable encryptedVaultRecords =
      $EncryptedVaultRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [encryptedVaultRecords];
}

typedef $$EncryptedVaultRecordsTableCreateCompanionBuilder =
    EncryptedVaultRecordsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$EncryptedVaultRecordsTableUpdateCompanionBuilder =
    EncryptedVaultRecordsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$EncryptedVaultRecordsTableFilterComposer
    extends Composer<_$AccountPayloadDatabase, $EncryptedVaultRecordsTable> {
  $$EncryptedVaultRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EncryptedVaultRecordsTableOrderingComposer
    extends Composer<_$AccountPayloadDatabase, $EncryptedVaultRecordsTable> {
  $$EncryptedVaultRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EncryptedVaultRecordsTableAnnotationComposer
    extends Composer<_$AccountPayloadDatabase, $EncryptedVaultRecordsTable> {
  $$EncryptedVaultRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$EncryptedVaultRecordsTableTableManager
    extends
        RootTableManager<
          _$AccountPayloadDatabase,
          $EncryptedVaultRecordsTable,
          EncryptedVaultRecord,
          $$EncryptedVaultRecordsTableFilterComposer,
          $$EncryptedVaultRecordsTableOrderingComposer,
          $$EncryptedVaultRecordsTableAnnotationComposer,
          $$EncryptedVaultRecordsTableCreateCompanionBuilder,
          $$EncryptedVaultRecordsTableUpdateCompanionBuilder,
          (
            EncryptedVaultRecord,
            BaseReferences<
              _$AccountPayloadDatabase,
              $EncryptedVaultRecordsTable,
              EncryptedVaultRecord
            >,
          ),
          EncryptedVaultRecord,
          PrefetchHooks Function()
        > {
  $$EncryptedVaultRecordsTableTableManager(
    _$AccountPayloadDatabase db,
    $EncryptedVaultRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EncryptedVaultRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$EncryptedVaultRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EncryptedVaultRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EncryptedVaultRecordsCompanion(
                key: key,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => EncryptedVaultRecordsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $EncryptedVaultRecordsTable,
                    EncryptedVaultRecord
                  >(table),
                  BaseReferences<
                    _$AccountPayloadDatabase,
                    $EncryptedVaultRecordsTable,
                    EncryptedVaultRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EncryptedVaultRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AccountPayloadDatabase,
      $EncryptedVaultRecordsTable,
      EncryptedVaultRecord,
      $$EncryptedVaultRecordsTableFilterComposer,
      $$EncryptedVaultRecordsTableOrderingComposer,
      $$EncryptedVaultRecordsTableAnnotationComposer,
      $$EncryptedVaultRecordsTableCreateCompanionBuilder,
      $$EncryptedVaultRecordsTableUpdateCompanionBuilder,
      (
        EncryptedVaultRecord,
        BaseReferences<
          _$AccountPayloadDatabase,
          $EncryptedVaultRecordsTable,
          EncryptedVaultRecord
        >,
      ),
      EncryptedVaultRecord,
      PrefetchHooks Function()
    >;

class $AccountPayloadDatabaseManager {
  final _$AccountPayloadDatabase _db;
  $AccountPayloadDatabaseManager(this._db);
  $$EncryptedVaultRecordsTableTableManager get encryptedVaultRecords =>
      $$EncryptedVaultRecordsTableTableManager(_db, _db.encryptedVaultRecords);
}
