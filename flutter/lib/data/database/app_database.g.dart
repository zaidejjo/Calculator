// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CalculationsTable extends Calculations
    with TableInfo<$CalculationsTable, CalculationEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalculationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _expressionMeta =
      const VerificationMeta('expression');
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
      'expression', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
      'result', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, expression, result, timestamp];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calculations';
  @override
  VerificationContext validateIntegrity(Insertable<CalculationEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('expression')) {
      context.handle(
          _expressionMeta,
          expression.isAcceptableOrUnknown(
              data['expression']!, _expressionMeta));
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('result')) {
      context.handle(_resultMeta,
          result.isAcceptableOrUnknown(data['result']!, _resultMeta));
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalculationEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalculationEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      expression: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}expression'])!,
      result: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}result'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
    );
  }

  @override
  $CalculationsTable createAlias(String alias) {
    return $CalculationsTable(attachedDatabase, alias);
  }
}

class CalculationEntity extends DataClass
    implements Insertable<CalculationEntity> {
  /// Surrogate primary key, auto-incremented by SQLite.
  final int id;

  /// The raw expression string entered by the user (e.g. `"2 + 3 * 4"`).
  final String expression;

  /// The formatted result string (e.g. `"14"`).
  final String result;

  /// The timestamp when this calculation was performed.
  /// Drift stores [DateTime] as an integer (Unix ms) in SQLite.
  final DateTime timestamp;
  const CalculationEntity(
      {required this.id,
      required this.expression,
      required this.result,
      required this.timestamp});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['expression'] = Variable<String>(expression);
    map['result'] = Variable<String>(result);
    map['timestamp'] = Variable<DateTime>(timestamp);
    return map;
  }

  CalculationEntityCompanion toCompanion(bool nullToAbsent) {
    return CalculationEntityCompanion(
      id: Value(id),
      expression: Value(expression),
      result: Value(result),
      timestamp: Value(timestamp),
    );
  }

  factory CalculationEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalculationEntity(
      id: serializer.fromJson<int>(json['id']),
      expression: serializer.fromJson<String>(json['expression']),
      result: serializer.fromJson<String>(json['result']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'expression': serializer.toJson<String>(expression),
      'result': serializer.toJson<String>(result),
      'timestamp': serializer.toJson<DateTime>(timestamp),
    };
  }

  CalculationEntity copyWith(
          {int? id, String? expression, String? result, DateTime? timestamp}) =>
      CalculationEntity(
        id: id ?? this.id,
        expression: expression ?? this.expression,
        result: result ?? this.result,
        timestamp: timestamp ?? this.timestamp,
      );
  CalculationEntity copyWithCompanion(CalculationEntityCompanion data) {
    return CalculationEntity(
      id: data.id.present ? data.id.value : this.id,
      expression:
          data.expression.present ? data.expression.value : this.expression,
      result: data.result.present ? data.result.value : this.result,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalculationEntity(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('result: $result, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, expression, result, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalculationEntity &&
          other.id == this.id &&
          other.expression == this.expression &&
          other.result == this.result &&
          other.timestamp == this.timestamp);
}

class CalculationEntityCompanion extends UpdateCompanion<CalculationEntity> {
  final Value<int> id;
  final Value<String> expression;
  final Value<String> result;
  final Value<DateTime> timestamp;
  const CalculationEntityCompanion({
    this.id = const Value.absent(),
    this.expression = const Value.absent(),
    this.result = const Value.absent(),
    this.timestamp = const Value.absent(),
  });
  CalculationEntityCompanion.insert({
    this.id = const Value.absent(),
    required String expression,
    required String result,
    required DateTime timestamp,
  })  : expression = Value(expression),
        result = Value(result),
        timestamp = Value(timestamp);
  static Insertable<CalculationEntity> custom({
    Expression<int>? id,
    Expression<String>? expression,
    Expression<String>? result,
    Expression<DateTime>? timestamp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expression != null) 'expression': expression,
      if (result != null) 'result': result,
      if (timestamp != null) 'timestamp': timestamp,
    });
  }

  CalculationEntityCompanion copyWith(
      {Value<int>? id,
      Value<String>? expression,
      Value<String>? result,
      Value<DateTime>? timestamp}) {
    return CalculationEntityCompanion(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      result: result ?? this.result,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalculationEntityCompanion(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('result: $result, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CalculationsTable calculations = $CalculationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [calculations];
}

typedef $$CalculationsTableCreateCompanionBuilder = CalculationEntityCompanion
    Function({
  Value<int> id,
  required String expression,
  required String result,
  required DateTime timestamp,
});
typedef $$CalculationsTableUpdateCompanionBuilder = CalculationEntityCompanion
    Function({
  Value<int> id,
  Value<String> expression,
  Value<String> result,
  Value<DateTime> timestamp,
});

class $$CalculationsTableFilterComposer
    extends Composer<_$AppDatabase, $CalculationsTable> {
  $$CalculationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get expression => $composableBuilder(
      column: $table.expression, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get result => $composableBuilder(
      column: $table.result, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));
}

class $$CalculationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CalculationsTable> {
  $$CalculationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expression => $composableBuilder(
      column: $table.expression, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get result => $composableBuilder(
      column: $table.result, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));
}

class $$CalculationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalculationsTable> {
  $$CalculationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
      column: $table.expression, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);
}

class $$CalculationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CalculationsTable,
    CalculationEntity,
    $$CalculationsTableFilterComposer,
    $$CalculationsTableOrderingComposer,
    $$CalculationsTableAnnotationComposer,
    $$CalculationsTableCreateCompanionBuilder,
    $$CalculationsTableUpdateCompanionBuilder,
    (
      CalculationEntity,
      BaseReferences<_$AppDatabase, $CalculationsTable, CalculationEntity>
    ),
    CalculationEntity,
    PrefetchHooks Function()> {
  $$CalculationsTableTableManager(_$AppDatabase db, $CalculationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalculationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalculationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalculationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> expression = const Value.absent(),
            Value<String> result = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
          }) =>
              CalculationEntityCompanion(
            id: id,
            expression: expression,
            result: result,
            timestamp: timestamp,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String expression,
            required String result,
            required DateTime timestamp,
          }) =>
              CalculationEntityCompanion.insert(
            id: id,
            expression: expression,
            result: result,
            timestamp: timestamp,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CalculationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CalculationsTable,
    CalculationEntity,
    $$CalculationsTableFilterComposer,
    $$CalculationsTableOrderingComposer,
    $$CalculationsTableAnnotationComposer,
    $$CalculationsTableCreateCompanionBuilder,
    $$CalculationsTableUpdateCompanionBuilder,
    (
      CalculationEntity,
      BaseReferences<_$AppDatabase, $CalculationsTable, CalculationEntity>
    ),
    CalculationEntity,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CalculationsTableTableManager get calculations =>
      $$CalculationsTableTableManager(_db, _db.calculations);
}
