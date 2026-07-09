# Full Advanced Graphing Calculator & Math Suite — System Design & Implementation Plan

## Architecture Version: 2.0 (QML-First Cross-Platform)
## Target Stack: C++20 / Qt 6.10+ (Quick / QML) / Qt Graphs / SQLite / CMake
## Platforms: Linux, Windows, Android, iOS

---

# Table of Contents

1. [Project Overview](#1-project-overview)
2. [System Architecture (QML MVVM Pattern)](#2-system-architecture-qml-mvvm-pattern)
3. [Directory Structure](#3-directory-structure)
4. [Component Design & Class Hierarchy](#4-component-design--class-hierarchy)
5. [Math Expression Parsing Engine](#5-math-expression-parsing-engine)
6. [Equation Solver Engine](#6-equation-solver-engine)
7. [Graphing Engine (Qt Graphs 2D)](#7-graphing-engine-qt-graphs-2d)
8. [Database & State Management](#8-database--state-management)
9. [UI/UX Architecture (QML)](#9-uiux-architecture-qml)
10. [Responsive Layout & Fluid Scaling](#10-responsive-layout--fluid-scaling)
11. [Arabic / RTL Localization Strategy](#11-arabic--rtl-localization-strategy)
12. [Build System & Cross-Platform Configuration](#12-build-system--cross-platform-configuration)
13. [Implementation Milestones](#13-implementation-milestones)

---

# 1. System Overview

### 1.1 Problem Statement

Build a desktop + mobile graphing calculator suite that rivals GeoGebra/Desmos in capability — with advanced math parsing, piecewise functions, interactive 2D plotting (multi-touch zoom/pan), equation solving (including complex roots), SQLite history, and full Arabic/RTL support — all from a single QML-based codebase.

### 1.2 High-Level Feature Matrix

| Module           | Features                                                              |
|------------------|-----------------------------------------------------------------------|
| Expression Entry | Real-time evaluation, syntax highlighting, degree/radian toggle        |
| Math Engine      | Shunting-yard → AST → evaluation (std::complex); piecewise, trig, log, exp |
| Equation Solver  | Quadratic (analytical, complex roots), Brent-Dekker, Newton-Raphson    |
| 2D Graphing      | Qt Graphs 2D (LineSeries), multi-function overlay, multi-touch pinch-zoom, drag-pan, hover tooltips, intercept markers |
| History Panel    | SQLite-backed QML ListView, expression+result persistence             |
| Arabic UI         | One-click RTL layout flip via `setLayoutDirection`, mirrored Qt Graphs axes |

### 1.3 Technology Decisions (Rationale)

| Decision              | Choice                     | Rationale                                                                 |
|-----------------------|----------------------------|---------------------------------------------------------------------------|
| UI Framework          | Qt 6.10+ Quick / QML        | Single codebase for desktop + mobile, declarative UI, hardware-accelerated |
| Plotting              | Qt Graphs 2D (QtGraphs)     | QML-native LineSeries/SplineSeries, GPU-accelerated, built-in gesture hooks |
| Math Parser           | Custom C++ Implementation   | Full control over piecewise syntax, complex numbers, zero GPL dependency |
| Storage              | SQLite (QSqlDatabase)         | Zero-config, embedded, Qt-native API, WAL mode for perf                  |
| Build System         | CMake 3.22+                 | Cross-platform, `qt_add_qml_module`, `qt_add_executable`                  |
| Numeric Types        | `std::complex<double>`      | C++ standard, full trig/hyperbolic/exp support for complex domain          |
| Mobile Gestures      | Qt 6 Pointer Handlers       | PinchHandler, DragHandler, WheelHandler — unified mouse + multi-touch API |

---

# 2. System Architecture (QML MVVM Pattern)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER (QML)                        │
│                                                                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌───────────┐ │
│  │  MainWindow   │  │  CalcPanel   │  │  GraphPanel  │  │HistoryPanel│ │
│  │ (Application  │  │ (Rectangle)  │  │ (Rectangle)  │  │(Rectangle) │ │
│  │   Window)     │  │ - GridLayout │  │ - GraphsView │  │- ListView  │ │
│  │ - TabBar      │  │ - Buttons    │  │ - LineSeries │  │ - Delegate │ │
│  │ - SwipeView   │  │ - Expression │  │ - PinchHand- │  │            │ │
│  └──────┬────────┘  └──────┬───────┘  │   ler/Drag   │  └─────┬──────┘ │
│         │                  │           │   /Wheel     │        │         │
│         │                  │           └──────┬───────┘        │         │
├─────────┼──────────────────┼──────────────────┼────────────────┼─────────┤
│         ▼                  ▼                  ▼                ▼         │
│                      VIEWMODEL LAYER (C++ QObject)                      │
│                                                                         │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                    CalculatorViewModel                          │   │
│  │  Q_PROPERTY: expression, result, mode, angleMode, isRTL        │   │
│  │  Q_INVOKABLE: calculate(), clear(), appendInput()               │   │
│  │  Signals: resultChanged(), errorOccurred()                    │   │
│  └──────────────────┬──────────────────────────────┬───────────────┘   │
│                     │                              │                     │
│  ┌──────────────────▼──────────┐  ┌───────────────▼────────────────┐   │
│  │     GraphViewModel        │  │    HistoryViewModel            │   │
│  │  Q_PROPERTY: functions,   │  │  Q_PROPERTY: entries (ListModel)│   │
│  │    xRange, yRange         │  │  Q_INVOKABLE: clearHistory()    │   │
│  │  Q_INVOKABLE: addFunc(),  │  │  Signal: entriesChanged()      │   │
│  │    removeFunc(), zoom(),  │  └────────────────────────────────┘   │
│  │    pan(), sampleData()    │                                       │
│  └──────────┬───────────────┘                                       │
│             │                                                       │
├─────────────┼───────────────────────────────────────────────────────┤
│             ▼                                                       │
│                    DOMAIN / SERVICE LAYER (Pure C++)                  │
│                                                                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐   │
│  │ MathEngine    │  │ SolverEngine │  │ GraphSampler         │   │
│  │ (Parser/AST)  │  │ (RootFinder) │  │ (adaptive sampling)  │   │
│  └──────┬───────┘  └──────┬───────┘  └──────────┬───────────┘   │
│         │                  │                      │                │
├─────────┼──────────────────┼──────────────────────┼────────────────┤
│         ▼                  ▼                      ▼                │
│                     PERSISTENCE LAYER                              │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │                    DatabaseManager                           │  │
│  │  QSqlDatabase (SQLite, WAL mode), History CRUD, Settings    │  │
│  └──────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
```

### 2.1 Cross-Platform Component Mapping

| Layer | Desktop (Linux/Windows) | Mobile (Android/iOS) |
|-------|------------------------|----------------------|
| Presentation | Same QML files | Same QML files, platform file selectors for tuning |
| Touch input | `WheelHandler` + `DragHandler` | `PinchHandler` + `DragHandler` |
| Navigation | TabBar click (mouse) | SwipeView swipe + TabBar tap |
| Layout | Wide sidebar (column) | Bottom tab bar + full-width panels |
| Build | `cmake -G Ninja` | `qt-cmake` for Android/iOS toolchain |

### 2.2 Separation Constraints

- Presentation layer (`.qml` files) has ZERO business logic — only bindings, layouts, and visual properties.
- ViewModel layer (C++ `QObject` subclasses) is the sole bridge: exposes `Q_PROPERTY` and `Q_INVOKABLE` to QML.
- Domain layer is pure `std::` C++20 — no Qt includes, testable without Qt runtime.
- Persistence uses `QSqlDatabase` but exposes simple struct-based APIs.

---

# 3. Directory Structure

```
CalculatorSuite/
├── CMakeLists.txt                       # Root CMake — find_package, qt_add_executable
├── src/
│   ├── main.cpp                        # QApplication, engine init, qmlRegisterType
│   │
│   ├── engine/                         # Domain layer — pure C++20, NO Qt deps
│   │   ├── CMakeLists.txt
│   │   ├── include/engine/
│   │   │   ├── MathEngine.h            # ExpressionParser + Evaluator facade
│   │   │   ├── Token.h                # Token types and class
│   │   │   ├── Lexer.h               # String → Token stream
│   │   │   ├── Parser.h              # Token stream → AST (Shunting-Yard)
│   │   │   ├── ASTNode.h             # AST node hierarchy (Number, Binary, Func, Piecewise)
│   │   │   ├── PiecewiseParser.h     # Piecewise branch detection
│   │   │   ├── SolverEngine.h        # Root-finding facade
│   │   │   ├── QuadraticSolver.h     # aX² + bX + c = 0 with std::complex
│   │   │   ├── BrentFinder.h         # Brent-Dekker method (guaranteed convergence)
│   │   │   ├── NewtonRaphsonFinder.h
│   │   │   ├── GraphSampler.h         # Evaluate f(x) over [min, max] → QVector<QPointF>
│   │   │   ├── FunctionRegistry.h    # Built-in functions (sin, cos, tan, log, sqrt...)
│   │   │   └── Constants.h           # π, e, etc.
│   │   │
│   │   └── src/
│   │       ├── Lexer.cpp
│   │       ├── Parser.cpp
│   │       ├── ASTNode.cpp
│   │       ├── PiecewiseFunctions.cpp
│   │       ├── QuadraticSolver.cpp
│   │       ├── BrentFinder.cpp
│   │       ├── NewtonRaphsonFinder.cpp
│   │       ├── GraphSampler.cpp
│   │       ├── FunctionRegistry.cpp
│   │       └── Token.cpp
│   │
│   ├── database/                      # Persistence layer
│   │   ├── CMakeLists.txt
│   │   ├── include/database/
│   │   │   └── DatabaseManager.h      # SQLite init, history CRUD, settings
│   │   └── src/
│   │       └── DatabaseManager.cpp
│   │
│   └── viewmodels/                    # ViewModel layer (C++ QObjects → QML)
│       ├── CMakeLists.txt
│       ├── include/viewmodels/
│       │   ├── CalculatorViewModel.h  # Main ViewModel — eval, input handling
│       │   ├── GraphViewModel.h       # Manages function list, triggers sampling
│       │   ├── HistoryViewModel.h     # QAbstractListModel for history ListView
│       │   └── AppBridge.h            # isMobile, platform info, scaling helpers
│       └── src/
│           ├── CalculatorViewModel.cpp
│           ├── GraphViewModel.cpp
│           ├── HistoryViewModel.cpp
│           └── AppInfo.cpp
│
├── qml/                               # Presentation layer — all QML
│   ├── qmldir                         # QML module definition
│   ├── main.qml                       # ApplicationWindow entry point
│   ├── panels/
│   │   ├── CalculatorPanel.qml        # Expression input + button grid
│   │   ├── GraphPanel.qml            # GraphsView + LineSeries + gesture handlers
│   │   ├── HistoryPanel.qml           # ListView with history delegates
│   │   └── SolverPanel.qml           # Equation input + solution display
│   ├── components/
│   │   ├── CalcButton.qml            # Styled calculator button (reusable)
│   │   ├── ExpressionInput.qml       # TextField with syntax styling
│   │   ├── ResultDisplay.qml         # QML Text with result formatting
│   │   ├── FunctionColorPicker.qml     # Per-function color chooser
│   │   └── ComplexLabel.qml         # Displays "a + bi" formatted text
│   ├── styles/
│   │   ├── Theme.qml                 # Color palette, font sizes, spacing tokens
│   │   ├── dark.qml                   # Dark variant of Theme
│   │   └── light.qml                 # Light variant of Theme
│   ├── +mobile/                       # Qt File Selector overrides for mobile
│   │   ├── CalculatorPanel.qml        # Larger buttons, more spacing
│   │   └── GraphPanel.qml            # Higher touch-target sizes
│   └── +desktop/                     # Qt File Selector overrides for desktop
│       ├── CalculatorPanel.qml
│       └── GraphPanel.qml
│
├── resources/
│   ├── translations/
│   │   ├── calculator_en.ts
│   │   └── calculator_ar.ts
│   └── icons/
│       └── *.svg
│
├── android/                           # Android-specific assets
│   ├── AndroidManifest.xml
│   └── res/
│       └── mipmap-*/ic_launcher.png
│
├── ios/                               # iOS-specific configuration
│   └── Info.plist
│
└── tests/
    ├── CMakeLists.txt
    ├── test_lexer.cpp
    ├── test_parser.cpp
    ├── test_ast_eval.cpp
    ├── test_piecewise.cpp
    ├── test_quadratic_solver.cpp
    ├── test_brent_finder.cpp
    └── test_graph_sampler.cpp
```

---

# 4. Component Design & Class Hierarchy

### 4.1 QML Component Tree

```
CalculatorApp
 └─ ApplicationWindow (id: window)
     ├─ header: ToolBar
     │    ├─ RowLayout
     │    │    ├─ Label { text: "Calculator Suite" }
     │    │    ├─ TabBar { id: tabs; TabButton * 4 }
     │    │    └─ Button { text: "العربية" / "EN"; onClicked: toggleRTL() }
     │    └─ ToolSeparator
     │
     └─ SwipeView (currentIndex: tabs.currentIndex, interactive: AppInfo.isMobile)
          ├─ CalculatorPanel          ─ index 0
          │    ├─ ExpressionInput (TextField, binding to CalcVM)
          │    ├─ ResultDisplay (Label, binding to CalcVM.result)
          │    ├─ GridLayout (6 cols desktop, 4 cols mobile)
          │    │    └─ CalcButton * N (reusable component)
          │    └─ RowLayout (mode buttons: DEG/RAD, clear, backspace)
          │
          ├─ SolverPanel              ─ index 1
          │    ├─ TextField (equation input: "5x^2 + 3x + 3 = 0")
          │    ├─ Button { text: "Solve" }
          │    └─ ColumnLayout (solution display)
          │         ├─ ComplexLabel (x₁)
          │         └─ ComplexLabel (x₂)
          │
          ├─ GraphPanel               ─ index 2
          │    ├─ RowLayout (toolbar)
          │    │    ├─ TextField (f(x) = ...)
          │    │    ├─ ColorPicker (per-function)
          │    │    └─ Button [+]
          │    ├─ GraphsView (id: graphView)
          │    │    ├─ ValueAxis (id: xAxis)
          │    │    ├─ ValueAxis (id: yAxis)
          │    │    └─ LineSeries (id: curve) * N functions
          │    ├─ PinchHandler → zoom
          │    ├─ DragHandler  → pan
          │    ├─ WheelHandler → zoom (desktop)
          │    └─ HoverHandler → tooltip with (x, y) coords
          │
          └─ HistoryPanel             ─ index 3
               ├─ TextField (search/filter)
               └─ ListView (model: HistoryViewModel)
                    └─ delegate: Rectangle
                         ├─ Text { text: entry.expression }
                         └─ Text { text: entry.result }
```

### 4.2 C++ ViewModel → QML Binding Contracts

#### CalculatorViewModel

```cpp
class CalculatorViewModel : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString expression READ expression WRITE setExpression NOTIFY expressionChanged)
    Q_PROPERTY(QString result READ result NOTIFY resultChanged)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorOccurred)
    Q_PROPERTY(AngleMode angleMode READ angleMode WRITE setAngleMode NOTIFY angleModeChanged)
    Q_PROPERTY(bool isRTL READ isRTL WRITE setRTL NOTIFY rtlChanged)

public:
    Q_INVOKABLE void calculate();
    Q_INVOKABLE void appendInput(const QString& text);
    Q_INVOKABLE void clear();
    Q_INVOKABLE void backspace();

signals:
    void expressionChanged();
    void resultChanged();
    void angleModeChanged();
    void rtlChanged();
    void errorOccurred(const QString& msg);
};
```

#### GraphViewModel

```cpp
class GraphViewModel : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList functions READ functions NOTIFY functionsChanged)
    Q_PROPERTY(double xMin READ xMin WRITE setXMin NOTIFY rangeChanged)
    Q_PROPERTY(double xMax READ xMax WRITE setXMax NOTIFY rangeChanged)
    Q_PROPERTY(double yMin READ yMin WRITE setYMin NOTIFY rangeChanged)
    Q_PROPERTY(double yMax READ yMax WRITE setYMax NOTIFY rangeChanged)

public:
    Q_INVOKABLE void addFunction(const QString& expression, const QColor& color);
    Q_INVOKABLE void removeFunction(int index);
    Q_INVOKABLE QVariantList sample(int functionIndex, int pointCount);
    Q_INVOKABLE QString getPointInfo(int functionIndex, double x);

signals:
    void functionsChanged();
    void rangeChanged();
    void pointHovered(double x, double y, int functionIndex);
};
```

#### HistoryViewModel

```cpp
class HistoryViewModel : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(int count READ rowCount NOTIFY countChanged)

public:
    enum Roles { ExpressionRole = Qt::UserRole + 1, ResultRole, ModeRole, TimestampRole };

    int rowCount(const QModelIndex& parent = {}) const override;
    QVariant data(const QModelIndex& index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE void clearHistory();
    Q_INVOKABLE void addEntry(const QString& expr, const QString& result, const QString& mode);

signals:
    void countChanged();
};
```

#### AppInfo (Singleton)

```cpp
class AppInfo : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool isMobile READ isMobile CONSTANT)
    Q_PROPERTY(qreal dp READ dp NOTIFY scalingChanged)
    Q_PROPERTY(QString platform READ platform CONSTANT)

public:
    bool isMobile() const {
#if defined(Q_OS_ANDROID) || defined(Q_OS_IOS)
        return true;
#else
        return false;
#endif
    }
    qreal dp() const; // Screen.width / 360 — density-independent pixel factor
    QString platform() const;
};
```

---

# 5. Math Expression Parsing Engine

### 5.1 Architecture (Two-Pass: Lexer → Shunting-Yard → AST)

```
Input: "5*sin(x)^2 + piecewise(x^2, x>0, -x, x<=0)"
                    │
                    ▼
            ┌──────────────┐
            │    LEXER     │  Positional scan, character-by-character
            │ (TokenStream) │  Produces: NUMBER, IDENTIFIER, OPERATOR,
            └──────┬───────┘      LPAREN, RPAREN, COMMA, SEMICOLON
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
            │              │  Returns: std::complex<double> or error
            └──────────────┘
```

### 5.2 Token Types

```cpp
enum class TokenType {
    Number,        // 3.14, 42, 1e-5, 0xFF
    Identifier,     // x, y, sin, piecewise, sqrt
    Operator,      // +, -, *, /, ^, %, <, >, <=, >=, ==, !=
    LParen, RParen,
    Comma,
    Semicolon,
    Keyword,      // if, then, else, otherwise
    EndOfInput
};

struct Token {
    TokenType type;
    std::string_view text;
    double numericValue;
    size_t position;
};
```

### 5.3 Operator Precedence Table

| Operator(s)                      | Associativity | Precedence |
|----------------------------------|---------------|------------|
| `^`                             | Right         | 4 (highest) |
| `*` `/` `%`                     | Left          | 3          |
| `+` `-`                         | Left          | 2          |
| `<` `>` `<=` `>=` `==` `!=`      | Left          | 1 (lowest) |
| `if` (ternary)                  | Right         | 0          |

### 5.4 AST Node Hierarchy

```cpp
class ASTNode {
public:
    virtual ~ASTNode() = default;
    virtual Complex evaluate(const Context& ctx) const = 0;
};

class NumberNode : public ASTNode { Complex value; };
class VariableNode : public ASTNode { std::string name; };
class UnaryOpNode : public ASTNode { enum Op { Negate, Not }; std::unique_ptr<ASTNode> operand; };
class BinaryOpNode : public ASTNode { enum Op { ADD, SUB, MUL, DIV, POW, LT, GT, LE, GE, EQ, NE, AND, OR }; std::unique_ptr<ASTNode> left, right; };
class FunctionNode : public ASTNode { std::string name; std::vector<std::unique_ptr<ASTNode>> args; };

class PiecewiseNode : public ASTNode {
    struct Branch {
        std::unique_ptr<ASTNode> value;
        std::unique_ptr<ASTNode> condition; // nullptr = else/default
    };
    std::vector<Branch> branches;
    Complex evaluate(const Context& ctx) const override;
};
```

### 5.5 Piecewise Parsing Strategy

**User-facing syntax:**
```
piecewise(x^2, x > 0, -x, x <= 0)
```
Alternate form:
```
x^2 if x > 0; -x if x <= 0; 0 otherwise
```

**Parsing flow:**
1. Lexer emits `piecewise` as `IDENTIFIER`.
2. Parser sees `piecewise` + `(` — enters piecewise-parse mode.
3. Alternates between expression and condition tokens, comma-separated.
4. Odd count = last arg is default/else branch.
5. Builds `PiecewiseNode` with ordered branches.

**Evaluation:**
```cpp
Complex PiecewiseNode::evaluate(const Context& ctx) const {
    for (auto& branch : branches) {
        if (!branch.condition) return branch.value->evaluate(ctx);
        Complex condVal = branch.condition->evaluate(ctx);
        if (std::norm(condVal) > 0.0) return branch.value->evaluate(ctx);
    }
    return Complex(NAN, NAN);
}
```

### 5.6 Safety & Error Handling

| Issue               | Handling                                            |
|---------------------|-----------------------------------------------------|
| Division by zero    | Return ±inf, set error flag                         |
| Unmatched paren     | Lexer error with position                           |
| Unknown function   | Throw `ParseError` with "did you mean?" suggestion   |
| Deep recursion     | AST depth limit (default 1000)                      |
| Piecewise no match | Returns NaN, QML displays "undefined"                |

---

# 6. Equation Solver Engine

### 6.1 Solver Architecture

```
User input: "5x^2 + 3x + 3 = 0"
                  │
                  ▼
      ┌─────────────────────┐
      │  Parser rewrites     │
      │  as f(x) = 5x²+3x+3 │
      └──────────┬──────────┘
                 ▼
      ┌─────────────────────┐
      │ SolverEngine::solve  │
      │ detect degree:       │
      │  deg=1 → linear    │
      │  deg=2 → quadratic   │
      │  deg>2 → numeric   │
      └──────────┬──────────┘
                 ▼
      ┌─────────────────────┐      ┌────────────────────┐
      │ QuadraticSolver     │────→ │ Complex x1, x2  │
      │ (analytical)       │      │ nature enum      │
      └─────────────────────┘      └────────────────────┘
                OR
      ┌─────────────────────┐      ┌────────────────────┐
      │ BrentFinder         │────→ │ root, iterations,  │
      │ (bracketed numeric) │      │ converged flag     │
      └─────────────────────┘      └────────────────────┘
```

### 6.2 Root-Finding Dispatch

| Equation Form      | Method                | Why                                      |
|--------------------|-----------------------|------------------------------------------|
| `ax + b = 0`       | Direct linear         | O(1), trivial                            |
| `ax² + bx + c = 0` | Quadratic formula     | Analytical, exact, includes complex      |
| General `f(x) = 0` | Brent-Dekker          | Guaranteed convergence, superlinear speed |

### 6.3 Quadratic Solver (std::complex)

```cpp
struct QuadraticResult {
    Complex x1, x2;
    enum Nature { RealDistinct, RealRepeated, ComplexConjugate } nature;
};

QuadraticResult solve(double a, double b, double c) {
    Complex disc(b*b - 4.0*a*c, 0.0);
    Complex sqrtD = std::sqrt(disc);
    Complex denom = 2.0 * a;
    Complex x1 = (-Complex(b) + sqrtD) / denom;
    Complex x2 = (-Complex(b) - sqrtD) / denom;
    // Determine nature from real discriminant
}
```

### 6.4 Display Strategy

```
Real distinct:   x₁ = 3, x₂ = -2
Real repeated:   x = 0.5 (double root)
Complex pair:    x₁ = -1.5 + 0.866i,  x₂ = -1.5 - 0.866i
```

---

# 7. Graphing Engine (Qt Graphs 2D)

### 7.1 Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│ GraphPanel.qml                                                  │
│                                                                 │
│  GraphsView (id: graphView)                                     │
│  ├─ axisX: ValueAxis (id: xAxis)                                │
│  ├─ axisY: ValueAxis (id: yAxis)                                │
│  ├─ LineSeries (id: curve_0) ... curve_N (repeater)              │
│  ├─ ScatterSeries (intercept markers)                           │
│  └─ custom legend (Repeater of Rect + Label)                     │
│                                                                 │
│  PinchHandler → zoom toward centroid                             │
│  DragHandler  → pan via axis translation                           │
│  WheelHandler → zoom (desktop scroll)                          │
│  HoverHandler + MouseArea → tooltip with pixelToCoord             │
│                                                                 │
└──────────────────────┬──────────────────────────────────────────┘
                        │ binds to
                        ▼
┌─────────────────────────────────────────────────────────────────┐
│ GraphViewModel (C++)                                               │
│  - List<GraphConfig> m_functions                                       │
│  - AxisRange m_xRange, m_yRange                                   │
│  - Q_INVOKABLE sample(index, N) → QVariantList of {x, y} points  │
│  - Q_INVOKABLE hoverInfo(index, x) → formatted tooltip string    │
└──────────────────────┬──────────────────────────────────────────┘
                        │ uses
                        ▼
┌─────────────────────────────────────────────────────────────────┐
│ GraphSampler (pure C++)                                    │
│  - Sample f(x) across adaptive intervals                  │
│  - Detects discontinuities (jump > threshold)             │
│  - Returns QVector<QPointF> for Qt Graphs consumption       │
└─────────────────────────────────────────────────────────────┘
```

### 7.2 Qt Graphs QML Implementation

```qml
import QtQuick
import QtGraphs

GraphsView {
    id: graphView
    anchors.fill: parent

    theme: GraphsTheme {
        colorScheme: GraphsTheme.ColorScheme.Dark
        seriesColors: ["#4AD9D9", "#FF6B6B", "#FFD93D", "#6BCB77"]
        grid.mainColor: "#30363D"
        grid.subColor: "#21262D"
        backgroundColor: "#0D1117"
    }

    axisX: ValueAxis {
        id: xAxis
        min: -10; max: 10
        tickInterval: 2; subTickCount: 4
        labelDecimals: 1
        labelColor: "#E6EDF3"
    }

    axisY: ValueAxis {
        id: yAxis
        min: -10; max: 10
        tickInterval: 2; subTickCount: 4
        labelDecimals: 1
        labelColor: "#E6EDF3"
    }

    Repeater {
        model: graphViewModel.functions
        delegate: LineSeries {
            id: curve
            width: 2
            color: model.color
            // Points populated from C++ via graphViewModel.sample(index, 500)
        }
    }

    // === Custom gestures (centroid-based pinch zoom) ===
    PinchHandler {
        target: null
        property real lastScale: 1
        onActiveChanged: if (!active) lastScale = 1
        onScaleChanged: (delta) => {
            let factor = delta / lastScale; lastScale = delta;
            let cx = (xAxis.min + xAxis.max) / 2;
            let cy = (yAxis.min + yAxis.max) / 2;
            let nw = (xAxis.max - xAxis.min) / factor;
            let nh = (yAxis.max - yAxis.min) / factor;
            xAxis.min = cx - nw/2; xAxis.max = cx + nw/2;
            yAxis.min = cy - nh/2; yAxis.max = cy + nh/2;
            graphViewModel.setRange(xAxis.min, xAxis.max, yAxis.min, yAxis.max);
        }
    }

    DragHandler {
        property real lx: 0, ly: 0
        onActiveChanged: if (active) { lx = 0; ly = 0; }
        onTranslationChanged: (delta) => {
            let dx = -(delta.x - lx) / graphView.width  * (xAxis.max - xAxis.min);
            let dy =  (delta.y - ly) / graphView.height * (yAxis.max - yAxis.min);
            xAxis.min += dx; xAxis.max += dx;
            yAxis.min += dy; yAxis.max += dy;
            lx = delta.x; ly = delta.y;
            graphViewModel.setRange(xAxis.min, xAxis.max, yAxis.min, yAxis.max);
        }
    }

    WheelHandler {
        onWheel: (event) => {
            let factor = event.angleDelta.y > 0 ? 0.85 : 1.18;
            let cx = (xAxis.min + xAxis.max) / 2;
            let cy = (yAxis.min + yAxis.max) / 2;
            let nw = (xAxis.max - xAxis.min) * factor;
            let nh = (yAxis.max - yAxis.min) * factor;
            xAxis.min = cx - nw/2; xAxis.max = cx + nw/2;
            yAxis.min = cy - nh/2; yAxis.max = cy + nh/2;
            graphViewModel.setRange(xAxis.min, xAxis.max, yAxis.min, yAxis.max);
        }
    }
}
```

### 7.3 Point-to-Coord Conversion (Hover Tooltip)

Qt Graphs `GraphsView` does not expose `pixelToCoord()` directly. Strategy:

```qml
MouseArea {
    id: hoverArea
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.NoButton // transparent to gestures

    onPositionChanged: (mouse) => {
        let x = xAxis.min + (mouse.x / graphView.width) * (xAxis.max - xAxis.min);
        let y = yAxis.min + ((graphView.height - mouse.y) / graphView.height) * (yAxis.max - yAxis.min);
        tooltip.text = graphViewModel.getPointInfo(0, x);
        tooltip.visible = true;
        tooltip.x = mouse.x + 12;
        tooltip.y = mouse.y - 30;
    }
    onExited: tooltip.visible = false;
}
```

### 7.4 Adaptive Sampling Buffer

```cpp
struct GraphSampler {
    struct SampleResult {
        QVector<QPointF> points;     // (x, y) data
        QVector<QPointF> intercepts; // roots where |y| < epsilon
    };

    SampleResult sample(ASTNode* expr, double xMin, double xMax, int maxPoints);
    // 1. Uniform initial sampling at maxPoints / 4 resolution
    // 2. Subdivide intervals where |slope change| > threshold
    // 3. Insert NaN where |y(x+h) - y(x)| > jumpThreshold (discontinuity)
    // 4. Find zeros via sign-change detection → intercepts list
};
```

---

# 8. Database & State Management

### 8.1 SQLite Schema

```sql
CREATE TABLE IF NOT EXISTS calculation_history (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    expression  TEXT NOT NULL,
    result      TEXT NOT NULL,
    mode        TEXT DEFAULT 'basic',
    timestamp   DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_history_time ON calculation_history(timestamp DESC);

CREATE TABLE IF NOT EXISTS session_state (
    key   TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS graph_presets (
    id      INTEGER PRIMARY KEY AUTOINCREMENT,
    name    TEXT NOT NULL,
    config  TEXT NOT NULL  -- JSON: functions, xRange, yRange, colors
);
```

### 8.2 DatabaseManager API

```cpp
class DatabaseManager {
public:
    bool initialize(const QString& dbPath = "calculator.db");

    // History
    void saveCalculation(const QString& expr, const QString& result, const QString& mode);
    QList<HistoryEntry> getRecentHistory(int limit = 100);
    void clearHistory();

    // Session
    void saveSetting(const QString& key, const QString& value);
    QString loadSetting(const QString& key, const QString& defaultValue = {});

    // Graph presets
    void saveGraphPreset(const QString& name, const QString& json);
    QVector<GraphPreset> loadGraphPresets();
};
```

### 8.3 HistoryViewModel ↔ HistoryPanel Data Flow

```
HistoryViewModel (QAbstractListModel)
    ├─ loads from DatabaseManager on construction
    ├─ exposes roles: expression, result, mode, timestamp
    ├─ Q_INVOKABLE clearHistory() → db.clearHistory() → beginResetModel()/endResetModel()
    └─ Q_INVOKABLE addEntry() → db.saveCalculation() → beginInsertRows()/endInsertRows()


HistoryPanel.qml
    ListView {
        model: historyViewModel
        delegate: Rectangle {
            Label { text: model.expression; font.bold: true }
            Label { text: "= " + model.result; color: "#4AD9FF" }
            MouseArea { onClicked: calcVM.setExpression(model.expression) }
        }
    }
```

---

# 9. UI/UX Architecture (QML)

### 9.1 Theme System

```qml
// Theme.qml — base styling tokens
pragma Singleton

QtObject {
    readonly property color bgPrimary:     "#0D1117"
    readonly property color bgPanel:       "#161B22"
    readonly property color bgButton:      "#21262D"
    readonly property color bgHover:       "#30363D"
    readonly property color bgActive:      "#1C2128"

    readonly property color textPrimary:   "#E6EDF3"
    readonly property color textSecondary: "#8B949E"
    readonly property color accent:        "#4AD9FF"
    readonly property color accentAlt:     "#4AD9D9"
    readonly property color error:         "#FF6B6B"
    readonly property color success:         "#6BCB77"

    readonly property color border:         "#30363D"
    readonly property int borderRadius:     12
    readonly property int spacing:         8

    readonly property font fontMono: Qt.font({ family: "JetBrains Mono", pixelSize: 18 })
    readonly property font fontDisplay: Qt.font({ family: "Segoe UI", pixelSize: 28, weight: Font.Bold })
}
```

### 9.2 Main Layout (SwipeView + TabBar)

```qml
// main.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window
    visible: true
    title: "Calculator Suite"
    width: AppInfo.isMobile ? Screen.width : 1200
    height: AppInfo.isMobile ? Screen.height : 800
    color: Theme.bgPrimary

    header: ToolBar {
        background: Rectangle { color: Theme.bgPanel }
        RowLayout {
            anchors.fill: parent
            Label {
                text: qsTr("Calculator Suite")
                color: Theme.textPrimary
                font.pixelSize: 18; font.bold: true
                Layout.leftMargin: 16
            }
            TabBar {
                id: tabBar
                Layout.fillWidth: true
                TabButton { text: qsTr("Calculator") }
                TabButton { text: qsTr("Solver") }
                TabButton { text: qsTr("Graph") }
                TabButton { text: qsTr("History") }
            }
            Button {
                text: calcVM.isRTL ? "EN" : "AR"
                onClicked: calcVM.toggleRTL()
                Layout.rightMargin: 16
            }
        }
    }

    SwipeView {
        id: swipeView
        anchors.fill: parent
        currentIndex: tabBar.currentIndex
        interactive: AppInfo.isMobile

        CalculatorPanel { }
        SolverPanel { }
        GraphPanel { }
        HistoryPanel { }
    }
}
```

### 9.3 Calculator Panel (Button Grid)

```qml
// CalculatorPanel.qml
Pane {
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacing

        ExpressionInput { Layout.fillWidth: true }
        ResultDisplay { Layout.fillWidth: true }

        GridLayout {
            id: buttonGrid
            Layout.fillWidth: true; Layout.fillHeight: true
            columns: AppInfo.isMobile ? 4 : 6
            columnSpacing: 4; rowSpacing: 4

            Repeater {
                model: [
                    "sin","cos","tan","(", ")","DEL",
                    "7","8","9","/","x²","AC",
                    "4","5","6","*","√","π",
                    "1","2","3","-","e","^",
                    "0",".","±","+","Ans","="
                ]
                delegate: CalcButton {
                    text: modelData
                    isOperator: modelData.match(/[+\-*/^]/)
                    isAction: modelData === "="
                }
            }
        }

        RowLayout {
            Button {
                text: calcVM.angleMode === AngleMode.Deg ? "DEG" : "RAD"
                onClicked: calcVM.toggleAngleMode()
            }
        }
    }
}
```

---

# 10. Responsive Layout & Fluid Scaling

### 10.1 Density-Independent Pixel Strategy

```qml
// AppInfo.h — exposed to QML
qreal dp() const { return Screen.width / 360.0; }  // 360dp baseline
```

**Usage in QML:**
```qml
import Calculator 1.0

Rectangle {
    width: 48 * AppInfo.dp    // 48dp touch target
    height: 48 * AppInfo.dp
    radius: 8 * AppInfo.dp
}

Text {
    font.pixelSize: Math.round(14 * AppInfo.dp)
}
```

### 10.2 Breakpoint System

```qml
readonly property bool isWide:   Screen.width >= 600 * AppInfo.dp
readonly property bool isTouch: AppInfo.isPrimary === "touch"

// In CalculatorPanel:
GridLayout {
    columns: isWide ? 6 : (isTouch ? 4 : 6)
    ...
}
```

### 10.3 Qt File Selectors (Platform-Specific QML Overrides)

```
qml/CalculatorPanel.qml          ← base (desktop defaults)
qml/+mobile/CalculatorPanel.qml  ← override for mobile (larger buttons, simpler layout)
qml/+desktop/CalculatorPanel.qml ← override for desktop (wider grid, keyboard shortcuts)
```

Activated in `main.cpp`:
```cpp
QQmlApplicationEngine engine;
QQmlFileSelector* fs = QQmlFileSelector::get(&engine);
#if defined(Q_OS_ANDROID) || defined(Q_OS_IOS)
fs->setExtraSelectors({"mobile"});
#endif
```

---

# 11. Arabic / RTL Localization Strategy

### 11.1 Approach

- `QGuiApplication::setLayoutDirection(Qt::RightToLeft)` on toggle.
- Qt Quick Controls 2 has native RTL support for `ApplicationWindow`, `TabBar`, `SwipeView`.
- QML `LayoutMirroring` attached property for custom component mirroring.
- Custom Qt Graphs view (ValueAxis labels, legend) must be mirrored manually.

### 11.2 Translation Files

```qml
// In QML:
Label { text: qsTr("Calculator") }
```

```xml
<!-- calculator_ar.ts -->
<context>
    <name>CalculatorPanel</name>
    <message>
        <source>Calculator</source>
        <translation>آلة حاسبة</translation>
    </message>
    <message>
        <source>History</source>
        <translation>السجل</translation>
    </message>
</context>
```

### 11.3 Layout Mirroring in QML

```qml
// GraphPanel.qml
Item {
    id: graphRoot
    property bool isRTL: calcVM.isRTL

    GraphsView {
        id: graphView
        anchors { left: isRTL ? legend.right : parent.left; right: isRTL ? parent.right : legend.left; ... }
    }

    ColumnLayout {
        id: legend
        anchors {
            right: isRTL ? parent.right : undefined
            left: isRTL ? undefined : parent.right
        }
    }

    // Axis label mirroring on Language change
    onIsRTLChanged: {
        if (isRTL) {
            xAxis.label = "س";
            yAxis.label = "ص";
        } else {
            xAxis.label = "x";
            yAxis.label = "y";
        }
    }
}
```

---

# 12. Build System & Cross-Platform Configuration

### 12.1 Root CMakeLists.txt

```cmake
cmake_minimum_required(VERSION 3.22)
project(CalculatorSuite VERSION 1.0.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

# ── Qt Components ───────────────────────────────────────────────
find_package(Qt6 6.10 REQUIRED COMPONENTS
    Core
    Quick
    QuickControls2
    QuickLayouts
    Graphs
    Sql
)

qt_standard_project_setup()

# ── Domain layer (pure C++) ────────────────────────────
add_library(engine_lib STATIC
    src/engine/src/Lexer.cpp
    src/engine/src/Parser.cpp
    src/engine/src/ASTNode.cpp
    src/engine/src/PiecewiseFunctions.cpp
    src/engine/src/QuadraticSolver.cpp
    src/engine/src/BrentFinder.cpp
    src/engine/src/NewtonRaphsonFinder.cpp
    src/engine/src/GraphSampler.cpp
    src/engine/src/FunctionRegistry.cpp
    src/engine/src/Token.cpp
)
target_include_directories(engine_lib PUBLIC src/engine/include)

# ── Database layer ────────────────────────────────────────
add_library(database_lib STATIC
    src/database/src/DatabaseManager.cpp
)
target_include_directories(database_lib PUBLIC src/database/include)
target_link_libraries(database_lib PUBLIC Qt6::Sql)

# ── ViewModel layer ───────────────────────────────────────
add_library(viewmodels_lib STATIC
    src/viewmodels/src/CalculatorViewModel.cpp
    src/viewmodels/src/GraphViewModel.cpp
    src/viewmodels/src/HistoryViewModel.cpp
    src/viewmodels/src/AppInfo.cpp
)
target_include_directories(viewmodels_lib PUBLIC src/viewmodels/include)
target_link_libraries(viewmodels_lib PUBLIC
    engine_lib database_lib Qt6::Core Qt6::Quick)

# ── Main executable ───────────────────────────────────────
qt_add_executable(CalculatorApp
    src/main.cpp
    resources/translations/calculator_en.ts
    resources/translations/calculator_ar.ts
)

qt_add_qml_module(CalculatorApp
    URI Calculator
    VERSION 1.0
    QML_FILES
        qml/main.qml
        qml/panels/CalculatorPanel.qml
        qml/panels/SolverPanel.qml
        qml/panels/GraphPanel.qml
        qml/panels/HistoryPanel.qml
        qml/components/CalcButton.qml
        qml/components/ExpressionInput.qml
        qml/components/ResultDisplay.qml
        qml/components/FunctionColorPicker.qml
        qml/components/ComplexLabel.qml
        qml/styles/Theme.qml
    RESOURCES
        resources/icons/
)

target_link_libraries(CalculatorApp PRIVATE
    engine_lib database_lib viewmodels_lib
    Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
    Qt6::Graphs Qt6::Sql
)

# ── Platform-specific ────────────────────────────────────
if(ANDROID)
    set_target_properties(CalculatorApp PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_SOURCE_DIR}/android"
        QT_ANDROID_PACKAGE_NAME "com.calculatorsuite.app"
        QT_ANDROID_APP_NAME "Calculator Suite"
        QT_ANDROID_TARGET_SDK_VERSION 35
        QT_ANDROID_MIN_SDK_VERSION 28
        QT_ANDROID_ABIS "arm64-v8a"
    )
endif()

if(IOS)
    set_target_properties(CalculatorApp PROPERTIES
        MACOSX_BUNDLE_INFO_PLIST "${CMAKE_SOURCE_DIR}/ios/Info.plist"
        MACOSX_BUNDLE TRUE
    )
endif()
```

### 12.2 Building for Each Platform

```bash
# Desktop (Linux/Windows)
cmake -B build-desktop -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build-desktop

# Android (using Qt's bundled qt-cmake)
~/Qt/6.10.x/android_arm64_v8a/bin/qt-cmake \
    -B build-android \
    -DANDROID_ABI=arm64-v8a \
    -DANDROID_PLATFORM=android-28
cmake --build build-android

# iOS (using Qt's iOS qt-cmake)
~/Qt/6.10.x/ios/bin/qt-cmake -B build-ios -G Xcode
open build-ios/CalculatorApp.xcodeproj
```

---

# 13. Implementation Milestones

## Phase 1: Foundation (Week 1-2)

| Milestone                      | Deliverable                                                  |
|-------------------------------|--------------------------------------------------------------|
| M1.1 Project scaffold       | CMake project, directory structure, main.cpp loads QML engine |
| M1.2 Lexer + Token            | `Lexer` passes all tokenization unit tests                    |
| M1.3 Shunting-Yard Converter   | Infix → RPN conversion with precedence                    |
| M1.4 AST Node Hierarchy       | NumberNode, BinaryOpNode, VariableNode, FunctionNode         |
| M1.5 Basic Evaluation          | `evaluate()` for arithmetic + trig — all unit tests pass     |
| M1.6 AppInfo singleton       | QML singleton for platform detection, dp scaling factor       |

## Phase 2: ViewModel Bridge (Week 3)

| Milestone                      | Deliverable                                                  |
|-------------------------------|--------------------------------------------------------------|
| M2.1 CalculatorViewModel      | Q_PROPERTY + Q_INVOKABLE → QML binding, z integration test  |
| M2.2 CalcPanel.qml             | ExpressionInput, ResultDisplay, button grid with bindings    |
| M2.3 AppWindow + TabBar      | SwipeView navigation, theme initialization                   |
| M2.4 Result formatting        | ComplexLabel component for pretty-print                      |

## Phase 3: Advanced Expressions (Week 4-5)

| Milestone                      | Deliverable                                                  |
|-------------------------------|--------------------------------------------------------------|
| M3.1 Piecewise parsing         | Lexer + Parser handle piecewise syntax                      |
| M3.2 Piecewise evaluation    | PiecewiseNode evaluates branches; NaN for undefined           |
| M3.3 Degree/Radian handling  | Parser context-aware; sin(90) in deg mode → 1.0            |
| M3.4 Complex number support   | AST evaluation returns std::complex<double> everywhere     |

## Phase 4: Solver Engine (Week 5-6)

| Milestone                      | Deliverable                                                  |
|-------------------------------|--------------------------------------------------------------|
| M4.1 Quadratic solver          | Analytical solver with complex roots, numerically stable    |
| M4.2 Brent-Dekker finder      | Bracketed root finding, guaranteed convergence              |
| M4.3 Equation parser          | Transforms `5x^2 + 3x + 3 = 0` into f(x) remainder         |
| M4.4 SolverPanel.qml          | Equation input + solution display with ComplexLabel         |

## Phase 5: Graphing Engine (Week 7-9)

| Milestone                      | Deliverable                                                  |
|-------------------------------|--------------------------------------------------------------|
| M5.1 Qt Graphs integration   | GraphsView + LineSeries + ValueAxis, one function plotted   |
| M5.2 GraphViewModel          | Manages function list, triggers C++ sampling → QML series    |
| M5.3 Multi-function overlay   | Repeater of LineSeries, distinct colors per function         |
| M5.4 Multi-touch interaction | PinchHandler zoom + DragHandler pan + WheelHandler zoom     |
| M5.5 Adaptive sampling        | GraphSampler detects discontinuities, refines near features  |
| M5.6 Hover tooltip           | MouseArea pixelToCoord → formatted (x, y) tooltip           |
| M5.7 Intercept markers       | ScatterSeries overlay at roots + intercepts                  |
| M5.8 GraphPanel.qml          | Full graph panel: toolbar, legend, function list             |

## Phase 6: Database & History (Week 10)

| Milestone                      | Deliverable                                                  |
|-------------------------------|--------------------------------------------------------------|
| M6.1 Database schema          | SQLite init, tables created                                  |
| M6.2 DatabaseManager         | Full history CRUD + settings storage                         |
| M6.3 HistoryViewModel        | QAbstractListModel backed by DB queries                       |
| M6.4 HistoryPanel.qml        | ListView with expression/result delegates, search filter    |
| M6.5 Auto-save on calculate   | Every calculation logs to history automatically              |

## Phase 7: UI Polish & Theme (Week 10-11)

| Milestone                      | Deliverable                                                  |
|-------------------------------|--------------------------------------------------------------|
| M7.1 Dark QML Theme           | Theme.qml with full color palette and font tokens             |
| M7.2 CalcButton component     | Styled QML button with hover/press states                    |
| M7.3 ExpressionInput syntax   | Basic syntax colorization in TextField                       |
| M7.4 Solver pretty-print        | ComplexLabel with proper "a + bi" formatting                 |
| M7.5 Background + transitions | Panel backgrounds, border radii, smooth tab transitions       |

## Phase 8: Arabic / RTL (Week 12)

| Milestone                      | Deliverable                                                  |
|-------------------------------|--------------------------------------------------------------|
| M8.1 Qt translation files       | calculator_ar.ts fully translated, QTranslator loads on switch  |
| M8.2 RTL toggle button        | Switches QGuiApplication layout direction                   |
| M8.3 RTL graph panel          | Mirrored GraphsView, axes, legend, tooltip positions           |
| M8.4 RTL CalculatorPanel      | LayoutMirror for GridLayout, calc button ordering flip        |
| M8.5 All QML strings          | qsTr() wrapping, verified Arabic rendering                    |

## Phase 9: Mobile Adaptation (Week 13)

| Milestone                      | Deliverable                                                  |
|-------------------------------|--------------------------------------------------------------|
| M9.1 Android build            | CMake compiles for arm64-v8a, APK generated                 |
| M9.2 iOS build               | Xcode project, simulator run                                |
| M9.3 Mobile CalculatorPanel   | File selector overrides: 4-column grid, larger buttons      |
| M9.4 Mobile GraphPanel       | Higher dp touch targets, pinch-zoom tuned for mobile          |
| M9.5 Touch input audit        | All gestures work on touch — no dead zones                  |

## Phase 10: Testing & Release (Week 14-15)

| Milestone                      | Deliverable                                                  |
|-------------------------------|--------------------------------------------------------------|
| M10.1 Unit tests              | All engine modules ≥90% branch coverage                     |
| M10.2 Integration tests       | Full pipeline: QML button press → C++ eval → result display   |
| M10.3 Performance benchmarks  | 1000-point plot render <16ms, evaluate <1µs                 |
| M10.4 Memory profiling        | No leaks across parse/eval/plot cycles                       |
| M10.5 Packaging               | AppImage (Linux), NSIS (Windows), APK (Android), IPA (iOS) |

---

# Appendix A: Key C++ → QML Type Registration

```cpp
// main.cpp
#include <QtQuick>
#include <QQmlApplicationEngine>

#include "viewmodels/CalculatorViewModel.h"
#include "viewmodels/GraphViewModel.h"
#include "viewmodels/HistoryViewModel.h"
#include "viewmodels/AppInfo.h"

int main(int argc, char* argv[]) {
    QApplication app(argc, argv);
    app.setApplicationName("Calculator Suite");

    // Register ViewModels
    qmlRegisterType<CalculatorViewModel>("Calculator", 1, 0, "CalculatorViewModel");
    qmlRegisterType<GraphViewModel>("Calculator", 1, 0, "GraphViewModel");
    qmlRegisterType<HistoryViewModel>("Calculator", 1, 0, "HistoryViewModel");

    // Register singleton for cross-platform detection
    AppInfo* info = new AppInfo(&app);
    qmlRegisterSingletonInstance("Calculator", 1, 0, "AppInfo", info);

    // Load main QML
    QQmlApplicationEngine engine;
    engine.loadFromModule("Calculator", "main");

    return app.exec();
}
```

# Appendix B: Performance Targets

| Operation                          | Target        | Method                                      |
|-----------------------------------|---------------|---------------------------------------------|
| Expression parse + evaluate        | < 10 µs       | std::chrono::high_resolution_clock          |
| 1000-point function sample         | < 5 ms        | QElapsedTimer                               |
| Qt Graphs replot (1 func, 1000pts)| < 16 ms (60fps)| Frame timing via Qt Quick profiler          |
| DB history insert                  | < 1 ms        | QSqlQuery::exec timing                      |
| Full UI RTL reflow                 | < 50 ms       | After QGuiApplication::setLayoutDirection   |
| Screen rotation/relayout           | < 16 ms       | QML layout pass + Qt Profiler              |

# Appendix C: Color Palette (Distinct, Dark-Theme Optimized)

```qml
property var graphPalette: [
    "#4AD9D9",  // cyan
    "#FF6B6B",  // coral
    "#FFD93D",  // amber
    "#6BCB77",  // green
    "#9B59B6",  // purple
    "#F39C12",  // orange
    "#3498DB",  // blue
    "#E74C3C",  // red
]
```

---

*Document generated: July 2026 — Updated for QML-First Cross-Platform Architecture (v2.0)*