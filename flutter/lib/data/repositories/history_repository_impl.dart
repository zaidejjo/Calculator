import 'package:drift/drift.dart';

import '../../domain/models/calculation.dart';
import '../../domain/repositories/history_repository.dart';
import '../database/app_database.dart';

/// Concrete implementation of [HistoryRepository] backed by Drift/SQLite.
///
/// ## Architecture
///
/// ```
///   HistoryRepositoryImpl  ←  HistoryRepository (domain contract)
///         ↓
///   AppDatabase  ←  Drift ORM  ←  SQLite
/// ```
///
/// Each method maps between the persistence-oriented `CalculationEntity`
/// (Drift data class) and the domain-layer `Calculation` value object.
///
/// ## Thread Safety
///
/// All Drift operations are serialised through the single `QueryExecutor`
/// connection.  Stream events are delivered on the isolate that created
/// the database, typically the main isolate.  For background graphing
/// workloads, use the isolate‑safe `AppDatabase.productionConnection()`.
class HistoryRepositoryImpl implements HistoryRepository {
  final AppDatabase _db;

  HistoryRepositoryImpl(this._db);

  // ── Read ─────────────────────────────────────────────────────

  @override
  Stream<List<Calculation>> watchHistory() {
    return _db.select(_db.calculations).watch().map(
          (rows) => rows
              .map(_toDomain)
              .toList()
            ..sort(_byMostRecent),
        );
  }

  /// Sorts [Calculation]s most-recent-first using timestamp as the
  /// primary key and database [id] as a tiebreaker (for entries
  /// inserted in the same millisecond).
  static int _byMostRecent(Calculation a, Calculation b) {
    final tsCmp = b.timestamp.compareTo(a.timestamp);
    if (tsCmp != 0) return tsCmp;
    // id is non-null for database entries; fallback covers test
    // scenarios where timestamps collide.
    return (b.id ?? 0).compareTo(a.id ?? 0);
  }

  // ── Write ────────────────────────────────────────────────────

  @override
  Future<void> insertCalculation(String expression, String result) async {
    await _db.into(_db.calculations).insert(
      CalculationEntityCompanion(
        expression: Value(expression),
        result: Value(result),
        timestamp: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> deleteCalculation(int id) async {
    await (_db.delete(_db.calculations)
          ..where((t) => t.id.equals(id)))
        .go();
  }

  @override
  Future<void> clearAllHistory() async {
    await _db.delete(_db.calculations).go();
  }

  // ── Mapping ──────────────────────────────────────────────────

  /// Converts a Drift [CalculationEntity] to a domain [Calculation].
  ///
  /// Drift stores timestamps as [DateTime]; the domain uses
  /// milliseconds-since-epoch [int].  The conversion is lossless
  /// because both represent the same instant.
  Calculation _toDomain(CalculationEntity entity) => Calculation(
        id: entity.id,
        expression: entity.expression,
        result: entity.result,
        timestamp: entity.timestamp.millisecondsSinceEpoch,
      );
}
