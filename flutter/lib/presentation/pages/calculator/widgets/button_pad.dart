import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../bloc/calculator/calculator_bloc.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../common/squircle_button.dart';
import '../../../theme/apple_colors.dart';

// ═════════════════════════════════════════════════════════════════════════════
// ButtonPad
// ═════════════════════════════════════════════════════════════════════════════

/// The calculator button grid laid out in the classic Apple Calculator
/// 4-column arrangement using [SquircleButton] widgets.
///
/// ## Layout
///
/// ```text
/// ┌──────┬──────┬──────┬──────┐
/// │ AC   │  ±   │  %   │  ÷   │  ← system / operator
/// ├──────┼──────┼──────┼──────┤
/// │  7   │  8   │  9   │  ×   │
/// ├──────┼──────┼──────┼──────┤
/// │  4   │  5   │  6   │  −   │  ← digits (dark gray)
/// ├──────┼──────┼──────┼──────┤
/// │  1   │  2   │  3   │  +   │
/// ├──────┼──────┼──────┼──────┤
/// │  0   (wide) │  .   │  =   │  ← equals (orange)
/// └──────┴──────┴──────┴──────┘
/// ```
///
/// Colouring follows Apple HIG:
///   - **Dark gray** (`#505054`) — digits 0–9, decimal point
///   - **Light gray** (`#3A3A3C`) — system controls (AC, ±, %)
///   - **Orange** (`#FF9F0A`) — operator buttons (÷, ×, −, +)
///   - **Bright orange** — equals button
class ButtonPad extends StatelessWidget {
  const ButtonPad({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalculatorBloc, CalculatorState>(
      builder: (context, state) {
        final expression = _extractExpression(state);
        final hasExpression = expression.isNotEmpty;
        final hasResult = state is CalculatorSuccess;
        final showClear = hasExpression || hasResult;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Row 1: AC, ±, %, ÷ ──────────────────────
              _ButtonRow(children: [
                _systemButton(
                  context,
                  label: showClear ? 'C' : 'AC',
                  onTap: () => _onClear(context, showClear),
                ),
                _systemButton(
                  context,
                  label: '±',
                  onTap: () => _onToggleSign(context, expression),
                ),
                _systemButton(
                  context,
                  label: '%',
                  onTap: () => _onAppend(context, expression, '%'),
                ),
                _operatorButton(
                  context,
                  label: '÷',
                  operator: '/',
                  onTap: () => _onAppend(context, expression, '/'),
                ),
              ],),

              // ── Row 2: 7, 8, 9, × ────────────────────────
              _ButtonRow(children: [
                _digitButton(context, '7', expression),
                _digitButton(context, '8', expression),
                _digitButton(context, '9', expression),
                _operatorButton(context,
                    label: '×',
                    operator: '*',
                    onTap: () => _onAppend(context, expression, '*'),),
              ],),

              // ── Row 3: 4, 5, 6, − ────────────────────────
              _ButtonRow(children: [
                _digitButton(context, '4', expression),
                _digitButton(context, '5', expression),
                _digitButton(context, '6', expression),
                _operatorButton(context,
                    label: '−',
                    operator: '-',
                    onTap: () => _onAppend(context, expression, '-'),),
              ],),

              // ── Row 4: 1, 2, 3, + ────────────────────────
              _ButtonRow(children: [
                _digitButton(context, '1', expression),
                _digitButton(context, '2', expression),
                _digitButton(context, '3', expression),
                _operatorButton(context,
                    label: '+',
                    operator: '+',
                    onTap: () => _onAppend(context, expression, '+'),),
              ],),

              // ── Row 5: 0 (wide), ., = ────────────────────
              _ButtonRow(children: [
                _wideDigitButton(context, '0', expression),
                _digitButton(context, '.', expression),
                _equalsButton(context, expression),
              ],),
            ],
          ),
        );
      },
    );
  }

  // ── Expression helpers ────────────────────────────

  String _extractExpression(CalculatorState state) => switch (state) {
        CalculatorEditing(:final expression) => expression,
        CalculatorLoading(:final expression) => expression,
        CalculatorSuccess(:final expression) => expression,
        CalculatorError(:final expression) => expression,
        _ => '',
      };

  // ── Button builders ───────────────────────────────

  Widget _digitButton(BuildContext context, String digit, String currentExpr) {
    return SquircleButton(
      label: digit,
      color: AppleColors.buttonGray,
      onPressed: () => _onDigit(context, digit, currentExpr),
    );
  }

  Widget _wideDigitButton(
      BuildContext context, String digit, String currentExpr,) {
    // 2× width + gap compensation for the wide zero button.
    return Expanded(
      flex: 2,
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: SizedBox(
          width: double.infinity,
          child: SquircleButton(
            label: digit,
            color: AppleColors.buttonGray,
            onPressed: () => _onDigit(context, digit, currentExpr),
          ),
        ),
      ),
    );
  }

  Widget _systemButton(
    BuildContext context, {
    required String label,
    required VoidCallback onTap,
  }) {
    return SquircleButton(
      label: label,
      color: AppleColors.buttonGrayAlt,
      textColor: AppleColors.textPrimary,
      onPressed: onTap,
    );
  }

  Widget _operatorButton(
    BuildContext context, {
    required String label,
    required String operator,
    required VoidCallback onTap,
  }) {
    return SquircleButton(
      label: label,
      color: AppleColors.buttonOrange,
      textColor: AppleColors.textPrimary,
      onPressed: onTap,
    );
  }

  Widget _equalsButton(BuildContext context, String currentExpr) {
    return SquircleButton(
      label: '=',
      color: AppleColors.buttonOrange,
      textColor: AppleColors.textPrimary,
      onPressed:
          currentExpr.isEmpty ? null : () => _onEvaluate(context, currentExpr),
    );
  }

  // ── Gesture handlers ─────────────────────────────

  void _onDigit(BuildContext context, String digit, String currentExpr) {
    final newExpr = currentExpr + digit;
    context.read<CalculatorBloc>().add(ExpressionUpdated(newExpr));
  }

  void _onAppend(BuildContext context, String currentExpr, String operator) {
    // Don't append operators to empty expression.
    if (currentExpr.isEmpty) {
      AppHaptics.warning();
      return;
    }
    final newExpr = currentExpr + operator;
    context.read<CalculatorBloc>().add(ExpressionUpdated(newExpr));
  }

  void _onClear(BuildContext context, bool showClear) {
    if (showClear) {
      // C → clear current expression.
      context.read<CalculatorBloc>().add(const ExpressionUpdated(''));
    } else {
      // AC → reset everything.
      context.read<CalculatorBloc>().add(const Clear());
    }
  }

  void _onToggleSign(BuildContext context, String currentExpr) {
    if (currentExpr.isEmpty) return;
    // Wrap in parentheses and negate, or strip leading '-'.
    if (currentExpr.startsWith('-')) {
      final newExpr = currentExpr.substring(1);
      context.read<CalculatorBloc>().add(ExpressionUpdated(newExpr));
    } else {
      final newExpr = '(-$currentExpr)';
      context.read<CalculatorBloc>().add(ExpressionUpdated(newExpr));
    }
  }

  void _onEvaluate(BuildContext context, String currentExpr) {
    context.read<CalculatorBloc>().add(Evaluate(currentExpr));
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// _ButtonRow
// ═════════════════════════════════════════════════════════════════════════════

/// A single row of equally-spaced buttons in the calculator pad.
class _ButtonRow extends StatelessWidget {
  final List<Widget> children;
  const _ButtonRow({required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: children
            .map((child) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(4.w),
                    child: child,
                  ),
                ),)
            .toList(),
      ),
    );
  }
}
