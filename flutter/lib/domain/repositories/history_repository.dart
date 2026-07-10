import '../models/calculation.dart';

/// Abstract repository for calculation history persistence.
///
/// Lives in the **domain layer** — no data-layer or framework dependency.
/// Implementations reside in `data/repositories/` and handle the
/// Drift → domain model mapping.
abstract class HistoryRepository {
  /// Watches the full history ordered by most-recent-first.
  ///
  /// Emits a new list whenever a calculation is inserted, deleted,
  /// or the entire history is cleared.  The stream never closes
  /// (it is hot for the lifetime of the database connection).
  Stream<List<Calculation>> watchHistory();

  /// Persists a new calculation entry.
  ///
  /// [expression] is the raw input string, [result] is the formatted
  /// output.  The timestamp is generated automatically.
  Future<void> insertCalculation(String expression, String result);

  /// Deletes a single calculation by its database [id].
  Future<void> deleteCalculation(int id);

  /// Removes every entry from the history.
  Future<void> clearAllHistory();
}
