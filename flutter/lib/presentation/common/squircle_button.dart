import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/haptics/app_haptics.dart';
import '../theme/apple_colors.dart';
import '../theme/apple_text_styles.dart';

// ═════════════════════════════════════════════════════════════════════════════
// SquircleButton
// ═════════════════════════════════════════════════════════════════════════════

/// An Apple-style button with continuous corner smoothing (squircle shape).
///
/// ## Apple Design System
///
/// Uses [ContinuousRectangleBorder] which produces the signature "squircle"
/// shape that smoothly transitions from flat sides to rounded corners —
/// distinct from a simple rounded rectangle (where the curvature begins
/// only at the corner).
///
/// ## Features
///   - **Responsive sizing** via `flutter_screenutil` (`.w`, `.h`, `.r`)
///   - **Haptic feedback** — [AppHaptics.lightTap()] on every press
///   - **Colour states** — dimmed/opacity overlay for pressed and disabled
///   - **Apple colour tokens** from [AppleColors]
///
/// ## Example
/// ```dart
/// SquircleButton(
///   label: '7',
///   onPressed: () => bloc.add(NumberPressed('7')),
///   color: AppleColors.buttonGray,
///   size: SquircleButtonSize.standard,
/// )
/// ```
class SquircleButton extends StatefulWidget {
  /// The text label displayed on the button.
  final String label;

  /// Optional child widget (takes precedence over [label]).
  final Widget? child;

  /// Callback invoked when the button is pressed.
  final VoidCallback? onPressed;

  /// The background colour of the button.
  final Color color;

  /// The text colour.  Defaults to [AppleColors.textPrimary] when `null`.
  final Color? textColor;

  /// The size preset.  Defaults to [SquircleButtonSize.standard].
  final SquircleButtonSize size;

  /// Whether to show a subtle border.  Defaults to `false`.
  final bool bordered;

  /// The semantic label for accessibility.
  final String? semanticLabel;

  const SquircleButton({
    super.key,
    this.label = '',
    this.child,
    required this.onPressed,
    required this.color,
    this.textColor,
    this.size = SquircleButtonSize.standard,
    this.bordered = false,
    this.semanticLabel,
  });

  @override
  State<SquircleButton> createState() => _SquircleButtonState();
}

class _SquircleButtonState extends State<SquircleButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null;
    final dimension = widget.size.dimension.w;
    final borderRadius = widget.size.borderRadius.r;
    final fontSize = widget.size.fontSize.sp;

    return Semantics(
      label: widget.semanticLabel ?? widget.label,
      button: true,
      enabled: !isDisabled,
      child: GestureDetector(
        onTapDown: isDisabled ? null : (_) => _onTapDown(),
        onTapUp: isDisabled ? null : (_) => _onTapUp(),
        onTapCancel: () => _onTapCancel(),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          width: dimension,
          height: dimension,
          decoration: ShapeDecoration(
            shape: ContinuousRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
            ),
            color: _effectiveColor(isDisabled),
          ),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 80),
            opacity: _isPressed ? 0.6 : 1.0,
            child: Center(
              child: widget.child ??
                  Text(
                    widget.label,
                    style: AppleTextStyles.buttonDigit().copyWith(
                      fontSize: fontSize,
                      color: widget.textColor ?? AppleColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Gesture handlers ───────────────────────────────

  void _onTapDown() {
    setState(() => _isPressed = true);
    AppHaptics.lightTap();
  }

  void _onTapUp() {
    setState(() => _isPressed = false);
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
  }

  // ── Colour helpers ─────────────────────────────────

  Color _effectiveColor(bool isDisabled) {
    if (isDisabled) return widget.color.withValues(alpha: 0.3);
    return widget.color;
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// Size Presets
// ═════════════════════════════════════════════════════════════════════════════

/// Predefined size configurations for [SquircleButton].
///
/// Each preset defines the button's width/height dimension, corner radius,
/// and font size — all scaled responsively via `flutter_screenutil`.
enum SquircleButtonSize {
  /// Small utility buttons (memory, parentheses, etc.).
  small(dimension: 52, borderRadius: 14, fontSize: 16),

  /// Standard digit / operator buttons.
  standard(dimension: 68, borderRadius: 18, fontSize: 24),

  /// Wide buttons (equals, clear, etc.) — width is 2× standard plus gap.
  wide(dimension: 68, borderRadius: 18, fontSize: 24);

  /// Width and height in unscaled dp.
  final double dimension;

  /// Corner radius in unscaled dp.
  final double borderRadius;

  /// Font size in unscaled sp.
  final double fontSize;

  const SquircleButtonSize({
    required this.dimension,
    required this.borderRadius,
    required this.fontSize,
  });
}
