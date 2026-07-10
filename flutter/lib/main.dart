import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'bloc/calculator/calculator_bloc.dart';
import 'bloc/history/history_bloc.dart';
import 'data/database/app_database.dart';
import 'data/database/app_database_factory.dart';
import 'data/repositories/history_repository_impl.dart';
import 'domain/repositories/history_repository.dart';
import 'presentation/pages/calculator/calculator_page.dart';
import 'presentation/theme/app_theme.dart';

// ═════════════════════════════════════════════════════════════════════════════
// Entry Point
// ═════════════════════════════════════════════════════════════════════════════

/// Application entry point.
///
/// 1. Initialises the Flutter framework binding.
/// 2. Ensures [ScreenUtil] can read accurate screen metrics.
/// 3. Creates the production [AppDatabase] (Drift/SQLite with WAL mode).
/// 4. Wires up the BLoC layer with [HistoryRepositoryImpl].
/// 5. Launches [CalculatorApp] as the root widget.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();

  final database = AppDatabase(createProductionExecutor());
  runApp(CalculatorApp(database: database));
}

// ═════════════════════════════════════════════════════════════════════════════
// CalculatorApp — Root Widget
// ═════════════════════════════════════════════════════════════════════════════

/// Root application widget.
///
/// Owns the [AppDatabase] lifecycle and injects [CalculatorBloc] and
/// [HistoryBloc] into the widget tree via [MultiBlocProvider].
///
/// ## DI Architecture
///
/// ```
/// main()
///   └─ AppDatabase (singleton, closed on app dispose)
///        └─ HistoryRepositoryImpl
///             ├─ CalculatorBloc ───── BlocProvider<CalculatorBloc>
///             └─ HistoryBloc   ───── BlocProvider<HistoryBloc>
///                    └─ MaterialApp
///                           └─ CalculatorPage
/// ```
class CalculatorApp extends StatefulWidget {
  /// The database instance shared across all repositories.
  final AppDatabase database;

  const CalculatorApp({super.key, required this.database});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  late final HistoryRepository _repository;
  late final CalculatorBloc _calculatorBloc;
  late final HistoryBloc _historyBloc;

  @override
  void initState() {
    super.initState();
    // Build the repository and BLoCs once — they live as long as the app.
    _repository = HistoryRepositoryImpl(widget.database);
    _calculatorBloc = CalculatorBloc(historyRepository: _repository);
    _historyBloc = HistoryBloc(historyRepository: _repository);
  }

  @override
  void dispose() {
    // Tear down BLoCs and database connection gracefully.
    unawaited(_calculatorBloc.close());
    unawaited(_historyBloc.close());
    unawaited(widget.database.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(393, 852), // iPhone 15 Pro baseline
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, _) => MultiBlocProvider(
        providers: [
          BlocProvider<CalculatorBloc>.value(value: _calculatorBloc),
          BlocProvider<HistoryBloc>.value(value: _historyBloc),
        ],
        child: MaterialApp(
          title: 'CalculatorSuite',
          debugShowCheckedModeBanner: false,

          // ── Dark-only Apple Design System ───────────────
          theme: AppTheme.dark,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,

          // ── Home Screen ────────────────────────────────
          home: const CalculatorPage(),

          // ── Localisation (English + Arabic baseline) ───
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
          ],
          locale: const Locale('en'),
          localeResolutionCallback: (
            Locale? locale,
            Iterable<Locale> supportedLocales,
          ) {
            // Fall back to English when an unsupported locale is requested.
            for (final supported in supportedLocales) {
              if (supported.languageCode == locale?.languageCode) {
                return supported;
              }
            }
            return const Locale('en');
          },
        ),
      ),
    );
  }
}
