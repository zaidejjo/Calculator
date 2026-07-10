import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../bloc/calculator/calculator_bloc.dart';
import '../../../theme/apple_colors.dart';
import '../../../theme/apple_text_styles.dart';

// ═════════════════════════════════════════════════════════════════════════════
// ResultDisplay
// ═════════════════════════════════════════════════════════════════════════════

/// A reactive display that shows the evaluated result in large SF Pro
/// Display bold typography, mirroring the Apple Calculator app.
///
/// ## Behaviour by state
///
/// | State              | Display                           |
/// |--------------------|-----------------------------------|
/// | [CalculatorInitial] | `0`                              |
/// | [CalculatorEditing] | `=` + previous result or empty   |
/// | [CalculatorLoading] | shimmer / pulsing placeholder     |
/// | [CalculatorSuccess] | formatted result string           |
/// | [CalculatorError]   | error message in red              |
///
/// The display automatically scrolls horizontally when the result
/// overflows, with a fade-to-transparent gradient at the trailing edge.
class ResultDisplay extends StatelessWidget {
  const ResultDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalculatorBloc, CalculatorState>(
      builder: (context, state) {
        return switch (state) {
          CalculatorInitial() => _buildResult('0', isPlaceholder: true),
          CalculatorEditing e => _buildEditingResult(e),
          CalculatorLoading _ => _buildLoading(),
          CalculatorSuccess s => _buildSuccessResult(s),
          CalculatorError e => _buildErrorResult(e),
        };
      },
    );
  }

  // ── Editing state ────────────────────────────────

  Widget _buildEditingResult(CalculatorEditing state) {
    // Show the previous result (if any) dimmed, or a placeholder "0".
    return _buildResult('0', isPlaceholder: true);
  }

  // ── Loading shimmer ──────────────────────────────

  Widget _buildLoading() {
    return Container(
      height: 56.h,
      alignment: Alignment.centerRight,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        width: 120.w,
        height: 32.h,
        decoration: BoxDecoration(
          color: AppleColors.surface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.all(Radius.circular(6.r)),
        ),
      ),
    );
  }

  // ── Success result ───────────────────────────────

  Widget _buildSuccessResult(CalculatorSuccess state) {
    final resultText = state.result;

    // Determine colour based on result quality.
    final color = state.rawResult.isNaN
        ? AppleColors.accentRed
        : !state.rawResult.isFinite
            ? AppleColors.accentYellow
            : AppleColors.textResult;

    return _buildResult(resultText, color: color);
  }

  // ── Error result ─────────────────────────────────

  Widget _buildErrorResult(CalculatorError state) {
    return _buildResult(
      state.failure.message,
      color: AppleColors.accentRed,
      fontSize: 18.sp,
    );
  }

  // ── Shared render ────────────────────────────────

  Widget _buildResult(
    String text, {
    Color? color,
    bool isPlaceholder = false,
    double? fontSize,
  }) {
    final effectiveColor = color ??
        (isPlaceholder ? AppleColors.textSecondary : AppleColors.textResult);
    final effectiveSize = fontSize ?? 40.sp;

    return Container(
      height: 64.h,
      alignment: Alignment.centerRight,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
      child: ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          colors: [
            effectiveColor,
            effectiveColor.withValues(alpha: 0.0),
          ],
          stops: const [0.88, 1.0],
        ).createShader(bounds),
        blendMode: BlendMode.srcATop,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          physics: const BouncingScrollPhysics(),
          child: Text(
            text,
            style: AppleTextStyles.resultDisplay().copyWith(
              fontSize: effectiveSize,
              color: effectiveColor,
              fontWeight: isPlaceholder ? FontWeight.w400 : FontWeight.w700,
              letterSpacing: isPlaceholder ? 0 : -0.5,
            ),
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.visible,
          ),
        ),
      ),
    );
  }
}
