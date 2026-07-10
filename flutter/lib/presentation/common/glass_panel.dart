import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/apple_colors.dart';

// ═════════════════════════════════════════════════════════════════════════════
// GlassPanel
// ═════════════════════════════════════════════════════════════════════════════

/// An ultra-premium frosted glass panel using Apple-style glassmorphism.
///
/// ## Visual Structure
///
/// ```text
/// ┌─ BackdropFilter (sigma = 20) ──────────────────┐
/// │  ┌─ Container (glass background) ────────────┐  │
/// │  │  ┌─ Border (subtle shine) ──────────────┐ │  │
/// │  │  │                                        │ │  │
/// │  │  │           child content                │ │  │
/// │  │  │                                        │ │  │
/// │  │  └────────────────────────────────────────┘ │  │
/// │  └─────────────────────────────────────────────┘  │
/// └───────────────────────────────────────────────────┘
/// ```
///
/// The three layers create the signature Apple frosted-glass effect:
///
/// 1. **[BackdropFilter]** — blurs everything behind the panel by
///    20 sigma, creating the "frosted" translucency.
/// 2. **[Container] background** — a semi-transparent white fill
///    ([AppleColors.glassBackground]) that gives the glass its tint.
/// 3. **[Container] border** — a subtle white stroke
///    ([AppleColors.glassBorder]) that simulates a light-catching rim.
///
/// ## Usage
/// ```dart
/// GlassPanel(
///   margin: EdgeInsets.all(8.w),
///   padding: EdgeInsets.all(16.w),
///   borderRadius: BorderRadius.circular(20.r),
///   child: Text('Frosted content', style: AppleTextStyles.body()),
/// )
/// ```
class GlassPanel extends StatelessWidget {
  /// The content to display inside the glass panel.
  final Widget child;

  /// Outer margin.  Defaults to `EdgeInsets.zero`.
  final EdgeInsetsGeometry? margin;

  /// Inner padding.  Defaults to `EdgeInsets.all(16)`.
  final EdgeInsetsGeometry? padding;

  /// Corner radius for the squircle / rounded rect.
  /// Defaults to `BorderRadius.all(Radius.circular(20))`.
  final BorderRadiusGeometry? borderRadius;

  /// The blur sigma for the [BackdropFilter].  Defaults to `20.0`.
  final double blurSigma;

  /// The background colour tint.  Defaults to [AppleColors.glassBackground].
  final Color? backgroundColor;

  /// The border colour.  Defaults to [AppleColors.glassBorder].
  final Color? borderColor;

  /// The border width.  Defaults to `1.0`.
  final double borderWidth;

  /// Custom clip shape.  Defaults to a rounded rectangle using [borderRadius].
  final ShapeBorder? shape;

  /// Alignment of the child within the panel.  Defaults to [Alignment.center].
  final AlignmentGeometry? alignment;

  const GlassPanel({
    super.key,
    required this.child,
    this.margin,
    this.padding,
    this.borderRadius,
    this.blurSigma = 20.0,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.shape,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveShape = shape ??
        ContinuousRectangleBorder(
          borderRadius:
              borderRadius ?? const BorderRadius.all(Radius.circular(20)),
        );

    final effectiveBg = backgroundColor ?? AppleColors.glassBackground;
    final effectiveBorder = borderColor ?? AppleColors.glassBorder;

    return Container(
      margin: margin ?? EdgeInsets.zero,
      child: ClipPath(
        clipper: _ShapeClipper(shape: effectiveShape),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: blurSigma,
            sigmaY: blurSigma,
          ),
          child: Container(
            alignment: alignment ?? Alignment.center,
            padding: padding ?? const EdgeInsets.all(16),
            decoration: ShapeDecoration(
              shape: effectiveShape,
              color: effectiveBg,
              shadows: const [
                // Soft inner shadow that enhances the glass illusion.
                BoxShadow(
                  color: Color(0x08000000),
                  blurRadius: 40,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            foregroundDecoration: ShapeDecoration(
              shape: effectiveShape,
              color: Colors.transparent,
              shadows: [
                // Subtle inner border for the light-catching rim.
                BoxShadow(
                  color: effectiveBorder,
                  spreadRadius: -borderWidth,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// ShapeClipper
// ═════════════════════════════════════════════════════════════════════════════

/// A [CustomClipper] that clips to a [ShapeBorder].
///
/// This ensures the [BackdropFilter] is clipped to the same shape as the
/// glass panel's container, preventing the blur from leaking outside the
/// rounded corners.
class _ShapeClipper extends CustomClipper<Path> {
  final ShapeBorder shape;

  const _ShapeClipper({required this.shape});

  @override
  Path getClip(Size size) => shape.getOuterPath(
        Offset.zero & size,
        textDirection: TextDirection.ltr,
      );

  @override
  bool shouldReclip(_ShapeClipper oldClipper) => oldClipper.shape != shape;
}
