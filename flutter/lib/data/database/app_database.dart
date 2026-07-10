import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'app_database.g.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Table Definition
// ─────────────────────────────────────────────────────────────────────────────

/// The `calculations` table persisted in SQLite.
///
/// Uses a distinct data-class name (`CalculationEntity`) to avoid naming
/// collisions with the domain-layer [Calculation] model.
@DataClassName('CalculationEntity')
class Calculations extends Table {
  /// Surrogate primary key, auto-incremented by SQLite.
  IntColumn get id => integer().autoIncrement()();

  /// The raw expression string entered by the user (e.g. `"2 + 3 * 4"`).
  TextColumn get expression => text()();

  /// The formatted result string (e.g. `"14"`).
  TextColumn get result => text()();

  /// The timestamp when this calculation was performed.
  /// Drift stores [DateTime] as an integer (Unix ms) in SQLite.
  DateTimeColumn get timestamp => dateTime()();

  /// Descending index on [timestamp] for efficient
  /// "most recent first" queries.
  /// ([id] is automatically the primary key due to `autoIncrement()`.)
  @override
  List<TableIndex> get indices => [
        TableIndex(
          name: 'idx_calculations_timestamp',
          columns: {
            IndexedColumn(#timestamp, orderBy: OrderingMode.desc),
          },
        ),
      ];
}

// ─────────────────────────────────────────────────────────────────────────────
// Database Class
// ─────────────────────────────────────────────────────────────────────────────

/// Production-grade SQLite database backed by Drift.
///
/// ## Performance
///
/// - **WAL journal mode** — concurrent readers never block writers (and vice
///   versa), critical for smooth UI updates while graphing.
/// - **synchronous = NORMAL** — balances crash safety with 2–3× write
///   throughput over FULL.
///
/// Both PRAGMAs are applied on every open via [migration.beforeOpen].
///
/// ## Usage (Production)
///
/// ```dart
/// final db = AppDatabase(createProductionExecutor());
/// ```
///
/// ## Usage (Tests)
///
/// ```dart
/// final db = AppDatabase(AppDatabase.testConnection());
/// ```
@DriftDatabase(tables: [Calculations])
class AppDatabase extends _$AppDatabase {
  /// Creates the database with the given [executor].
  ///
  /// Production: pass `createProductionExecutor()` (from `app_database_factory.dart`)
  /// Testing:    pass `AppDatabase.testConnection()`
  AppDatabase(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 1;

  /// Configures WAL journaling, synchronous mode, and creates indices
  /// on every database open.
  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA journal_mode = WAL;');
          await customStatement('PRAGMA synchronous = NORMAL;');
        },
      );

  /// Creates an in-memory [QueryExecutor] suitable for unit tests.
  ///
  /// No file I/O, no platform dependencies — runs in pure Dart.
  static QueryExecutor testConnection() => NativeDatabase.memory();
}
