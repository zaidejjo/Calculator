import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Connection factory for production use of [AppDatabase].
///
/// Lives in a separate file so that [AppDatabase] itself does not
/// depend on `path_provider` (which pulls in Flutter's `dart:ui`).
/// This separation allows the domain‑layer unit tests to import
/// [AppDatabase] without any Flutter dependency.
///
/// Usage:
/// ```dart
/// final db = AppDatabase(createProductionExecutor());
/// ```
QueryExecutor createProductionExecutor() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'calculations.sqlite'));
    return NativeDatabase(file);
  });
}
