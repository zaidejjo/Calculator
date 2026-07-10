import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../bloc/calculator/calculator_bloc.dart';
import '../../../../domain/models/calculation.dart';
import '../../../theme/apple_colors.dart';
import '../../../theme/apple_text_styles.dart';

// ═════════════════════════════════════════════════════════════════════════════
// ExpressionDisplay
// ═════════════════════════════════════════════════════════════════════════════

/// A reactive display that shows the current mathematical expression
/// as the user types, rendered in SF Mono monospace font.
///
/// ## Layout
/// ```text
/// ┌─────────────────────────────────────┐
/// │  placeholder / expression text   🔄│  ← scrollable row
/// │                           [Rad]    │  ← angle mode badge
/// └─────────────────────────────────────┘
/// ```
class ExpressionDisplay extends StatelessWidget {
  const ExpressionDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalculatorBloc, CalculatorState>(
      builder: (context, state) {
        final expression = _extractExpression(state);
        final angleMode = _extractAngleMode(state);
        final isEmpty = expression.isEmpty;

        return Container(
          height: 64.h,
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
          alignment: Alignment.centerRight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // ── Expression Row ──────────────────────────
              SizedBox(
                height: 28.h,
                child: ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [
                      AppleColors.textPrimary,
                      AppleColors.textPrimary.withValues(alpha: 0.0),
                    ],
                    stops: const [0.85, 1.0],
                  ).createShader(bounds),
                  blendMode: BlendMode.srcATop,
                  child: SingleChildScrollView(
                    reverse: true,
                    physics: const BouncingScrollPhysics(),
                    child: SizedBox(
                      height: 28.h,
                      child: Center(
                        child: Text(
                          isEmpty ? ' ' : expression,
                          style: AppleTextStyles.expressionInput().copyWith(
                            fontSize: 18.sp,
                            color: isEmpty
                                ? AppleColors.textTertiary
                                : AppleColors.textSecondary,
                          ),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Angle Mode Badge ────────────────────────
              SizedBox(
                height: 20.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _AngleModeBadge(angleMode: angleMode),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _extractExpression(CalculatorState state) => switch (state) {
        CalculatorEditing(:final expression) => expression,
        CalculatorLoading(:final expression) => expression,
        CalculatorSuccess(:final expression) => expression,
        CalculatorError(:final expression) => expression,
        _ => '',
      };

  AngleMode _extractAngleMode(CalculatorState state) => switch (state) {
        CalculatorEditing(:final angleMode) => angleMode,
        CalculatorLoading(:final angleMode) => angleMode,
        CalculatorSuccess(:final angleMode) => angleMode,
        CalculatorError(:final angleMode) => angleMode,
        _ => AngleMode.radians,
      };
}

// ═════════════════════════════════════════════════════════════════════════════
// AngleModeBadge
// ═════════════════════════════════════════════════════════════════════════════

/// A small capsule badge indicating the current angle mode.
class _AngleModeBadge extends StatelessWidget {
  final AngleMode angleMode;
  const _AngleModeBadge({required this.angleMode});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppleColors.surface,
        borderRadius: BorderRadius.all(Radius.circular(6.r)),
      ),
      child: Text(
        angleMode.label,
        style: AppleTextStyles.caption().copyWith(
          fontSize: 11.sp,
          color: AppleColors.textTertiary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
