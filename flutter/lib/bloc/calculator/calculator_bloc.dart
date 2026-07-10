import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/engine/evaluation_context.dart';
import '../../domain/engine/evaluator.dart';
import '../../domain/engine/lexer.dart';
import '../../domain/engine/parser.dart';
import '../../domain/models/calculation.dart';
import '../../domain/models/complex_result.dart';
import '../../domain/repositories/history_repository.dart';

// ═════════════════════════════════════════════════════════════════════════════
// Events
// ═════════════════════════════════════════════════════════════════════════════

/// Events that the [CalculatorBloc] can process.
sealed class CalculatorEvent extends Equatable {
  const CalculatorEvent();

  @override
  List<Object?> get props => [];
}

/// The user has modified the expression text (without pressing evaluate).
final class ExpressionUpdated extends CalculatorEvent {
  final String expression;
  const ExpressionUpdated(this.expression);

  @override
  List<Object?> get props => [expression];
}

/// The user pressed the evaluate / equals button.
final class Evaluate extends CalculatorEvent {
  final String expression;
  const Evaluate(this.expression);

  @override
  List<Object?> get props => [expression];
}

/// The user cleared the display.
final class Clear extends CalculatorEvent {
  const Clear();
}

/// The user switched angle modes (Deg ↔ Rad).
final class AngleModeChanged extends CalculatorEvent {
  final AngleMode angleMode;
  const AngleModeChanged(this.angleMode);

  @override
  List<Object?> get props => [angleMode];
}

// ═════════════════════════════════════════════════════════════════════════════
// States
// ═════════════════════════════════════════════════════════════════════════════

/// Possible states of the calculator.
sealed class CalculatorState extends Equatable {
  const CalculatorState();

  @override
  List<Object?> get props => [];
}

/// Initial idle state — no expression, no result.
final class CalculatorInitial extends CalculatorState {
  const CalculatorInitial();
}

/// An expression is being entered but has not yet been evaluated.
final class CalculatorEditing extends CalculatorState {
  final String expression;
  final AngleMode angleMode;

  const CalculatorEditing({
    this.expression = '',
    this.angleMode = AngleMode.radians,
  });

  @override
  List<Object?> get props => [expression, angleMode];
}

/// Evaluation is in progress.
final class CalculatorLoading extends CalculatorState {
  final String expression;
  final AngleMode angleMode;

  const CalculatorLoading({
    required this.expression,
    this.angleMode = AngleMode.radians,
  });

  @override
  List<Object?> get props => [expression, angleMode];
}

/// Evaluation succeeded.
final class CalculatorSuccess extends CalculatorState {
  final String expression;
  final String result;
  final ComplexResult rawResult;
  final AngleMode angleMode;

  const CalculatorSuccess({
    required this.expression,
    required this.result,
    required this.rawResult,
    this.angleMode = AngleMode.radians,
  });

  @override
  List<Object?> get props => [expression, result, rawResult, angleMode];
}

/// Evaluation failed or produced an invalid result.
final class CalculatorError extends CalculatorState {
  final String expression;
  final Failure failure;
  final AngleMode angleMode;

  const CalculatorError({
    required this.expression,
    required this.failure,
    this.angleMode = AngleMode.radians,
  });

  @override
  List<Object?> get props => [expression, failure, angleMode];
}

// ═════════════════════════════════════════════════════════════════════════════
// BLoC
// ═════════════════════════════════════════════════════════════════════════════

/// Manages the calculator's input, evaluation pipeline, and persistence.
///
/// ## Pipeline
///
/// ```
/// Expression string
///   → Lexer.tokenize()  → List<Token>
///   → Parser.parse()    → AstNode
///   → Evaluator.evaluate() → ComplexResult
///   → HistoryRepository.insertCalculation() (on success)
/// ```
///
/// Every failure is caught and surfaced as a [CalculatorError] state with a
/// safe [Failure] object — the UI never sees raw exceptions.
class CalculatorBloc extends Bloc<CalculatorEvent, CalculatorState> {
  final HistoryRepository _historyRepository;
  final Evaluator _evaluator;

  CalculatorBloc({
    required HistoryRepository historyRepository,
    Evaluator? evaluator,
  })  : _historyRepository = historyRepository,
        _evaluator = evaluator ?? const Evaluator(),
        super(const CalculatorInitial()) {
    on<ExpressionUpdated>(_onExpressionUpdated);
    on<Evaluate>(_onEvaluate);
    on<Clear>(_onClear);
    on<AngleModeChanged>(_onAngleModeChanged);
  }

  // ── Expression Updated ─────────────────────────────

  Future<void> _onExpressionUpdated(
    ExpressionUpdated event,
    Emitter<CalculatorState> emit,
  ) async {
    final expression = event.expression;
    final angleMode = _currentAngleMode();
    if (expression.isEmpty) {
      emit(const CalculatorInitial());
    } else {
      emit(CalculatorEditing(
        expression: expression,
        angleMode: angleMode,
      ));
    }
  }

  // ── Evaluate ───────────────────────────────────────

  Future<void> _onEvaluate(
    Evaluate event,
    Emitter<CalculatorState> emit,
  ) async {
    final angleMode = _currentAngleMode();
    final expression = event.expression.trim();

    if (expression.isEmpty) {
      emit(CalculatorEditing(
        expression: expression,
        angleMode: angleMode,
      ));
      return;
    }

    emit(CalculatorLoading(expression: expression, angleMode: angleMode));

    try {
      // 1. Lex
      final tokens = Lexer(expression).tokenize();

      // 2. Parse
      final parser = Parser(tokens);
      final ast = parser.parse();

      // 3. Evaluate
      final context = EvaluationContext(angleMode: angleMode);
      final result = _evaluator.withContext(context).evaluate(ast);

      // 4. Check for NaN / Infinity
      if (result.isNaN || !result.isFinite) {
        emit(CalculatorError(
          expression: expression,
          failure: EvaluationFailure(expression, detail: result.displayValue),
          angleMode: angleMode,
        ));
        return;
      }

      final displayValue = result.displayValue;

      // 5. Persist (fire-and-forget — never fails the UI)
      _persistCalculation(expression, displayValue);

      emit(CalculatorSuccess(
        expression: expression,
        result: displayValue,
        rawResult: result,
        angleMode: angleMode,
      ));
    } on LexerException catch (e) {
      emit(CalculatorError(
        expression: expression,
        failure: ParseFailure(expression, detail: e.message),
        angleMode: angleMode,
      ));
    } on ParseException catch (e) {
      emit(CalculatorError(
        expression: expression,
        failure: ParseFailure(expression, detail: e.message),
        angleMode: angleMode,
      ));
    } on EvaluationException catch (e) {
      emit(CalculatorError(
        expression: expression,
        failure: EvaluationFailure(expression, detail: e.message),
        angleMode: angleMode,
      ));
    } catch (e) {
      emit(CalculatorError(
        expression: expression,
        failure: UnknownFailure('Unexpected error: $e'),
        angleMode: angleMode,
      ));
    }
  }

  // ── Clear ──────────────────────────────────────────

  Future<void> _onClear(
    Clear event,
    Emitter<CalculatorState> emit,
  ) async {
    emit(const CalculatorInitial());
  }

  // ── Angle Mode Change ──────────────────────────────

  Future<void> _onAngleModeChanged(
    AngleModeChanged event,
    Emitter<CalculatorState> emit,
  ) async {
    final expression = _currentExpression();
    if (expression.isEmpty) {
      emit(const CalculatorInitial());
    } else {
      emit(CalculatorEditing(
        expression: expression,
        angleMode: event.angleMode,
      ));
    }
  }

  // ── Helpers ────────────────────────────────────────

  AngleMode _currentAngleMode() {
    return switch (state) {
      CalculatorEditing(:final angleMode) => angleMode,
      CalculatorLoading(:final angleMode) => angleMode,
      CalculatorSuccess(:final angleMode) => angleMode,
      CalculatorError(:final angleMode) => angleMode,
      _ => AngleMode.radians,
    };
  }

  String _currentExpression() {
    return switch (state) {
      CalculatorEditing(:final expression) => expression,
      CalculatorLoading(:final expression) => expression,
      CalculatorSuccess(:final expression) => expression,
      CalculatorError(:final expression) => expression,
      _ => '',
    };
  }

  /// Persists a calculation to the history.  Failures are silently logged
  /// — they must never crash or alter the UI state.
  void _persistCalculation(String expression, String result) {
    // Fire-and-forget: no await, no error propagation to UI.
    unawaited(
      _historyRepository.insertCalculation(expression, result).catchError(
            // ignore: avoid_print
            (Object e) => print('HistoryRepository insert failed: $e'),
          ),
    );
  }
}

/// A helper to suppress the `unawaited_futures` lint.
// ignore: unused_element
void unawaited(Future<void> future) {
  // ignore: discarded_futures
  future;
}
