import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/haptics/app_haptics.dart';
import '../theme/apple_colors.dart';
import '../theme/apple_text_styles.dart';

// ═════════════════════════════════════════════════════════════════════════════
// SquircleButton
// ═════════════════════════════════════════════════════════════════════════════

class SquircleButton extends StatefulWidget {
  final String label;
  final Widget? child;
  final VoidCallback? onPressed;
  final Color color;
  final Color? textColor;
  final SquircleButtonSize size;
  final bool bordered;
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
    final borderRadius = widget.size.borderRadius.r;
    final fontSize = widget.size.fontSize.sp;

    return Semantics(
      label: widget.semanticLabel ?? widget.label,
      button: true,
      enabled: !isDisabled,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // ✅ استخدم 85% من المساحة المتاحة عشان يكون فيه مسافات
          final availableWidth = constraints.maxWidth;
          final buttonSize = availableWidth * 0.85; // 85% من المساحة
          
          return GestureDetector(
            onTapDown: isDisabled ? null : (_) => _onTapDown(),
            onTapUp: isDisabled ? null : (_) => _onTapUp(),
            onTapCancel: () => _onTapCancel(),
            onTap: widget.onPressed,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 80),
                width: buttonSize,
                height: buttonSize,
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
                            fontSize: fontSize * 0.8, // ✅ صغر الخط بنسبة 80%
                            color: widget.textColor ?? AppleColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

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

  Color _effectiveColor(bool isDisabled) {
    if (isDisabled) return widget.color.withValues(alpha: 0.3);
    return widget.color;
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// Size Presets
// ═════════════════════════════════════════════════════════════════════════════

enum SquircleButtonSize {
  small(32, 12, 12),
  standard(44, 16, 16),
  wide(44, 16, 16);

  final double dimension;
  final double borderRadius;
  final double fontSize;

  const SquircleButtonSize(this.dimension, this.borderRadius, this.fontSize);
}
