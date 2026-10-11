// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sqlcipher_account_database.dart';

// ignore_for_file: type=lint
class $VaultAccountsTable extends VaultAccounts
    with TableInfo<$VaultAccountsTable, VaultAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaultAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordMeta = const VerificationMeta('record');
  @override
  late final GeneratedColumn<String> record = GeneratedColumn<String>(
    'record',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, record, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vault_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<VaultAccount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('record')) {
      context.handle(
        _recordMeta,
        record.isAcceptableOrUnknown(data['record']!, _recordMeta),
      );
    } else if (isInserting) {
      context.missing(_recordMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VaultAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VaultAccount(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      record: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $VaultAccountsTable createAlias(String alias) {
    return $VaultAccountsTable(attachedDatabase, alias);
  }
}

class VaultAccount extends DataClass implements Insertable<VaultAccount> {
  final String id;
  final String record;
  final int position;
  const VaultAccount({
    required this.id,
    required this.record,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['record'] = Variable<String>(record);
    map['position'] = Variable<int>(position);
    return map;
  }

  VaultAccountsCompanion toCompanion(bool nullToAbsent) {
    return VaultAccountsCompanion(
      id: Value(id),
      record: Value(record),
      position: Value(position),
    );
  }

  factory VaultAccount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VaultAccount(
      id: serializer.fromJson<String>(json['id']),
      record: serializer.fromJson<String>(json['record']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'record': serializer.toJson<String>(record),
      'position': serializer.toJson<int>(position),
    };
  }

  VaultAccount copyWith({String? id, String? record, int? position}) =>
      VaultAccount(
        id: id ?? this.id,
        record: record ?? this.record,
        position: position ?? this.position,
      );
  VaultAccount copyWithCompanion(VaultAccountsCompanion data) {
    return VaultAccount(
      id: data.id.present ? data.id.value : this.id,
      record: data.record.present ? data.record.value : this.record,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VaultAccount(')
          ..write('id: $id, ')
          ..write('record: $record, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, record, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VaultAccount &&
          other.id == this.id &&
          other.record == this.record &&
          other.position == this.position);
}

class VaultAccountsCompanion extends UpdateCompanion<VaultAccount> {
  final Value<String> id;
  final Value<String> record;
  final Value<int> position;
  final Value<int> rowid;
  const VaultAccountsCompanion({
    this.id = const Value.absent(),
    this.record = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VaultAccountsCompanion.insert({
    required String id,
    required String record,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       record = Value(record),
       position = Value(position);
  static Insertable<VaultAccount> custom({
    Expression<String>? id,
    Expression<String>? record,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (record != null) 'record': record,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VaultAccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? record,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return VaultAccountsCompanion(
      id: id ?? this.id,
      record: record ?? this.record,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (record.present) {
      map['record'] = Variable<String>(record.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaultAccountsCompanion(')
          ..write('id: $id, ')
          ..write('record: $record, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VaultMetadataTable extends VaultMetadata
    with TableInfo<$VaultMetadataTable, VaultMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaultMetadataTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'vault_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<VaultMetadataData> instance, {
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
  VaultMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VaultMetadataData(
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
  $VaultMetadataTable createAlias(String alias) {
    return $VaultMetadataTable(attachedDatabase, alias);
  }
}

class VaultMetadataData extends DataClass
    implements Insertable<VaultMetadataData> {
  final String key;
  final String value;
  const VaultMetadataData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  VaultMetadataCompanion toCompanion(bool nullToAbsent) {
    return VaultMetadataCompanion(key: Value(key), value: Value(value));
  }

  factory VaultMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VaultMetadataData(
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

  VaultMetadataData copyWith({String? key, String? value}) =>
      VaultMetadataData(key: key ?? this.key, value: value ?? this.value);
  VaultMetadataData copyWithCompanion(VaultMetadataCompanion data) {
    return VaultMetadataData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VaultMetadataData(')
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
      (other is VaultMetadataData &&
          other.key == this.key &&
          other.value == this.value);
}

class VaultMetadataCompanion extends UpdateCompanion<VaultMetadataData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const VaultMetadataCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VaultMetadataCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<VaultMetadataData> custom({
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

  VaultMetadataCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return VaultMetadataCompanion(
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
    return (StringBuffer('VaultMetadataCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$SqlCipherAccountDatabase extends GeneratedDatabase {
  _$SqlCipherAccountDatabase(QueryExecutor e) : super(e);
  $SqlCipherAccountDatabaseManager get managers =>
      $SqlCipherAccountDatabaseManager(this);
  late final $VaultAccountsTable vaultAccounts = $VaultAccountsTable(this);
  late final $VaultMetadataTable vaultMetadata = $VaultMetadataTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    vaultAccounts,
    vaultMetadata,
  ];
}

typedef $$VaultAccountsTableCreateCompanionBuilder =
    VaultAccountsCompanion Function({
      required String id,
      required String record,
      required int position,
      Value<int> rowid,
    });
typedef $$VaultAccountsTableUpdateCompanionBuilder =
    VaultAccountsCompanion Function({
      Value<String> id,
      Value<String> record,
      Value<int> position,
      Value<int> rowid,
    });

class $$VaultAccountsTableFilterComposer
    extends Composer<_$SqlCipherAccountDatabase, $VaultAccountsTable> {
  $$VaultAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VaultAccountsTableOrderingComposer
    extends Composer<_$SqlCipherAccountDatabase, $VaultAccountsTable> {
  $$VaultAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VaultAccountsTableAnnotationComposer
    extends Composer<_$SqlCipherAccountDatabase, $VaultAccountsTable> {
  $$VaultAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get record =>
      $composableBuilder(column: $table.record, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$VaultAccountsTableTableManager
    extends
        RootTableManager<
          _$SqlCipherAccountDatabase,
          $VaultAccountsTable,
          VaultAccount,
          $$VaultAccountsTableFilterComposer,
          $$VaultAccountsTableOrderingComposer,
          $$VaultAccountsTableAnnotationComposer,
          $$VaultAccountsTableCreateCompanionBuilder,
          $$VaultAccountsTableUpdateCompanionBuilder,
          (
            VaultAccount,
            BaseReferences<
              _$SqlCipherAccountDatabase,
              $VaultAccountsTable,
              VaultAccount
            >,
          ),
          VaultAccount,
          PrefetchHooks Function()
        > {
  $$VaultAccountsTableTableManager(
    _$SqlCipherAccountDatabase db,
    $VaultAccountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaultAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaultAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaultAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> record = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaultAccountsCompanion(
                id: id,
                record: record,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String record,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => VaultAccountsCompanion.insert(
                id: id,
                record: record,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VaultAccountsTable, VaultAccount>(table),
                  BaseReferences<
                    _$SqlCipherAccountDatabase,
                    $VaultAccountsTable,
                    VaultAccount
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaultAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$SqlCipherAccountDatabase,
      $VaultAccountsTable,
      VaultAccount,
      $$VaultAccountsTableFilterComposer,
      $$VaultAccountsTableOrderingComposer,
      $$VaultAccountsTableAnnotationComposer,
      $$VaultAccountsTableCreateCompanionBuilder,
      $$VaultAccountsTableUpdateCompanionBuilder,
      (
        VaultAccount,
        BaseReferences<
          _$SqlCipherAccountDatabase,
          $VaultAccountsTable,
          VaultAccount
        >,
      ),
      VaultAccount,
      PrefetchHooks Function()
    >;
typedef $$VaultMetadataTableCreateCompanionBuilder =
    VaultMetadataCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$VaultMetadataTableUpdateCompanionBuilder =
    VaultMetadataCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$VaultMetadataTableFilterComposer
    extends Composer<_$SqlCipherAccountDatabase, $VaultMetadataTable> {
  $$VaultMetadataTableFilterComposer({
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

class $$VaultMetadataTableOrderingComposer
    extends Composer<_$SqlCipherAccountDatabase, $VaultMetadataTable> {
  $$VaultMetadataTableOrderingComposer({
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

class $$VaultMetadataTableAnnotationComposer
    extends Composer<_$SqlCipherAccountDatabase, $VaultMetadataTable> {
  $$VaultMetadataTableAnnotationComposer({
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

class $$VaultMetadataTableTableManager
    extends
        RootTableManager<
          _$SqlCipherAccountDatabase,
          $VaultMetadataTable,
          VaultMetadataData,
          $$VaultMetadataTableFilterComposer,
          $$VaultMetadataTableOrderingComposer,
          $$VaultMetadataTableAnnotationComposer,
          $$VaultMetadataTableCreateCompanionBuilder,
          $$VaultMetadataTableUpdateCompanionBuilder,
          (
            VaultMetadataData,
            BaseReferences<
              _$SqlCipherAccountDatabase,
              $VaultMetadataTable,
              VaultMetadataData
            >,
          ),
          VaultMetadataData,
          PrefetchHooks Function()
        > {
  $$VaultMetadataTableTableManager(
    _$SqlCipherAccountDatabase db,
    $VaultMetadataTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaultMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaultMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaultMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => VaultMetadataCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => VaultMetadataCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VaultMetadataTable, VaultMetadataData>(table),
                  BaseReferences<
                    _$SqlCipherAccountDatabase,
                    $VaultMetadataTable,
                    VaultMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaultMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$SqlCipherAccountDatabase,
      $VaultMetadataTable,
      VaultMetadataData,
      $$VaultMetadataTableFilterComposer,
      $$VaultMetadataTableOrderingComposer,
      $$VaultMetadataTableAnnotationComposer,
      $$VaultMetadataTableCreateCompanionBuilder,
      $$VaultMetadataTableUpdateCompanionBuilder,
      (
        VaultMetadataData,
        BaseReferences<
          _$SqlCipherAccountDatabase,
          $VaultMetadataTable,
          VaultMetadataData
        >,
      ),
      VaultMetadataData,
      PrefetchHooks Function()
    >;

class $SqlCipherAccountDatabaseManager {
  final _$SqlCipherAccountDatabase _db;
  $SqlCipherAccountDatabaseManager(this._db);
  $$VaultAccountsTableTableManager get vaultAccounts =>
      $$VaultAccountsTableTableManager(_db, _db.vaultAccounts);
  $$VaultMetadataTableTableManager get vaultMetadata =>
      $$VaultMetadataTableTableManager(_db, _db.vaultMetadata);
}
