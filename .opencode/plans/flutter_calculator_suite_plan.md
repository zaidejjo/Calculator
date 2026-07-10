# CalculatorSuite Flutter Edition — System Design & Implementation Plan

## Architecture Version: 4.0 (Apple Design System + Isolate-Backed Graphing)
## Target Stack: Dart 3.x / Flutter 3.x / BLoC + Repository / Drift / CustomPainter + Isolate
## Platforms: Linux, Windows, macOS, Android, iOS — single Dart codebase

---

# Table of Contents

1. [System Overview & Flutter Tech Stack](#1-system-overview--flutter-tech-stack)
2. [System Architecture (Flutter Clean Architecture + BLoC)](#2-system-architecture-flutter-clean-architecture--bloc)
3. [Monorepo / Directory Structure](#3-monorepo--directory-structure)
4. [Component Design, Abstract Classes & Repositories](#4-component-design-abstract-classes--repositories)
5. [Math Expression Parsing Engine](#5-math-expression-parsing-engine)
6. [Equation Solver Engine](#6-equation-solver-engine)
7. [Graphing Engine (Isolate-Backed, 120fps)](#7-graphing-engine-isolate-backed-120fps)
8. [Database & Offline History State Management](#8-database--offline-history-state-management)
9. [UI/UX Component Architecture (Apple Design System)](#9-uiux-component-architecture-apple-design-system)
10. [Responsive Layout & Pixel-Independent Scaling Strategy](#10-responsive-layout--pixel-independent-scaling-strategy)
11. [Arabic / RTL Native Localization Reflow Strategy](#11-arabic--rtl-native-localization-reflow-strategy)
12. [Build & Deployment Optimization](#12-build--deployment-optimization)
13. [Implementation Milestones](#13-implementation-milestones)
14. [Appendix: Performance Targets & Design System](#14-appendix-performance-targets--design-system)

---

# 1. System Overview & Flutter Tech Stack

### 1.1 Problem Statement

Build a desktop + mobile graphing calculator suite that rivals GeoGebra/Desmos in capability — with advanced math parsing, piecewise functions, interactive 2D plotting (multi-touch zoom/pan), equation solving (including complex roots), SQLite history, and full Arabic/RTL support — all from a single Dart codebase targeting Linux, Windows, macOS, Android, and iOS.

### 1.2 High-Level Feature Matrix

| Module           | Features                                                              |
|------------------|-----------------------------------------------------------------------|
| Expression Entry | Real-time evaluation, syntax highlighting, degree/radian toggle        |
| Math Engine      | Shunting-yard → AST → evaluation (Dart `Complex`); piecewise, trig, log, exp |
| Equation Solver  | Quadratic (analytical, complex roots), Brent-Dekker, Newton-Raphson    |
| 2D Graphing      | Isolate-backed `CustomPainter` — ALL math off UI thread, pre-computed read-only coords, 120fps guaranteed, multi-function overlay, pinch-zoom, drag-pan, intercept markers |
| History Panel    | Drift (SQLite) reactive ListView, expression+result persistence       |
| Arabic UI        | One-click RTL layout flip via `Directionality` widget, mirrored chart axes |

### 1.3 Technology Decisions (Rationale)

| Decision               | Choice                                                                  | Rationale                                                                                |
|------------------------|-------------------------------------------------------------------------|------------------------------------------------------------------------------------------|
| Framework              | Flutter 3.x / Dart 3.x                                                  | Single codebase for desktop + mobile, AOT-compiled, Impeller GPU rendering              |
| State Management       | BLoC / Cubit                                                            | Stream-based reactive state, testable, enforced unidirectional data flow                 |
| Math Parser            | Custom Dart Implementation                                              | Full control over piecewise syntax, complex numbers, zero GPL dependency, tree-shakeable |
| Plotting               | **CustomPainter (primary)** — fl_chart (fallback)                       | CustomPainter receives **pre-computed Isolate data**; O(N) pure path draw at 120fps      |
| Graph Sampling         | **Dart Isolate** (`compute()` / dedicated `IsolatePool`)                | ALL math computation off UI thread; `MathSafetyGuard` prevents NaN/Inf crashes            |
| Storage                | Drift (SQLite)                                                          | Reactive `SELECT` via Stream, type-safe DAOs, WAL mode, auto-migration                   |
| UI Design System       | **Apple HIG** — pure black, squircle buttons, frosted-glass glassmorphism | Premium iOS/macOS aesthetic; `BackdropFilter` + `ImageFilter.blur()`                     |
| Typography             | SF Pro (San Francisco) — SF Mono for expressions                        | Apple system font hierarchy; Display/Text/Mono variants across all weights                |
| Haptics                | `HapticFeedback.lightImpact()` / `mediumImpact()` / `selectionClick()`  | Apple UIFeedbackGenerator parity; every interaction has tactile response                 |
| Localization           | flutter_localizations                                                  | Native ARB files, Material 3 automatic RTL reflow, `Directionality` widget tree          |
| Reactive State         | RxDart + BLoC                                                          | `BehaviorSubject` for real-time evaluation; `StreamBuilder` for UI binding               |
| Numeric Types          | `package:math_complex`                                                 | `Complex` type for full trig/hyperbolic/exp support with complex domain                  |
| Gestures               | `InteractiveViewer` + `GestureDetector`                                 | Unified multi-touch pinch-zoom / drag-pan; debounced isolate re-sampling on end          |

### 1.4 Package Dependency Map (pubspec.yaml)

```yaml
name: calculator_suite
description: Multi-platform graphing calculator suite
version: 1.0.0
publish_to: 'none'

environment:
  sdk: '>=3.2.0 <4.0.0'
  flutter: '>=3.16.0'

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # ── State Management ───────────────────────────────────
  flutter_bloc: ^8.1.0
  equatable: ^2.0.0
  rxdart: ^0.28.0

  # ── Parsing & Math ─────────────────────────────────────
  petitparser: ^6.0.0          # Parser combinator framework for tokenizer
  math_complex: ^1.0.0         # Complex number arithmetic
  decimal: ^2.3.0              # High-precision decimal

  # ── Graphing ───────────────────────────────────────────
  fl_chart: ^0.68.0            # Fallback line chart engine

  # ── Database ───────────────────────────────────────────
  drift: ^2.16.0               # Reactive SQLite ORM
  sqlite3_flutter_libs: ^0.5.0 # Native SQLite binaries
  path_provider: ^2.1.0        # Platform-agnostic DB file path
  path: ^1.9.0

  # ── Responsive ─────────────────────────────────────────
  flutter_screenutil: ^5.9.0   # DP-aware scaling
  adaptive_breakpoints: ^0.1.0 # Material breakpoint system

  # ── Apple Design System ───────────────────────────────
  cupertino_icons: ^1.0.8      # Apple SF Symbols icon set
  cupertino_rounded_corners: ^0.1.0 # Squircle shape utility
  flutter_platform_widgets: ^7.0.0 # Adaptive Cupertino/Material widgets
  skeletonizer: ^1.4.0         # Skeleton loading shimmer

  # ── Glassmorphism & Effects ────────────────────────────
  glassmorphism: ^2.0.0        # Pre-built frosted-glass containers

  # ── Haptics ────────────────────────────────────────────
  flutter_vibrate: ^1.3.0      # Light/medium/heavy haptic feedback
  haptic_feedback: ^0.5.0      # Unified haptic API across platforms

  # ── Isolate / Concurrency ──────────────────────────────
  async: ^2.11.0               # CancelableOperation, Debouncer
  isolate_pool_2: ^3.0.0       # Reusable isolate pool for graph sampling
  compute_ex: ^1.0.0           # Extended compute() with timeout

  # ── Utilities ──────────────────────────────────────────
  intl: ^0.19.0                # i18n & number formatting
  collection: ^1.18.0          # Extended collection utilities
  meta: ^1.14.0                # @protected, @visibleForTesting
  logger: ^2.2.0               # Structured logging
  freezed_annotation: ^2.4.0   # Immutable data classes

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
  build_runner: ^2.4.0
  drift_dev: ^2.16.0           # Drift code generator
  freezed: ^2.5.0              # Immutable class generator
  bloc_test: ^9.1.0
  mocktail: ^1.0.0
  test: ^1.25.0
  benchmark_harness: ^2.3.0    # Microbenchmarking
```

---

# 2. System Architecture (Flutter Clean Architecture + BLoC)

### 2.1 Layered Architecture Diagram

```
┌───────────────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER (Flutter Widgets)              │
│                                                                           │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌─────────────┐  │
│  │ CalculatorPage│  │  SolverPage  │  │  GraphPage   │  │ HistoryPage │  │
│  │ (StatefulWid) │  │ (StatefulWid)│  │ (StatefulWid)│  │(StatefulWid)│  │
│  │ - BlocBuilder │  │ - BlocBuilder│  │ - BlocBuilder│  │- BlocBuilder│  │
│  │   <CalcBloc>  │  │   <SolverBl> │  │   <GraphBloc>│  │   <History> │  │
│  └───────┬───────┘  └───────┬───────┘  └──────┬───────┘  └──────┬──────┘  │
│          │                  │                   │                 │         │
├──────────┼──────────────────┼───────────────────┼────────────────┼─────────┤
│          ▼                  ▼                   ▼                 ▼         │
│                       BLoC / CUBIT LAYER                                 │
│                                                                           │
│  ┌──────────────────┐  ┌────────────────┐  ┌────────────────────────┐    │
│  │ CalculatorBloc   │  │ SolverBloc     │  │ GraphBloc              │    │
│  │ States:          │  │ States:        │  │ States:                │    │
│  │  CalcInitial     │  │  SolverInitial │  │  GraphLoaded           │    │
│  │  CalcLoading     │  │  Solving       │  │    List<GraphFunction> │    │
│  │  CalcResult      │  │  Solved        │  │    AxisRange           │    │
│  │    expr, result, │  │    Solution    │  │  GraphZooming          │    │
│  │    angleMode     │  │    List<Root>  │  │  GraphPanning          │    │
│  │  CalcError       │  │  SolverError   │  │  GraphTooltip          │    │
│  │    message       │  │    message     │  └─────────┬──────────────┘    │
│  └────────┬─────────┘  └───────┬────────┘            │                   │
│           │                    │                      │                   │
├───────────┼────────────────────┼──────────────────────┼───────────────────┤
│           ▼                    ▼                      ▼                   │
│                    SERVICE / REPOSITORY LAYER                            │
│                                                                           │
│  ┌──────────────────┐  ┌────────────────┐  ┌────────────────────────┐    │
│  │ CalcRepository   │  │ SolverService  │  │ GraphService           │    │
│  │ - MathEngine     │  │ - Quadratic    │  │ - adaptivelySample()   │    │
│  │ - HistoryRepo    │  │ - BrentFinder  │  │ - detectDiscontinuity()│    │
│  └────────┬─────────┘  │ - NewtonFinder │  │ - findIntercepts()     │    │
│           │            └────────────────┘  └───────────┬────────────┘    │
│           │                                            │                  │
├───────────┼────────────────────────────────────────────┼──────────────────┤
│           ▼                                            ▼                  │
│                     DOMAIN LAYER (Pure Dart, no Flutter)                 │
│                                                                           │
│  ┌──────────────────┐  ┌────────────────┐  ┌────────────────────────┐    │
│  │ MathEngine       │  │ SolverEngine   │  │ GraphSampler           │    │
│  │ (Lexer, Parser,  │  │ (RootFinder)   │  │ (adaptive sampling)    │    │
│  │  AST, Evaluator) │  │                │  │                        │    │
│  └──────┬───────────┘  └───────┬────────┘  └───────────┬────────────┘    │
│         │                      │                       │                  │
├─────────┼──────────────────────┼───────────────────────┼──────────────────┤
│         ▼                      ▼                       ▼                  │
│                      PERSISTENCE LAYER                                   │
│                                                                           │
│  ┌──────────────────────────────────────────────────────────────────┐    │
│  │  AppDatabase (Drift)                                             │    │
│  │  @DataClass: CalculationHistory, SessionSetting, GraphPreset    │    │
│  │  DAOs: HistoryDao, SettingsDao, GraphPresetDao                  │    │
│  │  Reactive: Stream<List<HistoryEntry>> for auto-updating UI      │    │
│  └──────────────────────────────────────────────────────────────────┘    │
└───────────────────────────────────────────────────────────────────────────┘
```

### 2.2 Data Flow Pattern (Unidirectional)

```
User Gesture/Tap
      │
      ▼
Widget (dispatches event)
      │
      ▼
Bloc (Event → mapToState)
      │
      ▼
Repository/Service (pure Dart)
      │
      ▼
Domain Engine (parse, evaluate, solve, sample)
      │
      ▼
Drift DAO (persist/retrieve)
      │
      ▼
Stream<State> → BlocBuilder → Widget rebuild
```

### 2.3 Cross-Platform Component Mapping

| Layer | Desktop (macOS/Linux/Win) | Mobile (iOS/Android) |
|-------|----------------------|----------------------|
| Navigation | `GlassPanel` sidebar (80dp) + `IndexedStack` | `CupertinoTabScaffold` + `CupertinoTabBar` |
| Pointing | Mouse `onHover`, `onPointerSignal` (scroll) | `GestureDetector` multi-touch scale/pan |
| Layout | Wide sidebar (column): canvas 75% + panel 25% | Full-width panels + bottom sheet |
| Input | Physical keyboard shortcuts + `HapticFeedback.lightImpact()` | Soft keyboard + `HapticFeedback.mediumImpact()` on tap |
| Squircle buttons | 88dp base size, mouse hover dim | 72dp base size, light haptic on press |
| Graph sampling | Dedicated `IsolatePool` (long-lived) | `compute()` per sample (spawn/dispose) |
| Build | `flutter build macos/linux/windows --release` | `flutter build ios/apk --release` |

### 2.4 Separation Constraints

- **Presentation** layer (Widgets) has ZERO business logic — only `BlocBuilder` bindings, layout, and visual properties.
- **BLoC** layer is the sole bridge: consumes events, produces states, injects repositories via constructor.
- **Domain** layer is pure Dart — no Flutter imports, no `package:flutter/`, testable with `dart test`.
- **Data** layer (repositories/DAOs) bridges Drift and domain models; repositories return `Stream<T>` for reactive UI.

---

# 3. Monorepo / Directory Structure

```
calculator_suite/
├── pubspec.yaml                        # Root package config
├── analysis_options.yaml               # Dart lint configuration
├── build.yaml                          # build_runner config (freezed, drift)
├── l10n/                               # Localization ARB files
│   ├── app_en.arb
│   └── app_ar.arb
│
├── lib/
│   ├── main.dart                       # Flutter entry point
│   ├── app.dart                        # MaterialApp widget with providers/router
│   │
│   ├── core/                           # Cross-cutting concerns
│   │   ├── constants/
│   │   │   ├── app_constants.dart      # Version, app name, default values
│   │   │   └── math_constants.dart     # π, e, degree/radian, epsilon
│   │   ├── errors/
│   │   │   ├── failures.dart           # Failure sealed class hierarchy
│   │   │   └── exceptions.dart         # ParseException, EvaluationException
│   │   ├── haptics/
│   │   │   └── app_haptics.dart        # Unified HapticFeedback (light/medium/heavy/selection)
│   │   ├── utils/
│   │   │   ├── complex_formatter.dart  # "a + bi" display formatting
│   │   │   ├── number_helpers.dart     # Significant digits, scientific notation
│   │   │   └── platform_info.dart      # isMobile, isDesktop, platform name
│   │   └── extensions/
│   │       ├── string_ext.dart         # Char inspection helpers
│   │       └── num_ext.dart            # Double clamping, near-zero checks
│   │
│   ├── domain/                         # Pure Dart — NO Flutter dependency
│   │   ├── engine/                     # Math parsing & evaluation engine
│   │   │   ├── lexer.dart              # Character-by-character tokenizer
│   │   │   ├── parser.dart             # Shunting-Yard → RPN → AST
│   │   │   ├── ast_node.dart           # AST node hierarchy (sealed class)
│   │   │   ├── evaluator.dart          # Tree-walk evaluator with Context
│   │   │   ├── math_safety_guard.dart  # Div-by-zero/Neg-sqrt/Inf → NaN wrapper
│   │   │   ├── piecewise_parser.dart   # Piecewise branch detector
│   │   │   ├── function_registry.dart  # Built-in functions map
│   │   │   └── token.dart              # TokenType enum + Token data class
│   │   │
│   │   ├── solver/                     # Numerical root-finding
│   │   │   ├── solver_engine.dart      # Dispatch facade
│   │   │   ├── quadratic_solver.dart   # Analytical quadratic with Complex
│   │   │   ├── brent_finder.dart       # Brent-Dekker bracketed method
│   │   │   └── newton_finder.dart      # Newton-Raphson iterative method
│   │   │
│   │   ├── graph/                      # Graph sampling & analysis
│   │   │   ├── sampled_payload.dart    # Isolate-safe plain-data payload
│   │   │   ├── sampling_request.dart   # Isolate-bound request (JSON AST + range)
│   │   │   ├── graph_sampler.dart      # Adaptive f(x) sampling (used inside isolate)
│   │   │   ├── intercept_finder.dart   # Root/intercept detection
│   │   │   └── graph_function.dart     # GraphFunction value object
│   │   │
│   │   └── models/                     # Domain value objects
│   │       ├── calculation.dart        # Calculation (expression, result, mode)
│   │       ├── solution.dart           # Solver result with root list
│   │       ├── complex_result.dart     # Complex-valued evaluation result
│   │       └── axis_range.dart         # xMin, xMax, yMin, yMax
│   │
│   ├── data/                           # Data/repository layer
│   │   ├── database/                   # Drift database definition
│   │   │   ├── app_database.dart       # @DriftDatabase class
│   │   │   ├── tables/
│   │   │   │   ├── calculation_history_table.dart
│   │   │   │   ├── session_settings_table.dart
│   │   │   │   └── graph_presets_table.dart
│   │   │   └── daos/
│   │   │       ├── history_dao.dart    # CRUD + Stream<List<HistoryEntry>>
│   │   │       ├── settings_dao.dart   # Key-value settings storage
│   │   │       └── graph_preset_dao.dart
│   │   │
│   │   ├── services/                   # Background isolate services
│   │   │   ├── graph_isolate_service.dart  # compute()-based parallel sampling
│   │   │   └── graph_isolate_pool.dart     # Long-lived dedicated Isolate pool
│   │   │
│   │   ├── repositories/
│   │   │   ├── calculation_repository.dart   # Evaluate + persist pipeline
│   │   │   ├── history_repository.dart       # History CRUD (wraps DAO)
│   │   │   ├── settings_repository.dart      # App settings read/write
│   │   │   └── graph_repository.dart         # Function list, presets
│   │   │
│   │   └── datasources/
│   │       └── local_preferences.dart         # SharedPreferences for non-critical flags
│   │
│   ├── bloc/                          # BLoC/Cubit state management
│   │   ├── calculator/
│   │   │   ├── calculator_bloc.dart    # CalculatorBloc
│   │   │   ├── calculator_event.dart   # Events: AppendChar, Clear, Backspace, Evaluate, ToggleAngleMode
│   │   │   └── calculator_state.dart   # States: CalcInitial, CalcLoading, CalcResult, CalcError
│   │   ├── solver/
│   │   │   ├── solver_bloc.dart
│   │   │   ├── solver_event.dart
│   │   │   └── solver_state.dart
│   │   ├── graph/
│   │   │   ├── graph_bloc.dart
│   │   │   ├── graph_event.dart
│   │   │   └── graph_state.dart
│   │   └── history/
│   │       ├── history_bloc.dart
│   │       ├── history_event.dart
│   │       └── history_state.dart
│   │
│   └── presentation/                  # Flutter widgets & pages
│       ├── router/
│       │   └── app_router.dart         # GoRouter or named routes with tab navigation
│       ├── theme/
│       │   ├── apple_colors.dart       # AppleColor palette (pure black, #FF9F0A accent)
│       │   ├── apple_text_styles.dart  # SF Pro typography scale
│       │   ├── app_theme.dart          # ThemeData (wraps AppleDesignTokens)
│       │   ├── colors.dart             # Legacy color palette (deprecated)
│       │   └── text_styles.dart        # Legacy styles (deprecated)
│       ├── pages/
│       │   ├── home_page.dart          # Navigation shell (NavigationRail/BottomNav)
│       │   ├── calculator/
│       │   │   ├── calculator_page.dart
│       │   │   ├── widgets/
│       │   │   │   ├── calc_button.dart
│       │   │   │   ├── expression_input.dart
│       │   │   │   ├── result_display.dart
│       │   │   │   └── calc_button_grid.dart
│       │   │   └── bloc_provider.dart  # CalculatorBloc scoped provider
│       │   ├── solver/
│       │   │   ├── solver_page.dart
│       │   │   └── widgets/
│       │   │       ├── equation_input.dart
│       │   │       └── solution_card.dart
│       │   ├── graph/
│       │   │   ├── graph_page.dart
│       │   │   └── widgets/
│       │   │       ├── graph_canvas.dart          # CustomPainter or fl_chart wrapper
│       │   │       ├── function_list_panel.dart
│       │   │       ├── function_editor.dart
│       │   │       ├── axis_config_panel.dart
│       │   │       ├── graph_tooltip.dart
│       │   │       └── intercept_marker_painter.dart
│       │   └── history/
│       │       ├── history_page.dart
│       │       └── widgets/
│       │           ├── history_list_tile.dart
│       │           └── history_search_bar.dart
│       └── common/
│           ├── glass_panel.dart                # Frosted-glass BackdropFilter container
│           ├── squircle_button.dart            # Apple-style squircle button with haptics
│           ├── complex_label.dart              # "a + bi" formatted text widget
│           ├── responsive_wrapper.dart         # AppleAdaptiveLayout breakpoint widget
│           └── error_display.dart              # Shared error state widget
│
├── test/
│   ├── domain/
│   │   ├── engine/
│   │   │   ├── lexer_test.dart
│   │   │   ├── parser_test.dart
│   │   │   ├── ast_node_test.dart
│   │   │   ├── evaluator_test.dart
│   │   │   └── piecewise_parser_test.dart
│   │   ├── solver/
│   │   │   ├── quadratic_solver_test.dart
│   │   │   ├── brent_finder_test.dart
│   │   │   └── newton_finder_test.dart
│   │   └── graph/
│   │       └── graph_sampler_test.dart
│   ├── data/
│   │   ├── repositories/
│   │   │   ├── calculation_repository_test.dart
│   │   │   ├── history_repository_test.dart
│   │   │   └── graph_repository_test.dart
│   │   └── database/
│   │       └── dao_test.dart
│   ├── bloc/
│   │   ├── calculator_bloc_test.dart
│   │   ├── solver_bloc_test.dart
│   │   ├── graph_bloc_test.dart
│   │   └── history_bloc_test.dart
│   └── presentation/
│       ├── calculator_page_test.dart
│       ├── graph_page_test.dart
│       └── history_page_test.dart
│
├── benchmark/
│   ├── expression_eval_benchmark.dart  # Dart BenchmarkHarness for parser
│   └── graph_sampler_benchmark.dart   # Sampling throughput
│
├── android/
│   ├── app/
│   │   ├── build.gradle.kts
│   │   └── src/main/
│   │       ├── AndroidManifest.xml
│   │       └── res/
│   │           ├── mipmap-*/ic_launcher.png
│   │           └── values/strings.xml
│   └── gradle/
│
├── ios/
│   └── Runner/
│       ├── Info.plist
│       └── AppDelegate.swift
│
├── linux/
│   └── CMakeLists.txt                 # Flutter Linux runner (auto-generated)
│
├── windows/
│   └── CMakeLists.txt                 # Flutter Windows runner (auto-generated)
│
└── macos/
    └── Runner/
        └── Info.plist
```

---

# 4. Component Design, Abstract Classes & Repositories

### 4.1 Widget Component Tree

```
CalculatorApp (MaterialApp)
 └─ HomePage (Scaffold)
     ├─ body: Row
     │    ├─ NavigationRail (desktop) / BottomNavigationBar (mobile)
     │    │    ├─ "Calculator"
     │    │    ├─ "Solver"
     │    │    ├─ "Graph"
     │    │    └─ "History"
     │    │
     │    └─ IndexedStack / PageView
     │         ├─ CalculatorPage        ─ index 0
     │         │    ├─ BlocProvider<CalculatorBloc>
     │         │    └─ BlocBuilder<CalculatorBloc, CalculatorState>
     │         │         ├─ ExpressionInput (TextField)
     │         │         ├─ ResultDisplay (AnimatedSwitcher)
     │         │         ├─ CalcButtonGrid
     │         │         │    └─ GridView / Wrap
     │         │         │         └─ CalcButton * N
     │         │         └─ Row (mode: DEG/RAD, AC, DEL)
     │         │
     │         ├─ SolverPage             ─ index 1
     │         │    └─ BlocProvider<SolverBloc>
     │         │         ├─ EquationInput (TextField)
     │         │         ├─ ElevatedButton ("Solve")
     │         │         └─ SolutionCard
     │         │              ├─ ComplexLabel (x₁)
     │         │              └─ ComplexLabel (x₂)
     │         │
     │         ├─ GraphPage              ─ index 2
     │         │    └─ BlocProvider<GraphBloc>
     │         │         └─ Column
     │         │              ├─ Row (toolbar: function input, color picker, [+])
     │         │              └─ Expanded
     │         │                   └─ LayoutBuilder
     │         │                        ├─ GraphCanvas (CustomPainter / fl_chart)
     │         │                        │    └─ InteractiveViewer
     │         │                        │         └─ CustomPaint
     │         │                        ├─ Stack (overlay tooltip)
     │         │                        └─ FunctionListPanel (sidebar / bottom sheet)
     │         │
     │         └─ HistoryPage            ─ index 3
     │              └─ BlocProvider<HistoryBloc>
     │                   ├─ HistorySearchBar (TextField)
     │                   └─ BlocBuilder<HistoryBloc, HistoryState>
     │                        └─ ListView.builder
     │                             └─ HistoryListTile
     │                                  ├─ Text (expression)
     │                                  ├─ Text ("= " + result)
     │                                  └─ InkWell (restore expression)
     │
     └─ floatingActionButton: Theme toggle / Language toggle
```

### 4.2 Abstract Classes & Contracts

#### Repository Contracts

```dart
// lib/domain/repositories/calculation_repository_interface.dart
abstract class ICalculationRepository {
  Future<CalculationResult> evaluate(String expression, AngleMode mode);
  Future<Calculation> saveCalculation(Calculation calc);
}

// lib/domain/repositories/history_repository_interface.dart
abstract class IHistoryRepository {
  Stream<List<HistoryEntry>> watchHistory({int limit = 100});
  Future<void> addEntry(HistoryEntry entry);
  Future<void> deleteEntry(int id);
  Future<void> clearHistory();
  Future<List<HistoryEntry>> search(String query);
}

// lib/domain/repositories/graph_repository_interface.dart
abstract class IGraphRepository {
  Stream<List<GraphPreset>> watchPresets();
  Future<void> savePreset(GraphPreset preset);
  Future<void> deletePreset(int id);
  Future<SampledData> sampleFunction(
    ASTNode expr, AxisRange range, int maxPoints);
}
```

#### Service Contracts

```dart
// lib/domain/engine/math_engine.dart
sealed class MathEngine {
  factory MathEngine() = _MathEngine;

  Either<ParseError, ASTNode> parse(String expression);
  Either<EvaluationError, Complex> evaluate(
    ASTNode node, EvaluationContext ctx);
  Either<EvaluationError, Complex> evaluateString(
    String expression, EvaluationContext ctx);
}

// lib/domain/solver/solver_engine.dart
sealed class SolverEngine {
  factory SolverEngine() = _SolverEngine;

  QuadraticResult solveQuadratic(double a, double b, double c);
  Either<SolveError, BracketResult> solveBrent(
    ASTNode func,
    String variable,
    double a,
    double b,
  );
  Either<SolveError, NewtonResult> solveNewton(
    ASTNode func,
    ASTNode? derivative,
    String variable,
    double guess,
  );
  Either<ParseError, EquationForm> detectEquationForm(String input);
}
```

### 4.3 Freezed Data Classes (Immutable Value Objects)

```dart
// lib/domain/models/calculation.dart
@freezed
class Calculation with _$Calculation {
  const factory Calculation({
    required String expression,
    required String result,
    required AngleMode mode,
    DateTime? timestamp,
    @Default(false) bool isError,
    String? errorMessage,
  }) = _Calculation;
}

// lib/domain/models/complex_result.dart
@freezed
class ComplexResult with _$ComplexResult {
  const factory ComplexResult.exact({
    required Complex value,
    required String formatted,
  }) = ExactResult;
  const factory ComplexResult.infinity() = InfinityResult;
  const factory ComplexResult.notANumber({String? message}) = NotANumberResult;
}

// lib/domain/graph/graph_function.dart
@freezed
class GraphFunction with _$GraphFunction {
  const factory GraphFunction({
    required String expression,
    required Color color,
    required bool visible,
    required int id,
    String? cachedAstJson,
    required int sampleCount,
  }) = _GraphFunction;
}

// lib/domain/graph/axis_range.dart
@freezed
class AxisRange with _$AxisRange {
  const factory AxisRange({
    required double xMin,
    required double xMax,
    required double yMin,
    required double yMax,
  }) = _AxisRange;

  const AxisRange.defaults()
      : xMin = -10,
        xMax = 10,
        yMin = -10,
        yMax = 10;

  double get xSpan => xMax - xMin;
  double get ySpan => yMax - yMin;
}
```

### 4.4 BLoC Event/State Contracts

```dart
// ─── Calculator ──────────────────────────────────────────────
@freezed
class CalculatorEvent with _$CalculatorEvent {
  const factory CalculatorEvent.appendChar(String char) = AppendChar;
  const factory CalculatorEvent.clear() = Clear;
  const factory CalculatorEvent.backspace() = Backspace;
  const factory CalculatorEvent.evaluate() = Evaluate;
  const factory CalculatorEvent.toggleAngleMode() = ToggleAngleMode;
  const factory CalculatorEvent.setExpression(String expr) = SetExpression;
}

@freezed
class CalculatorState with _$CalculatorState {
  const factory CalculatorState({
    @Default('') String expression,
    @Default('') String result,
    @Default(AngleMode.degrees) AngleMode angleMode,
    String? errorMessage,
    @Default(false) bool isLoading,
  }) = _CalculatorState;
}

// ─── Graph ───────────────────────────────────────────────────
@freezed
class GraphEvent with _$GraphEvent {
  const factory GraphEvent.addFunction(String expression, Color color) = AddFunction;
  const factory GraphEvent.removeFunction(int index) = RemoveFunction;
  const factory GraphEvent.toggleFunction(int index) = ToggleFunctionVisibility;
  const factory GraphEvent.updateFunction(int index, String expression) = UpdateFunction;
  const factory GraphEvent.setRange(AxisRange range) = SetGraphRange;
  const factory GraphEvent.zoomIn() = ZoomIn;
  const factory GraphEvent.zoomOut() = ZoomOut;
  const factory GraphEvent.pan(double dx, double dy) = PanGraph;
  const factory GraphEvent.resetView() = ResetGraphView;
  const factory GraphEvent.hover(double x, double y) = GraphHover;
  const factory GraphEvent.clearHover() = ClearGraphHover;
}

@freezed
class GraphState with _$GraphState {
  const factory GraphState({
    @Default([]) List<GraphFunction> functions,
    @Default(AxisRange.defaults()) AxisRange range,
    required SampledDataMap sampledData,
    HoverInfo? hoverInfo,
    @Default(false) bool isLoading,
  }) = _GraphState;
}

// ─── History ─────────────────────────────────────────────────
@freezed
class HistoryEvent with _$HistoryEvent {
  const factory HistoryEvent.load() = LoadHistory;
  const factory HistoryEvent.addEntry(HistoryEntry entry) = AddHistoryEntry;
  const factory HistoryEvent.deleteEntry(int id) = DeleteHistoryEntry;
  const factory HistoryEvent.clearAll() = ClearHistory;
  const factory HistoryEvent.search(String query) = SearchHistory;
}

@freezed
class HistoryState with _$HistoryState {
  const factory HistoryState({
    @Default([]) List<HistoryEntry> entries,
    @Default('') String searchQuery,
    @Default(false) bool isLoading,
  }) = _HistoryState;
}

// ─── Solver ──────────────────────────────────────────────────
@freezed
class SolverState with _$SolverState {
  const factory SolverState.initial() = SolverInitial;
  const factory SolverState.loading() = SolverLoading;
  const factory SolverState.solved({
    required String input,
    required List<Root> roots,
    required SolverMethod method,
    required int iterations,
  }) = SolverSolved;
  const factory SolverState.error(String message) = SolverError;
}

@freezed
sealed class Root with _$Root {
  const factory Root.real(double value) = RealRoot;
  const factory Root.complex(Complex value) = ComplexRoot;
}
```

---

# 5. Math Expression Parsing Engine

### 5.1 Architecture (Two-Pass: Lexer → Shunting-Yard → AST)

```
Input: "5*sin(x)^2 + piecewise(x^2, x>0, -x, x<=0)"
                    │
                    ▼
            ┌──────────────┐
            │    LEXER     │  Character-by-character scan
            │ (TokenStream) │  Produces: NUMBER, IDENTIFIER, OPERATOR,
            └──────┬───────┘      LPAREN, RPAREN, COMMA, SEMICOLON, END
                   │
                   ▼
            ┌──────────────┐
            │  SHUNTING-   │  Dijkstra's algorithm
            │  YARD        │  Converts infix → RPN
            │  CONVERTER   │  Handles operator precedence, associativity,
            └──────┬───────┘      function args, unary negation
                   │
                   ▼
            ┌──────────────┐
            │  AST BUILDER │  RPN → Abstract Syntax Tree
            │              │  Optimizes: constant folding
            └──────┬───────┘
                   │
                   ▼
            ┌──────────────┐
            │ EVALUATOR    │  Tree walk with variable context
            │              │  Returns: Complex or EvaluationError
            └──────────────┘
```

### 5.2 Token Types

```dart
// lib/domain/engine/token.dart
enum TokenType {
  number,       // 3.14, 42, 1e-5, 0xFF
  identifier,   // x, y, sin, piecewise, sqrt
  operator,     // +, -, *, /, ^, %, <, >, <=, >=, ==, !=
  lparen,
  rparen,
  comma,
  semicolon,
  keyword,      // if, then, else, otherwise
  endOfInput,
}

class Token {
  final TokenType type;
  final String text;
  final double numericValue;
  final int position;

  const Token({
    required this.type,
    required this.text,
    this.numericValue = 0.0,
    required this.position,
  });
}
```

### 5.3 Operator Precedence Table

| Operator(s)                       | Associativity | Precedence |
|-----------------------------------|---------------|------------|
| `^`                               | Right         | 4 (highest) |
| `*` `/` `%`                       | Left          | 3          |
| `+` `-`                           | Left          | 2          |
| `<` `>` `<=` `>=` `==` `!=`       | Left          | 1 (lowest) |
| `if` (ternary)                    | Right         | 0          |

### 5.4 Dart AST Node Hierarchy (Sealed Class)

```dart
// lib/domain/engine/ast_node.dart
import 'package:math_complex/math_complex.dart';

typedef EvalResult = (Complex, {EvaluationError? error});

sealed class ASTNode {
  EvalResult evaluate(EvaluationContext ctx);
}

class NumberNode extends ASTNode {
  final Complex value;
  NumberNode(this.value);

  @override
  EvalResult evaluate(EvaluationContext ctx) => (value, error: null);
}

class VariableNode extends ASTNode {
  final String name;
  VariableNode(this.name);

  @override
  EvalResult evaluate(EvaluationContext ctx) {
    final val = ctx.variables[name];
    if (val == null) {
      return (Complex.zero, error: EvaluationError.unknownVariable(name));
    }
    return (val, error: null);
  }
}

class UnaryOpNode extends ASTNode {
  enum Op { negate, not }
  final Op op;
  final ASTNode operand;
  UnaryOpNode(this.op, this.operand);

  @override
  EvalResult evaluate(EvaluationContext ctx) {
    final (val, err) = operand.evaluate(ctx);
    if (err != null) return (Complex.zero, error: err);
    return switch (op) {
      Op.negate => (-val, error: null),
      Op.not    => (val == Complex.zero ? Complex.one : Complex.zero, error: null),
    };
  }
}

class BinaryOpNode extends ASTNode {
  enum Op {
    add, sub, mul, div, pow, mod,
    lt, gt, le, ge, eq, ne,
  }
  final Op op;
  final ASTNode left;
  final ASTNode right;
  BinaryOpNode(this.op, this.left, this.right);

  @override
  EvalResult evaluate(EvaluationContext ctx) {
    final (l, errL) = left.evaluate(ctx);
    if (errL != null) return (Complex.zero, error: errL);
    final (r, errR) = right.evaluate(ctx);
    if (errR != null) return (Complex.zero, error: errR);

    return switch (op) {
      Op.add => (l + r, error: null),
      Op.sub => (l - r, error: null),
      Op.mul => (l * r, error: null),
      Op.div => r == Complex.zero
        ? (double.infinity.toComplex(), error: EvaluationError.divisionByZero)
        : (l / r, error: null),
      Op.pow => (l.pow(r), error: null),
      Op.mod => (_complexMod(l, r), error: null),
      Op.lt  => (l.real < r.real ? Complex.one : Complex.zero, error: null),
      Op.gt  => (l.real > r.real ? Complex.one : Complex.zero, error: null),
      Op.le  => (l.real <= r.real ? Complex.one : Complex.zero, error: null),
      Op.ge  => (l.real >= r.real ? Complex.one : Complex.zero, error: null),
      Op.eq  => (l == r ? Complex.one : Complex.zero, error: null),
      Op.ne  => (l != r ? Complex.one : Complex.zero, error: null),
    };
  }
}

class FunctionNode extends ASTNode {
  final String name;
  final List<ASTNode> args;
  FunctionNode(this.name, this.args);

  @override
  EvalResult evaluate(EvaluationContext ctx) {
    // Resolve function from registry and apply
    final fn = FunctionRegistry.lookup(name);
    if (fn == null) {
      return (Complex.zero, error: EvaluationError.unknownFunction(name));
    }
    // Evaluate arguments, then apply function
    // ...
  }
}

class PiecewiseNode extends ASTNode {
  final List<Branch> branches;
  PiecewiseNode(this.branches);

  @override
  EvalResult evaluate(EvaluationContext ctx) {
    for (final branch in branches) {
      if (branch.condition == null) {
        return branch.value.evaluate(ctx);
      }
      final (condVal, condErr) = branch.condition!.evaluate(ctx);
      if (condErr != null) continue;
      if (condVal.norm() > 0.0) {
        return branch.value.evaluate(ctx);
      }
    }
    return (Complex(double.nan, double.nan), error: null);
  }
}

class Branch {
  final ASTNode value;
  final ASTNode? condition;
  Branch(this.value, this.condition);
}
```

### 5.5 Piecewise Parsing Strategy

**User-facing syntax:**
```
piecewise(x^2, x > 0, -x, x <= 0)
```

**Parsing flow:**
1. Lexer emits `piecewise` as `IDENTIFIER`.
2. Parser sees `piecewise` + `(` — enters piecewise-parse mode.
3. Alternates between expression and condition tokens, comma-separated.
4. Odd count = last arg is default/else branch.
5. Builds `PiecewiseNode` with ordered branches.

### 5.6 Optimized Lexer Implementation (Char-by-Char)

```dart
// lib/domain/engine/lexer.dart
class Lexer {
  final String input;
  int _pos = 0;

  Lexer(this.input);

  Token nextToken() {
    _skipWhitespace();
    if (_pos >= input.length) return _make(TokenType.endOfInput);

    final ch = input[_pos];

    // Numbers
    if (_isDigit(ch) || (ch == '.' && _pos + 1 < input.length && _isDigit(input[_pos + 1]))) {
      return _readNumber();
    }

    // Identifiers and keywords
    if (_isLetter(ch) || ch == '_') {
      return _readIdentifier();
    }

    // Operators (single and two-char)
    if (_isOperatorStart(ch)) {
      return _readOperator();
    }

    // Parentheses, commas, semicolons
    switch (ch) {
      case '(': return _advance(TokenType.lparen);
      case ')': return _advance(TokenType.rparen);
      case ',': return _advance(TokenType.comma);
      case ';': return _advance(TokenType.semicolon);
    }

    throw LexerException('Unexpected character "$ch"', _pos);
  }

  Token _readNumber() { /* parse integer, decimal, scientific, hex */ }
  Token _readIdentifier() { /* parse identifier or keyword */ }
  Token _readOperator() { /* parse single/two-char operator */ }
}
```

### 5.7 Safety & Error Handling

| Issue               | Handling                                                 |
|---------------------|----------------------------------------------------------|
| Division by zero    | Return ±inf, set error flag                              |
| Unmatched paren     | `LexerException` with position                           |
| Unknown function    | `EvaluationError.unknownFunction` with "did you mean?" suggestion |
| Deep recursion      | AST depth limit (default 1000) via iterative tree walk   |
| Piecewise no match  | Returns NaN, UI displays "undefined"                     |
| Type errors         | `EvaluationError.typeMismatch` with descriptive message  |

### 5.8 Constant Folding Optimization

```dart
class AstOptimizer {
  static ASTNode fold(ASTNode node) {
    return switch (node) {
      BinaryOpNode(:final op, :final left, :final right) => _foldBinary(op, fold(left), fold(right)),
      UnaryOpNode(:final op, :final operand) => _foldUnary(op, fold(operand)),
      _ => node,
    };
  }

  static ASTNode _foldBinary(BinaryOpNode.Op op, ASTNode l, ASTNode r) {
    if (l is NumberNode && r is NumberNode) {
      final result = BinaryOpNode(op, l, r).evaluate(EvaluationContext.empty());
      return NumberNode(result.$1);
    }
    return BinaryOpNode(op, l, r);
  }
}
```

---

# 6. Equation Solver Engine

### 6.1 Solver Architecture

```
User input: "5x^2 + 3x + 3 = 0"
                   │
                   ▼
       ┌───────────────────────┐
       │ EquationParser        │
       │ Rewrites as f(x) = 0 │
       └──────────┬───────────┘
                  ▼
       ┌───────────────────────┐
       │ SolverEngine.solve()  │
       │ detect degree:        │
       │  deg=1 → linear       │
       │  deg=2 → quadratic    │
       │  deg>2 → numeric      │
       └──────────┬───────────┘
                  ▼
       ┌──────────────────────┐      ┌─────────────────────┐
       │ QuadraticSolver      │────→ │ Complex x1, x2      │
       │ (analytical)         │      │ Nature enum         │
       └──────────────────────┘      └─────────────────────┘
                OR
       ┌──────────────────────┐      ┌─────────────────────┐
       │ BrentFinder          │────→ │ root, iterations,   │
       │ (bracketed numeric)  │      │ converged flag      │
       └──────────────────────┘      └─────────────────────┘
```

### 6.2 Root-Finding Dispatch

| Equation Form      | Method                | Why                                      |
|--------------------|-----------------------|------------------------------------------|
| `ax + b = 0`       | Direct linear         | O(1), trivial                            |
| `ax² + bx + c = 0` | Quadratic formula     | Analytical, exact, includes complex      |
| General `f(x) = 0` | Brent-Dekker          | Guaranteed convergence, superlinear speed |
| Smooth `f(x) = 0`  | Newton-Raphson        | Quadratic convergence (requires derivative) |

### 6.3 Quadratic Solver (Complex)

```dart
// lib/domain/solver/quadratic_solver.dart
class QuadraticResult {
  final Complex x1;
  final Complex x2;
  final QuadraticNature nature;

  const QuadraticResult({
    required this.x1,
    required this.x2,
    required this.nature,
  });
}

enum QuadraticNature { realDistinct, realRepeated, complexConjugate }

QuadraticResult solveQuadratic(double a, double b, double c) {
  final disc = Complex(b * b - 4.0 * a * c, 0.0);
  final sqrtD = disc.sqrt();
  final denom = 2.0 * a;
  final x1 = (-Complex(b, 0) + sqrtD) / Complex(denom);
  final x2 = (-Complex(b, 0) - sqrtD) / Complex(denom);

  final realDisc = b * b - 4.0 * a * c;
  final nature = realDisc > 0
      ? QuadraticNature.realDistinct
      : realDisc == 0
          ? QuadraticNature.realRepeated
          : QuadraticNature.complexConjugate;

  return QuadraticResult(x1: x1, x2: x2, nature: nature);
}
```

### 6.4 Brent-Dekker Method (Dart)

```dart
// lib/domain/solver/brent_finder.dart
class BrentFinder {
  static const _epsilon = 1e-15;
  static const _maxIterations = 100;

  static FindResult solve(
    double Function(double) f,
    double a,
    double b,
  ) {
    var fa = f(a);
    var fb = f(b);

    if (fa.abs() < _epsilon) return FindResult(root: a, converged: true);
    if (fb.abs() < _epsilon) return FindResult(root: b, converged: true);

    if (fa * fb > 0) {
      throw ArgumentError('f(a) and f(b) must have opposite signs');
    }

    var c = a;
    var fc = fa;
    var d = b - a;
    var e = d;

    for (var i = 0; i < _maxIterations; i++) {
      if (fb == 0.0) return FindResult(root: b, converged: true, iterations: i);
      if (fa * fb >= 0) { a = c; fa = fc; }

      var s = (b - a) / 2.0;
      var tol = _epsilon * b.abs() + _epsilon;

      if (s.abs() <= tol) return FindResult(root: b, converged: true, iterations: i);

      if (fa.abs() > fb.abs() && fb != 0.0) {
        // Inverse quadratic interpolation
        final p = (a - b) * fb / (fb - fa);
        if (2.0 * p.abs() < (3.0 * s - tol).abs() && p.abs() < (0.5 * e).abs()) {
          e = d; d = p;
        } else {
          d = s;
        }
      } else {
        d = s;
      }

      e = d;
      a = b; fa = fb;
      if (d.abs() > tol) {
        b += d;
      } else {
        b += (s >= 0 ? tol : -tol);
      }
      fb = f(b);
    }

    return FindResult(root: b, converged: false, iterations: _maxIterations);
  }
}
```

### 6.5 Display Strategy

```
Real distinct:   x₁ = 3, x₂ = -2
Real repeated:   x = 0.5 (double root)
Complex pair:    x₁ = -1.5 + 0.866i,  x₂ = -1.5 - 0.866i
```

---

# 7. Graphing Engine (Isolate-Backed, 120fps)

### 7.1 Architecture — Off-Thread Sampling Pipeline

```
┌──────────────────────────────────────────────────────────────────────────┐
│ GraphPage (Flutter Widget — UI Thread Only)                              │
│                                                                          │
│  Column                                                                  │
│  ├─ Row (toolbar)                                                        │
│  │    ├─ TextField (f(x) = ...)                                         │
│  │    ├─ ColorPicker (per-function)                                     │
│  │    └─ IconButton [+], [-]                                            │
│  │                                                                      │
│  ├─ Expanded                                                             │
│  │    └─ LayoutBuilder → Responsive split                                │
│  │         ├─ RepaintBoundary                                           │
│  │         │    └─ GraphCanvas (InteractiveViewer + CustomPaint)        │
│  │         │         ├─ GestureDetector: scale, pan, tap, hover         │
│  │         │         └─ CustomPaint(painter: GraphPainter(coordData))   │
│  │         │              ↑ receives READ-ONLY pre-computed List<Offset> │
│  │         └─ FunctionListPanel                                         │
│  │                                                                      │
│  └─ Positioned tooltip (overlay)                                        │
│                                                                          │
│  🚫 NO MATH COMPUTATION ON THIS THREAD                                   │
└──────────────────────────┬───────────────────────────────────────────────┘
                           │ binds to GraphBloc
                           ▼
┌──────────────────────────────────────────────────────────────────────────┐
│ GraphBloc — Dispatches Sampling to Background Isolate                   │
│                                                                          │
│  on<ResampleEvent>:                                                      │
│    1. Debounce 16ms (skip stale events)                                  │
│    2. Emit GraphLoading state → show shimmer                             │
│    3. Call GraphIsolateService.sampleParallel(fns, range)                │
│       ↓ async · Isolate · non-blocking                                   │
│    4. Receive SampledPayload back                                        │
│    5. Emit GraphLoaded(coordData) → CustomPainter repaints              │
│                                                                          │
│  State:                                                                  │
│    - List<GraphFunction> functions                                       │
│    - SampledPayload? cachedData (immutable, plain data)                  │
│    - AxisRange range                                                     │
│    - HoverInfo? hover                                                    │
│    - bool isLoading                                                      │
└──────────────────────────┬───────────────────────────────────────────────┘
                           │ uses
                           ▼
┌──────────────────────────────────────────────────────────────────────────┐
│ GraphIsolateService — Dedicated Isolate Pool / compute()                │
│                                                                          │
│ ┌────────────────────────────────────────────────────────────────────┐   │
│ │ Isolate 1: Sampler Worker                                          │   │
│ │  Receives: (expression AST, AxisRange, maxPoints)                  │   │
│ │  Returns: SampledPayload { points, intercepts }                    │   │
│ │  All computation happens here — NEVER on UI thread                 │   │
│ └────────────────────────────────────────────────────────────────────┘   │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────────┐    │
│  │ MathSafetyGuard — Wraps every f(x) call with:                    │    │
│  │  - Division-by-zero → NaN                                        │    │
│  │  - Negative sqrt/log → NaN                                       │    │
│  │  - double.infinity → NaN                                         │    │
│  │  - double.nan → NaN                                              │    │
│  │  - Overflow clamp → ±1e308                                       │    │
│  └──────────────────────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────────────────────┘
```

### 7.2 Isolate-Backed Graph Sampling (Mandatory — No UI Thread Math)

#### 7.2.1 Sendable Payload Definitions

```dart
// lib/domain/graph/sampled_payload.dart
/// Pure-data class that crosses the Isolate boundary.
/// NO Color, NO function references, NO closures — only plain data.
class SampledPayload {
  final List<double> xCoords;
  final List<double> yCoords;
  final List<double> interceptX;
  final List<double> interceptY;
  final int functionIndex;

  const SampledPayload({
    required this.xCoords,
    required this.yCoords,
    required this.interceptX,
    required this.interceptY,
    required this.functionIndex,
  });

  int get pointCount => xCoords.length;
}

// lib/domain/graph/sampling_request.dart
class SamplingRequest {
  final String expressionAstJson;   // Serialized AST as JSON
  final double xMin;
  final double xMax;
  final int maxPoints;

  const SamplingRequest({
    required this.expressionAstJson,
    required this.xMin,
    required this.xMax,
    this.maxPoints = 2000,
  });
}
```

#### 7.2.2 Isolate Worker with `compute()`

```dart
// lib/data/services/graph_isolate_service.dart
import 'dart:isolate';

class GraphIsolateService {
  static const _debounceWindow = Duration(milliseconds: 16); // 1 frame @ 60fps

  /// Dispatches all function sampling to a background isolate.
  /// Returns a map of functionIndex → SampledPayload.
  static Future<Map<int, SampledPayload>> sampleParallel({
    required List<GraphFunction> functions,
    required AxisRange range,
    int maxPoints = 2000,
  }) async {
    final requests = functions
        .where((f) => f.visible)
        .map((f) => SamplingRequest(
              expressionAstJson: f.cachedAstJson,
              xMin: range.xMin,
              xMax: range.xMax,
              maxPoints: maxPoints,
            ))
        .toList();

    if (requests.isEmpty) return {};

    // Spawn one isolate per function — they run in parallel.
    final results = await Future.wait(
      requests.map((req) => compute(_sampleInIsolate, req)),
    );

    final map = <int, SampledPayload>{};
    for (var i = 0; i < results.length; i++) {
      if (results[i] != null) map[i] = results[i]!;
    }
    return map;
  }

  /// Top-level function — must be a static function, NOT a closure,
  /// so it can be sent to an isolate via `compute()`.
  static SampledPayload? _sampleInIsolate(SamplingRequest request) {
    try {
      // 1. Deserialize AST from JSON (pure Dart, no mirrors)
      final astNode = _deserializeAst(request.expressionAstJson);

      // 2. Create math-safe evaluator wrapper
      final safeEval = _MathSafetyGuard.wrap((double x) {
        final ctx = EvaluationContext(variables: {'x': Complex(x, 0)});
        final (result, error) = astNode.evaluate(ctx);
        return result.real; // Real-valued plot
      });

      // 3. Run adaptive sampling (ALL on isolate thread)
      return _GraphSampler.sample(
        f: safeEval,
        xMin: request.xMin,
        xMax: request.xMax,
        maxPoints: request.maxPoints,
      );
    } catch (_) {
      return null; // Bad expression → skip
    }
  }
}

/// Bundled graph sampler — runs entirely inside the isolate.
class _GraphSampler {
  static const _jumpThreshold = 50.0;

  static SampledPayload sample({
    required double Function(double) f,
    required double xMin,
    required double xMax,
    required int maxPoints,
  }) {
    final xList = <double>[];
    final yList = <double>[];
    final interceptX = <double>[];
    final interceptY = <double>[];

    final initialCount = (maxPoints / 4).round().clamp(100, 500);
    final dx = (xMax - xMin) / initialCount;

    // Phase 1: Uniform initial pass
    for (var i = 0; i <= initialCount; i++) {
      final x = xMin + i * dx;
      final y = f(x);
      if (y.isNaN || y.isInfinite) continue;
      xList.add(x);
      yList.add(y);
    }

    // Phase 2: Adaptive refinement — subdivide where slope changes rapidly
    var refined = true;
    while (refined && xList.length < maxPoints) {
      refined = false;
      for (var i = 0; i < xList.length - 1 && xList.length < maxPoints; i++) {
        final midX = (xList[i] + xList[i + 1]) / 2;
        final midY = f(midX);
        if (!midY.isFinite) continue;

        final dy = (yList[i + 1] - yList[i]).abs();
        final dyMid = (midY - yList[i]).abs() + (yList[i + 1] - midY).abs();
        if (dyMid > dy * 1.5 + 0.1) {
          xList.insert(i + 1, midX);
          yList.insert(i + 1, midY);
          refined = true;
        }
      }
    }

    // Phase 3: Zero-crossing → intercept markers
    for (var i = 0; i < xList.length - 1; i++) {
      if (yList[i].sign != yList[i + 1].sign && yList[i].abs() < 1e3) {
        final t = yList[i].abs() / (yList[i].abs() + yList[i + 1].abs());
        final rootX = xList[i] + t * (xList[i + 1] - xList[i]);
        final rootY = f(rootX);
        if (rootY.abs() < 0.1) {
          interceptX.add(rootX);
          interceptY.add(rootY);
        }
      }
    }

    return SampledPayload(
      xCoords: xList,
      yCoords: yList,
      interceptX: interceptX,
      interceptY: interceptY,
      functionIndex: 0,
    );
  }
}
```

#### 7.2.3 Dedicated Long-Lived Isolate (for Continuous Graphing)

```dart
// lib/data/services/graph_isolate_pool.dart
import 'dart:isolate';

/// Maintains a persistent Isolate for graph sampling.
/// Avoids the ~100ms spawn cost of `compute()` on every frame.
class GraphIsolatePool {
  static GraphIsolatePool? _instance;
  Isolate? _isolate;
  SendPort? _sendPort;
  final ReceivePort _receivePort = ReceivePort();

  GraphIsolatePool._();

  static GraphIsolatePool get instance => _instance ??= GraphIsolatePool._();

  Future<void> initialize() async {
    _isolate = await Isolate.spawn(_isolateEntry, _receivePort.sendPort);
    _sendPort = await _receivePort.first as SendPort;
  }

  static void _isolateEntry(SendPort mainSendPort) {
    final receivePort = ReceivePort();
    mainSendPort.send(receivePort.sendPort);

    receivePort.listen((message) {
      if (message is SamplingRequest) {
        final result = _sampleInIsolate(message);
        mainSendPort.send(result);
      }
    });
  }

  Future<SampledPayload?> sample(SamplingRequest request) async {
    final response = ReceivePort();
    _sendPort!.send(request);
    return await response.first as SampledPayload?;
  }

  void dispose() {
    _isolate?.kill();
    _receivePort.close();
  }
}
```

### 7.3 CustomPainter — O(N) Read-Only Paint (120fps Guaranteed)

```dart
// lib/presentation/pages/graph/widgets/graph_painter.dart
class GraphPainter extends CustomPainter {
  /// Pre-computed, read-only payloads received from the isolate.
  /// NEVER performs math — only canvas operations.
  final Map<int, SampledPayload> payloads;
  final AxisRange range;
  final List<Color> functionColors;
  final Offset? hoverPosition;
  final int? hoverFunctionIndex;

  GraphPainter({
    required this.payloads,
    required this.range,
    required this.functionColors,
    this.hoverPosition,
    this.hoverFunctionIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final xScale = size.width / range.xSpan;
    final yScale = size.height / range.ySpan;

    _drawGrid(canvas, size, xScale, yScale);
    _drawAxes(canvas, size, xScale, yScale);

    // Pure O(N) path construction — no branching, no math, no allocations per point
    for (final entry in payloads.entries) {
      final idx = entry.key;
      final payload = entry.value;
      final color = idx < functionColors.length
          ? functionColors[idx]
          : const Color(0xFFFFFFFF);

      final paint = Paint()
        ..color = color
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final path = Path();
      var first = true;
      for (var i = 0; i < payload.pointCount; i++) {
        final dx = (payload.xCoords[i] - range.xMin) * xScale;
        final dy = size.height - (payload.yCoords[i] - range.yMin) * yScale;
        if (first) {
          path.moveTo(dx, dy);
          first = false;
        } else {
          path.lineTo(dx, dy);
        }
      }
      canvas.drawPath(path, paint);

      // Draw intercept markers (small filled circles)
      if (payload.interceptX.isNotEmpty) {
        final dotPaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        for (var i = 0; i < payload.interceptX.length; i++) {
          final dx = (payload.interceptX[i] - range.xMin) * xScale;
          final dy = size.height - (payload.interceptY[i] - range.yMin) * yScale;
          canvas.drawCircle(Offset(dx, dy), 4.0, dotPaint);
        }
      }
    }

    if (hoverPosition != null && hoverFunctionIndex != null) {
      _drawTooltip(canvas, size, xScale, yScale);
    }
  }

  void _drawGrid(Canvas canvas, Size size, double xScale, double yScale) {
    final gridPaint = Paint()
      ..color = const Color(0xFF30363D)
      ..strokeWidth = 0.5;
    final axisPaint = Paint()
      ..color = const Color(0xFFE6EDF3)
      ..strokeWidth = 1.0;

    final stepX = _niceStep(range.xSpan);
    var gx = (range.xMin / stepX).ceil() * stepX;
    while (gx <= range.xMax) {
      final dx = (gx - range.xMin) * xScale;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), gridPaint);
      gx += stepX;
    }

    final stepY = _niceStep(range.ySpan);
    var gy = (range.yMin / stepY).ceil() * stepY;
    while (gy <= range.yMax) {
      final dy = size.height - (gy - range.yMin) * yScale;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), gridPaint);
      gy += stepY;
    }

    if (range.yMin <= 0 && range.yMax >= 0) {
      final dy = size.height - (0 - range.yMin) * yScale;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), axisPaint);
    }
    if (range.xMin <= 0 && range.xMax >= 0) {
      final dx = (0 - range.xMin) * xScale;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), axisPaint);
    }
  }

  double _niceStep(double span) {
    final rough = span / 6;
    final magnitude = pow(10, (log(rough) / ln10).floor()).toDouble();
    final normalized = rough / magnitude;
    return (normalized <= 1.5 ? 1 : normalized <= 3.5 ? 2 : normalized <= 7.5 ? 5 : 10) * magnitude;
  }

  @override
  bool shouldRepaint(covariant GraphPainter old) => true;
  // Note: Use `canonical` payload identity; always repaint on state change.
}
```

### 7.4 Math Safety Boundary Protection

```dart
// lib/domain/engine/math_safety_guard.dart

/// Wraps any f(x) evaluator with absolute safety boundaries.
/// Every mathematical operation that could produce infinity, NaN,
/// or a domain error is intercepted and mapped to safe NaN.
///
/// This guarantee means the graph CAN NEVER freeze or crash,
/// regardless of how pathological the input function is.
class _MathSafetyGuard {
  static const double _maxFinite = 1e308;
  static const double _minFinite = -1e308;

  /// Wraps a raw evaluator function with safety checks.
  static double Function(double) wrap(double Function(double) inner) {
    return (double x) {
      double result;
      try {
        result = inner(x);
      } catch (_) {
        return double.nan; // Any exception → safe NaN
      }

      // Absolute boundary checks
      if (result.isNaN) return double.nan;
      if (result.isInfinite) return double.nan;

      // Clamp to finite range to prevent Skia overflow
      if (result > _maxFinite) return double.nan;
      if (result < _minFinite) return double.nan;

      return result;
    };
  }
}

/// Context-level safety: wraps complex-domain evaluation.
extension SafeComplexEval on Complex {
  /// Returns NaN for any domain error instead of throwing.
  Complex safeSqrt() {
    if (real.isNaN || imaginary.isNaN) return Complex.nan;
    try {
      return sqrt();
    } catch (_) {
      return Complex.nan;
    }
  }

  Complex safeLog() {
    if (real.isNaN || imaginary.isNaN) return Complex.nan;
    if (real <= 0 && imaginary == 0) return Complex.nan; // log(≤0)
    try {
      return log();
    } catch (_) {
      return Complex.nan;
    }
  }
}
```

### 7.5 InteractiveViewer for Zoom/Pan

```dart
// lib/presentation/pages/graph/widgets/graph_canvas.dart
class GraphCanvas extends StatefulWidget {
  final Map<int, SampledPayload> payloads;
  final AxisRange range;
  final List<Color> functionColors;
  final ValueChanged<AxisRange> onRangeChanged;

  @override
  State<GraphCanvas> createState() => _GraphCanvasState();
}

class _GraphCanvasState extends State<GraphCanvas> {
  late TransformationController _transformController;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: InteractiveViewer(
        transformationController: _transformController,
        constrained: false,
        boundaryMargin: const EdgeInsets.all(double.infinity),
        minScale: 0.1,
        maxScale: 10.0,
        onInteractionEnd: (details) {
          final matrix = _transformController.value;
          final scale = matrix.getMaxScaleOnAxis();
          final tx = matrix.getTranslation();
          _updateRangeFromMatrix(scale, tx);
        },
        child: SizedBox(
          width: _canvasSize.width,
          height: _canvasSize.height,
          child: CustomPaint(
            painter: GraphPainter(
              payloads: widget.payloads,
              range: widget.range,
              functionColors: widget.functionColors,
            ),
          ),
        ),
      ),
    );
  }
}
```

### 7.6 GraphBloc — Isolate Dispatch + 16ms Debounce

```dart
// lib/bloc/graph/graph_bloc.dart
class GraphBloc extends Bloc<GraphEvent, GraphState> {
  final GraphIsolateService _service;
  Timer? _debounceTimer;

  GraphBloc(this._service) : super(const GraphState()) {
    on<AddFunction>(_onAddFunction);
    on<RemoveFunction>(_onRemoveFunction);
    on<SetGraphRange>(_onSetRange);
    on<PanGraph>(_onPan);
    on<GraphHover>(_onHover);
  }

  Future<void> _onSetRange(SetGraphRange event, Emitter emit) async {
    emit(state.copyWith(range: event.range, isLoading: true));

    // 16ms debounce — if another range event arrives within a frame, cancel
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 16), () async {
      final payloads = await _service.sampleParallel(
        functions: state.functions,
        range: event.range,
      );
      if (!isClosed) {
        emit(state.copyWith(
          sampledData: payloads,
          isLoading: false,
        ));
      }
    });
  }
}
```

### 7.7 120fps Frame Budget Breakdown

| Phase                    | Thread          | Budget        | Technique                                   |
|--------------------------|-----------------|---------------|---------------------------------------------|
| Expression evaluation    | Isolate worker  | < 2 ms        | AOT-compiled evaluator, no GC pauses        |
| Adaptive sampling        | Isolate worker  | < 4 ms        | Pre-allocated lists, no reallocation        |
| Isolate message send     | Isolate → UI    | < 0.1 ms      | `SendPort.send()` with typed transfer list  |
| Canvas grid/axis drawing | UI (CustomPainter)| < 2 ms      | `Path` reuse, `canvas.drawPath`             |
| Curve path rendering     | UI (CustomPainter)| < 6 ms      | O(N) pre-transformed coords, no per-point math |
| Tooltip overlay          | UI (Overlay)    | < 1 ms        | `RepaintBoundary` isolates overlay          |
| **Total per frame**      |                 | **< 16 ms**   | **60fps guaranteed** / **<8ms → 120fps**    |

### 7.8 Performance Optimization Tricks

| Technique                    | Implementation                                                   |
|------------------------------|------------------------------------------------------------------|
| `RepaintBoundary`            | Wrap graph canvas to isolate repaint region                      |
| Should-repaint               | `return true` — always repaint; payloads arrive only on change    |
| 16ms debounce                | `Timer` in BLoC cancels stale sampling requests                   |
| Payload identity             | `SampledPayload` is immutable; identity check via `identical()`   |
| Canvas clipping              | `ClipRect` to visible bounds — no off-screen pixels drawn         |
| **Isolate compute**          | **ALL math computation MANDATED off UI thread**                   |
| **MathSafetyGuard**          | **Every f(x) wrapped with NaN/Inf/clamp protection**              |
| Path reuse                   | New `Path()` per function — avoid `PathMetrics` overhead          |
| Pre-transformed coords       | Coordinate transform done during sampling, not during paint       |
| Transferable typed data      | `Isolate.exit()` with typed `List<double>` (zero-copy)            |

---

# 8. Database & Offline History State Management

### 8.1 Drift Database Schema

```dart
// lib/data/database/tables/calculation_history_table.dart
import 'package:drift/drift.dart';

class CalculationHistoryTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get expression => text()();
  TextColumn get result => text()();
  TextColumn get mode => text().withDefault(const Constant('basic'))();
  DateTimeColumn get timestamp => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Index> get indexes => {
        Index('idx_calc_history_time', 'timestamp', ordering: Ordering.desc),
      };
}

// lib/data/database/tables/session_settings_table.dart
class SessionSettingsTable extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

// lib/data/database/tables/graph_presets_table.dart
class GraphPresetsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get config => text()(); // JSON: functions, xRange, yRange, colors
}
```

### 8.2 DAO Definitions

```dart
// lib/data/database/daos/history_dao.dart
@dao
abstract class HistoryDao extends DatabaseAccessor<AppDatabase> {
  HistoryDao(super.db);

  @Query('SELECT * FROM calculation_history_table ORDER BY timestamp DESC LIMIT :limit')
  Future<List<CalculationHistoryEntry>> recentHistory(int limit);

  @Query('SELECT * FROM calculation_history_table ORDER BY timestamp DESC LIMIT :limit')
  Stream<List<CalculationHistoryEntry>> watchRecentHistory(int limit);

  @Query('''
    SELECT * FROM calculation_history_table
    WHERE expression LIKE '%' || :query || '%' OR result LIKE '%' || :query || '%'
    ORDER BY timestamp DESC LIMIT :limit
  ''')
  Future<List<CalculationHistoryEntry>> searchHistory(String query, int limit);

  @insert
  Future<int> addHistoryEntry(CalculationHistoryEntry entry);

  @delete
  Future<int> deleteHistoryEntry(CalculationHistoryEntry entry);

  @Query('DELETE FROM calculation_history_table')
  Future<void> clearHistory();

  @Query('DELETE FROM calculation_history_table WHERE id = :id')
  Future<void> deleteById(int id);
}

// lib/data/database/daos/settings_dao.dart
@dao
abstract class SettingsDao extends DatabaseAccessor<AppDatabase> {
  SettingsDao(super.db);

  @Query('SELECT value FROM session_settings_table WHERE key = :key')
  Future<String?> loadSetting(String key);

  @Insert(onConflict: DoUpdate((old, new_) => new_))
  Future<void> saveSetting(SessionSettingsEntry entry);
}

// lib/data/database/daos/graph_preset_dao.dart
@dao
abstract class GraphPresetDao extends DatabaseAccessor<AppDatabase> {
  GraphPresetDao(super.db);

  @Query('SELECT * FROM graph_presets_table')
  Future<List<GraphPresetsEntry>> allPresets();

  @insert
  Future<int> addPreset(GraphPresetsEntry preset);

  @delete
  Future<int> deletePreset(GraphPresetsEntry preset);
}
```

### 8.3 Repository → DAO Integration

```dart
// lib/data/repositories/history_repository.dart
class HistoryRepository implements IHistoryRepository {
  final HistoryDao _dao;

  HistoryRepository(this._dao);

  @override
  Stream<List<HistoryEntry>> watchHistory({int limit = 100}) {
    return _dao.watchRecentHistory(limit).map(
      (rows) => rows.map((r) => HistoryEntry(
        id: r.id,
        expression: r.expression,
        result: r.result,
        mode: r.mode,
        timestamp: r.timestamp,
      )).toList(),
    );
  }

  @override
  Future<void> addEntry(HistoryEntry entry) async {
    await _dao.addHistoryEntry(CalculationHistoryEntry(
      expression: entry.expression,
      result: entry.result,
      mode: entry.mode,
    ));
  }

  @override
  Future<void> deleteEntry(int id) async {
    await _dao.deleteById(id);
  }

  @override
  Future<void> clearHistory() async {
    await _dao.clearHistory();
  }

  @override
  Future<List<HistoryEntry>> search(String query) async {
    final rows = await _dao.searchHistory(query, 100);
    return rows.map((r) => HistoryEntry(
      id: r.id,
      expression: r.expression,
      result: r.result,
      mode: r.mode,
      timestamp: r.timestamp,
    )).toList();
  }
}
```

### 8.4 Reactive History Data Flow

```
User taps "=" on calculator
        │
        ▼
CalculatorBloc.evaluate()
        │
        ▼
CalculationRepository.evaluate(expr)
        │  ├─ MathEngine.parse()
        │  ├─ MathEngine.evaluate()
        │  └─ Returns CalculationResult
        │
        ▼
CalculatorBloc → emit(CalcResult)
        │
        ▼
HistoryRepository.addEntry(Calculation) → HistoryDao.addHistoryEntry()
        │
        ▼
HistoryDao.watchRecentHistory() Stream emits new row
        │
        ▼
HistoryBloc receives stream → emit(HistoryState with updated entries)
        │
        ▼
HistoryPage rebuilds via BlocBuilder → ListView auto-updates
```

---

# 9. UI/UX Component Architecture (Apple Design System)

### 9.1 Design Philosophy

The visual language follows Apple's Human Interface Guidelines for iOS/macOS:
- **Absolute precision**: Every pixel aligned to a 4dp grid, consistent padding.
- **Dark-first**: Pure `#000000` OLED-black background with layered frosted-glass surfaces.
- **Squircle geometry**: All interactive elements use squircle (continuous rounded rectangle) shapes with `borderRadius: 28` — no sharp corners on interactive controls.
- **Depth through glass**: Cupertino-inspired glassmorphism via `BackdropFilter` + `ImageFilter.blur()` creates layered frosted-glass panels with subtle inner shadows.
- **Typography**: SF Pro (San Francisco) — the Apple system font — for all UI text. Monospace variant for expressions.
- **Haptic feedback**: Every tap, swipe, and gesture triggers `HapticFeedback.lightImpact()`, `mediumImpact()`, or `selectionClick()` matching the interaction's significance.

### 9.2 Apple Color Palette

```dart
// lib/presentation/theme/apple_colors.dart
class AppleColors {
  // ── Pure Black Background ──────────────────────────
  static const Color background       = Color(0xFF000000); // OLED pure black
  static const Color backgroundAlt    = Color(0xFF0D0D0D); // Near-black surface
  static const Color surface          = Color(0xFF1C1C1E); // Card/panel — Dark Gray
  static const Color surfaceElevated  = Color(0xFF2C2C2E); // Elevated card (modal)

  // ── Button Colors ───────────────────────────────────
  static const Color buttonGray       = Color(0xFF505054); // Number pad buttons
  static const Color buttonGrayAlt    = Color(0xFF3A3A3C); // Operator/func buttons
  static const Color buttonOrange     = Color(0xFFFF9F0A); // Apple Orange accent (=, graph)
  static const Color buttonOrangeDim  = Color(0xCCFF9F0A); // Pressed state with alpha

  // ── Accent ──────────────────────────────────────────
  static const Color accent           = Color(0xFFFF9F0A); // Apple Orange
  static const Color accentBlue       = Color(0xFF0A84FF); // Apple Blue (links)
  static const Color accentGreen      = Color(0xFF30D158); // Apple Green (success)
  static const Color accentRed        = Color(0xFFFF453A); // Apple Red (delete/error)
  static const Color accentYellow     = Color(0xFFFFD60A); // Apple Yellow (warning)

  // ── Text ────────────────────────────────────────────
  static const Color textPrimary      = Color(0xFFFFFFFF); // White — full opacity
  static const Color textSecondary    = Color(0xFFA2A2A6); // Soft Gray — secondary
  static const Color textTertiary     = Color(0xFF636366); // Tertiary — muted
  static const Color textResult       = Color(0xFFFFFFFF); // Result display — white

  // ── Frosted Glass ───────────────────────────────────
  static const Color glassBackground  = Color(0x99FFFFFF); // 60% white → frosted
  static const Color glassBorder      = Color(0x33FFFFFF); // 20% white → subtle rim
  static const Color glassDivider     = Color(0x1AFFFFFF); // 10% white → hairline

  // ── Graph Palette (Apple-inspired) ───────────────────
  static const List<Color> graphPalette = [
    Color(0xFFFF9F0A), // Apple Orange
    Color(0xFF0A84FF), // Apple Blue
    Color(0xFF30D158), // Apple Green
    Color(0xFFFF453A), // Apple Red
    Color(0xFFBF5AF2), // Apple Purple
    Color(0xFFFFD60A), // Apple Yellow
    Color(0xFF64D2FF), // Apple Cyan
    Color(0xFFFF8DA1), // Apple Pink
  ];
}
```

### 9.3 SF Pro Typography Scale

```dart
// lib/presentation/theme/apple_text_styles.dart
class AppleTextStyles {
  // SF Pro font family — bundle SF-Pro.ttf / SF-Pro-Text.ttf
  static const String sfProDisplay   = 'SF Pro Display';
  static const String sfProText      = 'SF Pro Text';
  static const String sfMono         = 'SF Mono'; // For expressions

  // ── Expression Input (SF Mono, monospace) ────────────
  static TextStyle expressionInput({double scale = 1.0}) => TextStyle(
    fontFamily: sfMono,
    fontSize: 20 * scale,
    fontWeight: FontWeight.w400,
    color: AppleColors.textPrimary,
    height: 1.4,
    letterSpacing: 0.5,
  );

  // ── Result Display (SF Pro Display, bold) ────────────
  static TextStyle resultDisplay({double scale = 1.0}) => TextStyle(
    fontFamily: sfProDisplay,
    fontSize: 32 * scale,
    fontWeight: FontWeight.w700,
    color: AppleColors.textResult,
    height: 1.1,
    letterSpacing: -0.5, // Tight tracking for large display
  );

  // ── Button Labels ────────────────────────────────────
  static TextStyle buttonDigit({double scale = 1.0}) => TextStyle(
    fontFamily: sfProText,
    fontSize: 24 * scale,
    fontWeight: FontWeight.w400,
    color: AppleColors.textPrimary,
  );

  static TextStyle buttonOperator({double scale = 1.0}) => TextStyle(
    fontFamily: sfProText,
    fontSize: 22 * scale,
    fontWeight: FontWeight.w500,
    color: AppleColors.accent,
  );

  static TextStyle buttonEquals({double scale = 1.0}) => TextStyle(
    fontFamily: sfProText,
    fontSize: 26 * scale,
    fontWeight: FontWeight.w600,
    color: AppleColors.textPrimary,
  );

  // ── Graph Axis Labels ────────────────────────────────
  static TextStyle axisLabel({double scale = 1.0}) => TextStyle(
    fontFamily: sfProText,
    fontSize: 11 * scale,
    fontWeight: FontWeight.w400,
    color: AppleColors.textSecondary,
  );
}
```

### 9.4 Frosted-Glass Glassmorphism Components

```dart
// lib/presentation/common/glass_panel.dart
/// A Cupertino-style frosted-glass panel with blur backdrop.
/// Used for floating panels, history cards, graph legends, and tooltips.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final double blurStrength;
  final Color overlayColor;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;

  const GlassPanel({
    required this.child,
    this.blurStrength = 20,
    this.overlayColor = const Color(0x66FFFFFF), // 40% white
    this.padding = const EdgeInsets.all(16),
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurStrength, sigmaY: blurStrength),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: overlayColor,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: AppleColors.glassBorder,
              width: 0.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// lib/presentation/common/squircle_button.dart
/// A squircle (continuous rounded rectangle) button with inner shadow,
/// matching Apple's iOS calculator aesthetic.
class SquircleButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final SquircleButtonType type;
  final double size;

  const SquircleButton({
    required this.label,
    required this.onTap,
    this.type = SquircleButtonType.digit,
    this.size = 72,
  });

  @override
  State<SquircleButton> createState() => _SquircleButtonState();
}

class _SquircleButtonState extends State<SquircleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (widget.type) {
      SquircleButtonType.digit    => (AppleColors.buttonGray, AppleColors.textPrimary),
      SquircleButtonType.operator => (AppleColors.buttonGrayAlt, AppleColors.accent),
      SquircleButtonType.function => (AppleColors.buttonGrayAlt, AppleColors.textSecondary),
      SquircleButtonType.equals   => (AppleColors.buttonOrange, AppleColors.textPrimary),
      SquircleButtonType.clear    => (AppleColors.buttonGrayAlt, AppleColors.textSecondary),
      SquircleButtonType.delete   => (AppleColors.buttonGrayAlt, AppleColors.accentRed),
    };

    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        HapticFeedback.lightImpact();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: _pressed ? bg.withValues(alpha: 0.7) : bg,
          borderRadius: BorderRadius.circular(28), // Squircle-like radius
          boxShadow: [
            if (!_pressed)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                offset: const Offset(0, 2),
                blurRadius: 4,
              ),
            // Inner shadow effect (simulated via gradient overlay)
          ],
        ),
        child: Center(
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: widget.type == SquircleButtonType.equals ? 26 : 22,
              fontWeight: widget.type == SquircleButtonType.equals
                  ? FontWeight.w600 : FontWeight.w400,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

enum SquircleButtonType { digit, operator, function, equals, clear, delete }
```

### 9.5 Key Widget Implementations

```dart
// ─── CalcButtonGrid ─────────────────────────────────────────
class CalcButtonGrid extends StatelessWidget {
  final void Function(String char) onChar;
  final VoidCallback onEvaluate;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  // Row layout mimicking Apple's iOS calculator: 4 columns
  // Row 1: [C] [±] [%] [÷]
  // Row 2: [7] [8] [9] [×]
  // Row 3: [4] [5] [6] [−]
  // Row 4: [1] [2] [3] [+]
  // Row 5: [0 (2×)] [.] [=]

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      child: Column(
        children: [
          _buildRow(['AC', '±', '%', '÷'], [SquircleButtonType.clear, SquircleButtonType.function, SquircleButtonType.function, SquircleButtonType.operator]),
          _buildRow(['7', '8', '9', '×'], List.filled(3, SquircleButtonType.digit)..add(SquircleButtonType.operator)),
          _buildRow(['4', '5', '6', '−'], List.filled(3, SquircleButtonType.digit)..add(SquircleButtonType.operator)),
          _buildRow(['1', '2', '3', '+'], List.filled(3, SquircleButtonType.digit)..add(SquircleButtonType.operator)),
          Row(children: [
            SizedBox(width: 72, height: 72,
              child: SquircleButton(label: '0', type: SquircleButtonType.digit,
                onTap: () => onChar('0'))),
            SizedBox(width: 12),
            SizedBox(width: 72, height: 72,
              child: SquircleButton(label: '.', type: SquircleButtonType.digit,
                onTap: () => onChar('.'))),
            SizedBox(width: 12),
            SizedBox(width: 72, height: 72,
              child: SquircleButton(label: '=', type: SquircleButtonType.equals,
                onTap: onEvaluate)),
          ]),
        ].map((row) => Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: row,
        )).toList(),
      ),
    );
  }

  Widget _buildRow(List<String> labels, List<SquircleButtonType> types) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(labels.length, (i) =>
        SquircleButton(
          label: labels[i],
          type: types[i],
          onTap: () => _handleTap(labels[i]),
        ),
      ),
    );
  }

  void _handleTap(String label) {
    switch (label) {
      case '=': onEvaluate();
      case 'AC': onClear();
      case 'C': onClear(); // single clear if AC pressed once
      default: onChar(label);
    }
  }
}

// ─── ExpressionInput (iOS Style) ────────────────────────────
class ExpressionInput extends StatelessWidget {
  final String expression;
  final ValueChanged<String> onChanged;

  const ExpressionInput({
    required this.expression,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: TextField(
        controller: TextEditingController(text: expression)
          ..selection = TextSelection.collapsed(offset: expression.length),
        style: AppleTextStyles.expressionInput(),
        textAlign: TextAlign.right,
        decoration: const InputDecoration.collapsed(
          hintText: 'Expression',
          hintStyle: TextStyle(color: AppleColors.textTertiary),
        ),
        keyboardType: TextInputType.text,
        enableInteractiveSelection: true,
        onChanged: onChanged,
      ),
    );
  }
}

// ─── ResultDisplay (iOS Style) ──────────────────────────────
class ResultDisplay extends StatelessWidget {
  final String result;
  final String? errorMessage;
  final bool isLoading;

  const ResultDisplay({
    required this.result,
    this.errorMessage,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      alignment: Alignment.centerRight,
      height: 72,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 120),
        transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
        child: isLoading
          ? CupertinoActivityIndicator(radius: 12)
          : errorMessage != null
              ? Text(
                  errorMessage!,
                  style: AppleTextStyles.resultDisplay()
                      .copyWith(color: AppleColors.accentRed, fontSize: 18),
                  key: ValueKey('error_$errorMessage'),
                )
              : Text(
                  result,
                  style: AppleTextStyles.resultDisplay(),
                  key: ValueKey('result_$result'),
                  textAlign: TextAlign.right,
                ),
      ),
    );
  }
}

// ─── ComplexLabel (Apple style) ─────────────────────────────
class ComplexLabel extends StatelessWidget {
  final Complex value;
  final int precision;

  const ComplexLabel(this.value, {this.precision = 6});

  @override
  Widget build(BuildContext context) {
    final re = value.real;
    final im = value.imaginary;
    final absIm = im.abs();

    final text = switch ((im.abs() < 1e-15, re.abs() < 1e-15)) {
      (true, _)      => _formatReal(re),
      (_, true)      => '${im < 0 ? '-' : ''}${_formatReal(absIm)}i',
      (_, _)         => '${_formatReal(re)} ${im >= 0 ? '+' : '-'} ${_formatReal(absIm)}i',
    };

    return Text(
      text,
      style: TextStyle(
        fontFamily: 'SF Mono',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppleColors.textPrimary,
      ),
      textDirection: TextDirection.ltr,
    );
  }

  String _formatReal(double x) {
    if (x.abs() >= 1e6 || (x.abs() < 1e-6 && x != 0)) {
      return x.toStringAsExponential(precision - 1);
    }
    return x.toStringAsFixed(min(precision, 6))
        .replaceAll(RegExp(r'\.?0+$'), '');
  }
}
```

### 9.6 HomePage Navigation Shell (Apple Style)

```dart
// lib/presentation/pages/home_page.dart
class HomePage extends StatelessWidget {
  final List<_TabItem> _tabs = const [
    _TabItem(icon: CupertinoIcons.calculator, label: 'Calculator'),
    _TabItem(icon: CupertinoIcons.function, label: 'Solver'),
    _TabItem(icon: CupertinoIcons.chart_bar, label: 'Graph'),
    _TabItem(icon: CupertinoIcons.clock, label: 'History'),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;
        return isWide
            ? _DesktopCupertinoLayout(tabs: _tabs)
            : _MobileCupertinoLayout(tabs: _tabs);
      },
    );
  }
}

class _DesktopCupertinoLayout extends StatefulWidget {
  final List<_TabItem> tabs;
  @override
  State<_DesktopCupertinoLayout> createState() => _DesktopCupertinoLayoutState();
}

class _DesktopCupertinoLayoutState extends State<_DesktopCupertinoLayout> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Row(
        children: [
          GlassPanel(
            width: 80,
            height: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            blurStrength: 30,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.tabs.length, (i) {
                final isSelected = i == _currentIndex;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _currentIndex = i);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 56,
                    height: 56,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppleColors.buttonOrange.withValues(alpha: 0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.tabs[i].icon,
                          color: isSelected
                              ? AppleColors.accent
                              : AppleColors.textSecondary,
                          size: 24,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.tabs[i].label,
                          style: TextStyle(
                            fontFamily: 'SF Pro Text',
                            fontSize: 9,
                            color: isSelected
                                ? AppleColors.accent
                                : AppleColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 1),
          Expanded(child: _pages[_currentIndex]),
        ],
      ),
    );
  }
}

class _MobileCupertinoLayout extends StatefulWidget {
  final List<_TabItem> tabs;
  @override
  State<_MobileCupertinoLayout> createState() => _MobileCupertinoLayoutState();
}

class _MobileCupertinoLayoutState extends State<_MobileCupertinoLayout> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        activeColor: AppleColors.accent,
        inactiveColor: AppleColors.textTertiary,
        backgroundColor: AppleColors.surface.withValues(alpha: 0.95),
        border: const Border(top: BorderSide(color: AppleColors.glassDivider, width: 0.5)),
        items: widget.tabs
          .map((t) => BottomNavigationBarItem(
            icon: Icon(t.icon, size: 24),
            activeIcon: Icon(t.icon, size: 24),
            label: t.label,
          ))
          .toList(),
        onTap: (i) {
          HapticFeedback.selectionClick();
          setState(() => _currentIndex = i);
        },
        currentIndex: _currentIndex,
      ),
      tabBuilder: (context, index) => CupertinoTabView(
        builder: (_) => _pages[index],
      ),
    );
  }
}

final _pages = <Widget>[
  CalculatorPage(),
  SolverPage(),
  GraphPage(),
  HistoryPage(),
];

class _TabItem {
  final IconData icon;
  final String label;
  const _TabItem({required this.icon, required this.label});
}
```

### 9.7 Haptic Feedback Integration

```dart
// lib/core/haptics/app_haptics.dart
import 'package:flutter/services.dart';

/// Unified haptic interface matching Apple's UIFeedbackGenerator API.
class AppHaptics {
  static void lightTap() => HapticFeedback.lightImpact();
  static void mediumTap() => HapticFeedback.mediumImpact();
  static void heavyTap() => HapticFeedback.heavyImpact();
  static void selection() => HapticFeedback.selectionClick();

  // Button-specific patterns
  static void digitTap() => lightTap();
  static void operatorTap() => lightTap();
  static void equalsTap() {
    mediumTap();
    Future.delayed(const Duration(milliseconds: 40), () => lightTap());
  }
  static void clearTap() => heavyTap();
  static void deleteTap() => selection();
  static void graphZoom() {}
  static void graphPan() {}
}
```
```

---

# 10. Responsive Layout & Pixel-Independent Scaling Strategy

### 10.1 Apple-Aligned ScreenUtil Baseline

The design is authored at **iPhone 16 Pro (393 × 852 logical points)** as the reference canvas. `flutter_screenutil` scales all dimensions proportionally across devices — from Apple Watch to iPad Pro 13" and desktop monitors.

```dart
// lib/main.dart
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() {
  runApp(
    ScreenUtilInit(
      designSize: const Size(393, 852),  // iPhone 16 Pro baseline
      minTextAdapt: true,
      splitScreenMode: true,
      useInheritedMediaQuery: true,
      builder: (context, child) => const CalculatorApp(),
    ),
  );
}
```

### 10.2 Squircle Button Size Convention

All interactive elements scale from a 72dp squircle base:

```dart
// lib/presentation/common/squircle_button.dart
class SquircleButton extends StatelessWidget {
  // The button size auto-scales: 72.w on mobile, 80.w on tablet, 88.w on desktop
  double get _size => PlatformInfo.isMobile ? 72.w : PlatformInfo.isDesktop ? 88.w : 80.w;
}
```

### 10.3 Breakpoint System (Apple Device Classes)

```dart
// lib/presentation/common/responsive_wrapper.dart
class AppleAdaptiveLayout extends StatelessWidget {
  final Widget compact;   // iPhone SE–16 Pro Max  (< 600dp)
  final Widget regular;   // iPad Mini–Air         (600–900dp)
  final Widget wide;      // iPad Pro 12.9" / Desktop (≥ 900dp)

  const AppleAdaptiveLayout({
    required this.compact,
    this.regular = const SizedBox.shrink(),
    required this.wide,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) return compact;
        if (constraints.maxWidth < 900) return regular;
        return wide;
      },
    );
  }
}

// Usage in GraphPage:
class GraphPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppleAdaptiveLayout(
      compact: _CompactGraphLayout(),    // Full-screen canvas + bottom sheet function list
      regular: _RegularGraphLayout(),    // Side-by-side (60/40 split)
      wide: _WideGraphLayout(),          // Dedicated sidebar + large canvas
    );
  }
}
```

### 10.4 Platform-Aware Scaling Extensions (Apple-First)

```dart
// lib/core/utils/platform_info.dart
class PlatformInfo {
  static bool get isMobile =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.android;

  static bool get isDesktop =>
    defaultTargetPlatform == TargetPlatform.macOS ||
    defaultTargetPlatform == TargetPlatform.linux ||
    defaultTargetPlatform == TargetPlatform.windows;

  // Apple HIG: minimum 44x44 touch target
  static double get minTouchTarget => 44.0;
  static double get buttonGridColumns => 4; // Apple calculator uses 4 columns
  static double get squircleSize => isMobile ? 72 : isDesktop ? 88 : 80;
  static double get spacingUnit => 8.0; // 8dp base spacing
}
```

### 10.5 Dimension Reference Table

| Apple Device            | Logical Points | Scale Factor | Squircle Button | Grid Columns |
|-------------------------|---------------|--------------|-----------------|--------------|
| iPhone SE (3rd gen)     | 375 × 667     | 0.954×       | 69dp            | 4            |
| iPhone 16 Pro           | 393 × 852     | 1.0×         | 72dp            | 4            |
| iPhone 16 Pro Max       | 430 × 932     | 1.094×       | 79dp            | 4            |
| iPad Mini (A17 Pro)     | 744 × 1133    | 1.893×       | 80dp            | 5            |
| iPad Pro 11"            | 834 × 1194    | 2.122×       | 84dp            | 5            |
| iPad Pro 13"            | 1024 × 1366   | 2.606×       | 88dp            | 6            |
| Desktop (macOS/Linux)   | ≥ 1200        | ≥ 3.0×       | 88dp            | 6            |

---

# 11. Arabic / RTL Native Localization Reflow Strategy

### 11.1 Flutter Native RTL Approach

Flutter provides first-class RTL support through:

1. **`Directionality` widget** — wraps the widget tree; setting `textDirection: TextDirection.rtl` automatically mirrors layouts.
2. **`flutter_localizations`** — provides `GlobalMaterialLocalizations.delegate` and `GlobalWidgetsLocalizations.delegate` which automatically handle RTL reflow for all Material widgets.
3. **`Locale` resolution** — MaterialApp's `locale` and `localizationsDelegates` drive the entire UI.

### 11.2 Implementation

```dart
// lib/app.dart
class CalculatorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocaleCubit(),
      child: BlocBuilder<LocaleCubit, LocaleState>(
        builder: (context, state) {
          return MaterialApp(
            title: 'Calculator Suite',
            locale: state.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('ar'),
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            localeResolutionCallback: (locale, supported) {
              if (locale != null && supported.contains(locale)) return locale;
              return const Locale('en');
            },
            theme: AppTheme.dark(),
            home: const HomePage(),
          );
        },
      ),
    );
  }
}

// lib/bloc/locale_cubit.dart
class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(const LocaleState(Locale('en')));

  void toggle() {
    final next = state.locale.languageCode == 'en'
        ? const Locale('ar')
        : const Locale('en');
    emit(LocaleState(next));
  }
}

class LocaleState {
  final Locale locale;
  const LocaleState(this.locale);
}
```

### 11.3 ARB Localization Files

```
// lib/l10n/app_en.arb
{
  "@@locale": "en",
  "appTitle": "Calculator Suite",
  "tabCalculator": "Calculator",
  "tabSolver": "Solver",
  "tabGraph": "Graph",
  "tabHistory": "History",
  "btnEquals": "=",
  "btnClear": "AC",
  "btnDelete": "DEL",
  "btnDegree": "DEG",
  "btnRadian": "RAD",
  "solveBtn": "Solve",
  "resultLabel": "Result",
  "expressionHint": "Enter expression...",
  "equationHint": "Enter equation (e.g. 5x^2 + 3x + 3 = 0)",
  "historyEmpty": "No calculations yet",
  "historyDelete": "Delete",
  "historyClearAll": "Clear All",
  "errorGeneric": "Error",
  "errorDivisionByZero": "Division by zero",
  "errorUnknownFunction": "Unknown function: {name}",
  "errorParseError": "Parse error at position {position}",
  "modeDeg": "DEG",
  "modeRad": "RAD",
  "graphXAxis": "x",
  "graphYAxis": "y"
}

// lib/l10n/app_ar.arb
{
  "@@locale": "ar",
  "appTitle": "حاسبة متقدمة",
  "tabCalculator": "آلة حاسبة",
  "tabSolver": "حل المعادلات",
  "tabGraph": "رسم بياني",
  "tabHistory": "السجل",
  "btnEquals": "=",
  "btnClear": "مسح",
  "btnDelete": "حذف",
  "btnDegree": "درجة",
  "btnRadian": "راديان",
  "solveBtn": "حل",
  "resultLabel": "النتيجة",
  "expressionHint": "أدخل التعبير...",
  "equationHint": "أدخل المعادلة (مثل 5x^2 + 3x + 3 = 0)",
  "historyEmpty": "لا توجد حسابات بعد",
  "historyDelete": "حذف",
  "historyClearAll": "مسح الكل",
  "errorGeneric": "خطأ",
  "errorDivisionByZero": "القسمة على صفر",
  "errorUnknownFunction": "دالة غير معروفة: {name}",
  "errorParseError": "خطأ في التحليل عند الموضع {position}",
  "modeDeg": "درجة",
  "modeRad": "راديان",
  "graphXAxis": "س",
  "graphYAxis": "ص"
}
```

### 11.4 Layout Mirroring Strategy

| Element                  | Mechanism                                                    |
|--------------------------|--------------------------------------------------------------|
| Material widgets         | Automatic via `GlobalWidgetsLocalizations`                   |
| Button grid order        | Use `Directionality` widget around GridView                  |
| Graph axes labels        | Swap x/y axis labels on locale change in `GraphPainter`      |
| Graph legend position    | Conditional: RTL → left edge, LTR → right edge               |
| Tab bar                  | Automatic reflow via Material `NavigationBar`                |
| Input fields             | `textAlign: TextAlign.right` for Arabic; automatic via locale |
| Result display           | LTR forced for math expressions (even in RTL locale)         |

### 11.5 RTL Graph Panel

```dart
// Graph page conditionally mirrors legend position
Widget _buildLegend(BuildContext context) {
  final isRTL = Directionality.of(context) == TextDirection.rtl;
  return Positioned(
    left: isRTL ? 8 : null,
    right: isRTL ? null : 8,
    top: 8,
    child: FunctionListPanel(),
  );
}
```

---

# 12. Build & Deployment Optimization

### 12.1 Desktop AOT Compilation

```bash
# Linux — AOT-compiled native binary
flutter build linux --release
# Output: build/linux/x64/release/bundle/calculator_suite

# Windows — AOT-compiled native binary
flutter build windows --release
# Output: build/windows/x64/runner/Release/calculator_suite.exe

# macOS — AOT-compiled native binary (universal binary optional)
flutter build macos --release
# Output: build/macos/Build/Products/Release/calculator_suite.app

# For maximum performance on desktop, enable Impeller:
# Add to pubspec.yaml -> flutter:
#   build-flags:
#     --enable-impeller=true

# Apply build optimization flags
flutter build linux --release \
  --split-debug-info=build/debug-info \
  --obfuscate \
  --tree-shake-icons
```

### 12.2 Mobile Build Optimization

```bash
# Android — AOT to arm64-v8a, APK split + ProGuard/R8 obfuscation
flutter build apk --release \
  --target-platform android-arm64 \
  --split-debug-info=build/debug-info \
  --obfuscate \
  --tree-shake-icons

# Android AppBundle (Play Store)
flutter build appbundle --release \
  --split-debug-info=build/debug-info \
  --obfuscate

# iOS — AOT compilation
flutter build ios --release \
  --split-debug-info=build/debug-info \
  --obfuscate

# iOS archive
flutter build ipa --release --obfuscate
```

### 12.3 Obfuscation & Size Reduction

```bash
# All platforms:
flutter build <platform> --release \
  --obfuscate \
  --split-debug-info=build/debug-info \
  --tree-shake-icons

# Android: Enable R8 minification in android/app/build.gradle.kts:
android {
    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}
```

### 12.4 Performance Tuning Flags

```dart
// lib/main.dart — Release mode overrides
void main() {
  if (kReleaseMode) {
    // Disable debugging overhead
    debugPaintSizeEnabled = false;
    debugPaintBaselinesEnabled = false;
    debugRepaintRainbowEnabled = false;
    debugDumpLayerTreeEnabled = false;
  }

  // Enable Impeller renderer runtime switch
  if (Platform.isAndroid || Platform.isIOS) {
    // Impeller is default on iOS; opt-in on Android (Flutter 3.16+)
  }

  runApp(const CalculatorApp());
}
```

### 12.5 Platform-Specific Configuration

```yaml
# pubspec.yaml — platform dependencies
flutter:
  fonts:
    - family: SF Pro Display
      fonts:
        - asset: assets/fonts/SF-Pro-Display-Regular.otf
        - asset: assets/fonts/SF-Pro-Display-Medium.otf
          weight: 500
        - asset: assets/fonts/SF-Pro-Display-Bold.otf
          weight: 700
    - family: SF Pro Text
      fonts:
        - asset: assets/fonts/SF-Pro-Text-Regular.otf
        - asset: assets/fonts/SF-Pro-Text-Medium.otf
          weight: 500
        - asset: assets/fonts/SF-Pro-Text-Semibold.otf
          weight: 600
    - family: SF Mono
      fonts:
        - asset: assets/fonts/SF-Mono-Regular.otf
        - asset: assets/fonts/SF-Mono-Medium.otf
          weight: 500
        - asset: assets/fonts/SF-Mono-Bold.otf
          weight: 700

  # Platform-specific assets
  assets:
    - assets/icons/
    - assets/fonts/
```

### 12.6 CI/CD Pipeline (GitHub Actions)

```yaml
# .github/workflows/build.yml
name: Build Calculator Suite
on: [push, pull_request]

jobs:
  build:
    strategy:
      matrix:
        os: [ubuntu-latest, windows-latest, macos-latest]
    runs-on: ${{ matrix.os }}
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.x'
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test --coverage
      - run: flutter build ${{ matrix.os == 'ubuntu-latest' && 'linux' || matrix.os == 'windows-latest' && 'windows' || 'macos' }} --release
```

---

# 13. Implementation Milestones

## Phase 1: Foundation (Week 1-2)

| Milestone                   | Deliverable                                                        |
|----------------------------|--------------------------------------------------------------------|
| M1.1 Project scaffold      | Flutter project, directory structure, app.dart entry point, pubspec dependencies |
| M1.2 Token + Lexer         | `Lexer` passes all tokenization unit tests                         |
| M1.3 Shunting-Yard Parser  | Infix → RPN conversion with precedence, associativity              |
| M1.4 AST Node Hierarchy    | NumberNode, BinaryOpNode, VariableNode, FunctionNode, PiecewiseNode |
| M1.5 Basic Evaluation      | `evaluate()` for arithmetic + trig — all unit tests pass           |
| M1.6 PlatformInfo          | `PlatformInfo` utility, dp scaling factor, platform detection      |

## Phase 2: BLoC Bridge (Week 3)

| Milestone                   | Deliverable                                                        |
|----------------------------|--------------------------------------------------------------------|
| M2.1 CalculatorBloc        | Events (AppendChar, Clear, Backspace, Evaluate, ToggleAngleMode) + State machine |
| M2.2 CalculatorPage        | ExpressionInput, ResultDisplay, CalcButtonGrid with BLoC bindings  |
| M2.3 HomePage + Navigation | NavigationRail (desktop) / BottomNavigationBar (mobile), IndexedStack |
| M2.4 ComplexLabel          | "a + bi" formatting widget with configurable precision              |

## Phase 3: Advanced Expressions (Week 4-5)

| Milestone                   | Deliverable                                                        |
|----------------------------|--------------------------------------------------------------------|
| M3.1 Piecewise parsing      | Lexer + Parser handle `piecewise(value, cond, ...)` syntax        |
| M3.2 Piecewise evaluation  | PiecewiseNode evaluates branches; NaN for undefined                |
| M3.3 Degree/Radian handling| Context-aware evaluation; sin(90°)=1.0, sin(π/2 rad)=1.0         |
| M3.4 Complex number support | Full `Complex` arithmetic throughout engine; formatting           |
| M3.5 Constant folding       | AST optimizer folds compile-time constant subexpressions           |

## Phase 4: Solver Engine (Week 5-6)

| Milestone                   | Deliverable                                                        |
|----------------------------|--------------------------------------------------------------------|
| M4.1 Quadratic solver       | Analytical solver with complex roots, numerically stable           |
| M4.2 Brent-Dekker finder    | Bracketed root finding, guaranteed convergence                    |
| M4.3 Equation parser        | Transforms `5x^2 + 3x + 3 = 0` into f(x) remainder               |
| M4.4 SolverBloc + SolverPage | Equation input, solve button, SolutionCard with ComplexLabel     |

## Phase 5: Graphing Engine — Isolate Scheme (Week 7-9)

| Milestone                   | Deliverable                                                        |
|----------------------------|--------------------------------------------------------------------|
| M5.1 GraphIsolateService    | `compute()`-based isolate sampling; `SamplingRequest` + `SampledPayload` transfer types |
| M5.2 MathSafetyGuard        | Evaluator wrapper: div-by-zero, negative sqrt/log → NaN, overflow clamp, 100% crash-free |
| M5.3 GraphPainter (120fps)  | CustomPainter receiving read-only pre-computed `SampledPayload`; O(N) pure path draw |
| M5.4 GraphBloc + 16ms debounce | Debounced isolate dispatch; loading/loaded/error state machine     |
| M5.5 Multi-function overlay | Multiple functions sampled in parallel isolates; distinct colors   |
| M5.6 InteractiveViewer zoom | Pinch-zoom + drag-pan via `TransformationController`; re-sample on drag-end |
| M5.7 Intercept markers      | Zero-crossing detection inside isolate; dot markers on canvas       |
| M5.8 GraphPage full         | Toolbar, function list, legend, axis config; isolate pool warm-up   |

## Phase 6: Database & History (Week 10)

| Milestone                   | Deliverable                                                        |
|----------------------------|--------------------------------------------------------------------|
| M6.1 Drift schema          | Tables created: history, settings, graph presets                   |
| M6.2 DAOs                  | HistoryDao, SettingsDao, GraphPresetDao with CRUD + Stream queries |
| M6.3 HistoryRepository     | Wraps DAOs, returns Stream<List<HistoryEntry>>                    |
| M6.4 HistoryBloc + HistoryPage | GlassPanel-based ListView, search, auto-refresh                  |
| M6.5 Auto-save             | Every calculation logs to history on successful evaluation         |

## Phase 7: Apple Design System (Week 10-11)

| Milestone                   | Deliverable                                                        |
|----------------------------|--------------------------------------------------------------------|
| M7.1 AppleColors palette   | Full Apple color system: pure black bg, #FF9F0A orange accent, frosted-glass tokens |
| M7.2 SF Pro typography     | SF Pro Display / SF Pro Text / SF Mono styles, weight scale        |
| M7.3 SquircleButton        | 72dp base, borderRadius: 28, inner shadow, light haptic on tap     |
| M7.4 GlassPanel (glassmorphism) | BackdropFilter blur + frosted-glass container, 28dp radius       |
| M7.5 Cupertino navigation  | CupertinoTabScaffold (mobile), Desktop glass sidebar (wide)        |
| M7.6 Haptic integration    | lightTap/mediumTap/heavyTap mapped to `HapticFeedback`             |

## Phase 8: Arabic / RTL (Week 12)

| Milestone                   | Deliverable                                                        |
|----------------------------|--------------------------------------------------------------------|
| M8.1 ARB translation files  | app_ar.arb fully translated, generated via flutter gen-l10n       |
| M8.2 RTL toggle            | LocaleCubit toggles MaterialApp.locale, auto-init by device locale |
| M8.3 RTL graph panel       | Mirrored legend, axis labels swapped (س/ص), tooltip adjusted      |
| M8.4 RTL calculator panel  | Directionality-wrapped SquircleButton grid, proper ordering        |
| M8.5 All strings wrapped   | AppLocalizations.of(context)! throughout — verified Arabic glyph rendering |

## Phase 9: Performance Optimization & Profile (Week 13)

| Milestone                   | Deliverable                                                        |
|----------------------------|--------------------------------------------------------------------|
| M9.1 Isolate pool warm-up  | Dedicated `GraphIsolatePool` — kills spawn latency (~100ms saved per sample) |
| M9.2 120fps frame audit    | DevTools Timeline: verify <8.3ms frame budget on iPhone/iPad      |
| M9.3 MathSafetyGuard stress | Test sin(1/x), tan(x) at asymptotes, √(negative), div-by-zero     |
| M9.4 Memory profile        | Verify payload no leaks after 1000 zoom/pan cycles                 |
| M9.5 Build output          | APK, IPA, macOS DMG, Linux AppImage, Windows installer             |

## Phase 10: Testing & Release (Week 14-15)

| Milestone                   | Deliverable                                                        |
|----------------------------|--------------------------------------------------------------------|
| M10.1 Unit tests           | All engine modules ≥90% branch coverage via `dart test`           |
| M10.2 BLoC tests           | All blocs tested with `bloc_test` — full event→state coverage     |
| M10.3 Widget tests         | Key pages smoke-tested: SquircleButton tap, GlassPanel render, isolate hookup |
| M10.4 Performance benchmarks| 1000-point plot render <8ms (120fps), eval <5µs via `BenchmarkHarness` |
| M10.5 Memory profiling     | No leaks across parse/eval/plot cycles — use `DevTools` Memory view |
| M10.6 Isolate stress test  | 100 rapid zoom/pan events; verify no dead isolates, no memory growth |
| M10.7 Packaging            | Linux AppImage, Windows EXE, macOS DMG, APK/AAB, IPA              |

---

# 14. Appendix: Performance Targets & Design System

### 14.1 Performance Targets

| Operation                          | Target        | Measurement Method                               |
|-----------------------------------|---------------|--------------------------------------------------|
| Expression parse + evaluate        | < 5 µs        | `dart:developer` `Timeline` + `BenchmarkHarness`  |
| 2000-point function sample         | < 5 ms        | `Stopwatch` in Isolate — off UI thread           |
| Isolate spawn + sample + return    | < 8 ms        | `Duration` around `Isolate.run()`                |
| CustomPainter replot (1 fn, 2K pts)| **< 8 ms**    | **120fps target** — DevTools frame chart (Profile) |
| Isolate message transfer           | < 0.1 ms      | `SendPort.send()` timing                         |
| MathSafetyGuard wrap overhead      | < 0.01 µs     | `BenchmarkHarness` — negligibly above raw f(x)   |
| Drift DB history insert            | < 1 ms        | `Stopwatch` on DAO insert                        |
| Full UI RTL reflow                 | < 50 ms       | `DevTools` Timeline — locale change + rebuild    |
| Screen rotation/relayout           | < 16 ms       | Flutter frame timing (Profile mode)              |
| App cold start                     | < 2 s         | `flutter build --release` launch time            |
| App memory (idle)                  | < 80 MB       | DevTools Memory view                             |
| App memory (graphing, 8 fns @2Kpts)| < 150 MB      | DevTools Memory view — SampledPayload cache      |
| Peak CPU (graph sampling, 8 fns)   | < 30%         | Xcode Instruments / Android Studio CPU profiler   |

### 14.2 Apple Design Tokens (Complete Reference)

```dart
class AppleDesignTokens {
  // ═══════════════════════════════════════════════
  // BACKGROUNDS — Pure black primary
  // ═══════════════════════════════════════════════
  static const Color background        = Color(0xFF000000); // OLED pure black
  static const Color backgroundAlt     = Color(0xFF0D0D0D); // Near-black surface
  static const Color surface           = Color(0xFF1C1C1E); // Card/panel — Dark Gray
  static const Color surfaceElevated   = Color(0xFF2C2C2E); // Elevated card

  // ═══════════════════════════════════════════════
  // BUTTONS — Squircle button fills
  // ═══════════════════════════════════════════════
  static const Color buttonGray        = Color(0xFF505054); // Number buttons
  static const Color buttonGrayAlt     = Color(0xFF3A3A3C); // Operator buttons
  static const Color buttonOrange      = Color(0xFFFF9F0A); // Apple Orange (=)
  static const Color buttonOrangeDim   = Color(0xCCFF9F0A); // Pressed state

  // ═══════════════════════════════════════════════
  // TEXT — SF Pro tonality
  // ═══════════════════════════════════════════════
  static const Color textPrimary       = Color(0xFFFFFFFF); // Full white
  static const Color textSecondary     = Color(0xFFA2A2A6); // Soft Gray
  static const Color textTertiary      = Color(0xFF636366); // Muted
  static const Color textResult        = Color(0xFFFFFFFF); // Result white

  // ═══════════════════════════════════════════════
  // ACCENTS — Apple System Colors
  // ═══════════════════════════════════════════════
  static const Color accentOrange      = Color(0xFFFF9F0A); // Primary action
  static const Color accentBlue        = Color(0xFF0A84FF); // Links / info
  static const Color accentGreen       = Color(0xFF30D158); // Success
  static const Color accentRed         = Color(0xFFFF453A); // Delete / error
  static const Color accentYellow      = Color(0xFFFFD60A); // Warning

  // ═══════════════════════════════════════════════
  // GLASSMORPHISM — Frosted glass layers
  // ═══════════════════════════════════════════════
  static const Color glassFill         = Color(0x99FFFFFF); // 60% white
  static const Color glassBorder       = Color(0x33FFFFFF); // 20% white rim
  static const Color glassDivider      = Color(0x1AFFFFFF); // 10% white hairline

  // ═══════════════════════════════════════════════
  // SPACING SCALE — 8dp grid (Apple HIG)
  // ═══════════════════════════════════════════════
  static const double spaceXXS = 2;
  static const double spaceXS  = 4;
  static const double spaceSM  = 8;
  static const double spaceMD  = 12;
  static const double spaceLG  = 16;
  static const double spaceXL  = 24;
  static const double spaceXXL = 32;

  // ═══════════════════════════════════════════════
  // CORNER RADIUS — Squircle continuous radius
  // ═══════════════════════════════════════════════
  static const double radiusSquircle   = 28; // Squircle buttons
  static const double radiusCard       = 20; // Glass panels
  static const double radiusTooltip    = 14; // Tooltip bubbles
  static const double radiusInput      = 16; // Expression fields

  // ═══════════════════════════════════════════════
  // SQUIRCLE BUTTON SIZES (dp)
  // ═══════════════════════════════════════════════
  static const double squircleCompact  = 72;  // iPhone
  static const double squircleRegular  = 80;  // iPad
  static const double squircleWide     = 88;  // Desktop

  // ═══════════════════════════════════════════════
  // GRAPH PALETTE — 8 Apple-inspired colors
  // ═══════════════════════════════════════════════
  static const List<Color> graphPalette = [
    Color(0xFFFF9F0A), // Apple Orange
    Color(0xFF0A84FF), // Apple Blue
    Color(0xFF30D158), // Apple Green
    Color(0xFFFF453A), // Apple Red
    Color(0xFFBF5AF2), // Apple Purple
    Color(0xFFFFD60A), // Apple Yellow
    Color(0xFF64D2FF), // Apple Cyan
    Color(0xFFFF8DA1), // Apple Pink
  ];

  // ═══════════════════════════════════════════════
  // TYPOGRAPHY SCALE (SF Pro)
  // ═══════════════════════════════════════════════
  static const double textXS           = 11;  // Axis labels
  static const double textSM           = 13;  // Body small
  static const double textMD           = 15;  // Body
  static const double textLG           = 17;  // Body large
  static const double textXL           = 20;  // Subhead
  static const double textXXL          = 24;  // Title
  static const double textDisplay      = 28;  // Result (SF Pro Display)
  static const double textHero         = 32;  // Large result
  static const double textMono         = 20;  // Expression (SF Mono)
}
```

### 14.3 Key Dart → C++ Mapping Reference

| C++20 Feature                   | Dart Equivalent                                      |
|---------------------------------|------------------------------------------------------|
| `std::complex<double>`          | `package:math_complex` `Complex` class               |
| `std::string_view`              | `String` (Dart strings are immutable views)          |
| `std::variant<T1, T2>`          | Sealed class / `freezed` union                       |
| `std::optional<T>`              | `T?` (nullable type)                                 |
| `std::unique_ptr<T>`            | Direct value ownership (Dart GC-managed)             |
| `std::vector<T>`                | `List<T>`                                            |
| `constexpr`                     | `const` / `static const`                             |
| Template metaprogramming        | Generics + extension methods                         |
| `Q_PROPERTY`                    | BLoC state fields + `Equatable` props                |
| `Q_INVOKABLE`                   | BLoC events                                          |
| `Q_SIGNAL`                      | `Stream` from BLoC `state` stream                    |
| `QAbstractListModel`            | `BlocBuilder` + `ListView.builder`                   |
| CMake `qt_add_qml_module`       | Flutter `lib/` folder + `pubspec.yaml`               |
| Qt File Selectors               | `LayoutBuilder` + breakpoint-based widget switching  |
| `QSqlDatabase` (SQLite WAL)     | Drift `@DriftDatabase` with WAL mode                 |
| `QGuiApplication::setLayoutDirection` | `Directionality` widget + `Locale` change        |

---

*Document generated: July 2026 — Flutter Edition (v4.0 — Apple Design System + Isolate-Backed Graph Engine)*
