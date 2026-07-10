// Domain-layer pure Dart test — run with `dart test` or `flutter test`.
// Requires running `build_runner` first to generate `app_database.g.dart`.

import 'package:test/test.dart';

import '../../../lib/data/database/app_database.dart';
import '../../../lib/data/repositories/history_repository_impl.dart';
import '../../../lib/domain/models/calculation.dart';

/// Extension: converts the first [n] stream events into a future list.
///
/// Uses [Stream.take] + [Stream.toList] — no custom completer needed.
extension TakeToListX<T> on Stream<T> {
  Future<List<T>> takeToList(int count) => take(count).toList();
}

void main() {
  late AppDatabase db;
  late HistoryRepositoryImpl repo;

  setUp(() {
    db = AppDatabase(AppDatabase.testConnection());
    repo = HistoryRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  // ═════════════════════════════════════════════════════════════
  // Insert
  // ═════════════════════════════════════════════════════════════

  group('insertCalculation', () {
    test('adds a calculation to the history', () async {
      await repo.insertCalculation('2 + 2', '4');

      final history = await repo.watchHistory().first;
      expect(history.length, equals(1));
    });

    test('stores expression and result correctly', () async {
      await repo.insertCalculation('sqrt(144)', '12');

      final history = await repo.watchHistory().first;
      expect(history.first.expression, equals('sqrt(144)'));
      expect(history.first.result, equals('12'));
    });

    test('multiple inserts produce the correct count', () async {
      await repo.insertCalculation('1+1', '2');
      await repo.insertCalculation('2+2', '4');
      await repo.insertCalculation('3+3', '6');

      final history = await repo.watchHistory().first;
      expect(history.length, equals(3));
    });

    test('items are ordered most-recent-first', () async {
      await repo.insertCalculation('first', '1');
      await repo.insertCalculation('second', '2');
      await repo.insertCalculation('third', '3');

      final history = await repo.watchHistory().first;
      expect(history[0].result, equals('3'));
      expect(history[1].result, equals('2'));
      expect(history[2].result, equals('1'));
    });

    test('assigns a valid timestamp', () async {
      await repo.insertCalculation('now', 'timestamped');

      final history = await repo.watchHistory().first;
      final ts = history.first.timestamp;
      expect(ts, greaterThan(0));
      // Should be within the last 5 seconds
      expect(ts, closeTo(DateTime.now().millisecondsSinceEpoch, 5000));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Stream Reactivity
  // ═════════════════════════════════════════════════════════════

  group('watchHistory — stream reactivity', () {
    test('emits current state immediately on subscription', () async {
      // Insert before subscribing
      await repo.insertCalculation('pre-existing', 'yes');

      final history = await repo.watchHistory().first;
      expect(history.length, equals(1));
    });

    test('stream reflects state after insert', () async {
      await repo.insertCalculation('a', '1');
      await repo.insertCalculation('b', '2');

      final history = await repo.watchHistory().first;
      expect(history.length, equals(2));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Delete
  // ═════════════════════════════════════════════════════════════

  group('deleteCalculation', () {
    test('removes a single item by id', () async {
      await repo.insertCalculation('keep', '1');
      await repo.insertCalculation('remove', '2');

      // Retrieve the id of "remove" (most recent = "remove")
      var history = await repo.watchHistory().first;
      final removeId = history.first.id;
      if (removeId == null) fail('Expected a non-null id');

      await repo.deleteCalculation(removeId);

      history = await repo.watchHistory().first;
      expect(history.length, equals(1));
      expect(history.first.expression, equals('keep'));
    });

    test('is a no-op for a non-existent id', () async {
      await repo.insertCalculation('a', '1');

      await repo.deleteCalculation(999);

      final history = await repo.watchHistory().first;
      expect(history.length, equals(1));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Clear All
  // ═════════════════════════════════════════════════════════════

  group('clearAllHistory', () {
    test('removes every item from the history', () async {
      await repo.insertCalculation('a', '1');
      await repo.insertCalculation('b', '2');
      await repo.insertCalculation('c', '3');

      await repo.clearAllHistory();

      final history = await repo.watchHistory().first;
      expect(history, isEmpty);
    });

    test('stream reflects empty list after clear', () async {
      await repo.insertCalculation('x', '42');
      await repo.clearAllHistory();

      final history = await repo.watchHistory().first;
      expect(history, isEmpty);
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Edge Cases
  // ═════════════════════════════════════════════════════════════

  group('edge cases', () {
    test('empty history returns an empty list', () async {
      final history = await repo.watchHistory().first;
      expect(history, isEmpty);
    });

    test('inserting after clear produces correct state', () async {
      await repo.insertCalculation('a', '1');
      await repo.clearAllHistory();
      await repo.insertCalculation('b', '2');

      final history = await repo.watchHistory().first;
      expect(history.length, equals(1));
      expect(history.first.expression, equals('b'));
    });

    test('handles expressions with special characters', () async {
      await repo.insertCalculation('sin(π/2) + ½ × 10²', '≈1.0');
      final history = await repo.watchHistory().first;
      expect(history.first.expression, contains('π'));
      expect(history.first.result, equals('≈1.0'));
    });
  });
}
