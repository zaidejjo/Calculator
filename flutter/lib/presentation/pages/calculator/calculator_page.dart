import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../bloc/calculator/calculator_bloc.dart';
import '../../../bloc/history/history_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/haptics/app_haptics.dart';
import '../../../domain/models/calculation.dart';
import '../../theme/apple_colors.dart';
import '../../theme/apple_text_styles.dart';
import 'widgets/button_pad.dart';
import 'widgets/expression_display.dart';
import 'widgets/history_panel.dart';
import 'widgets/result_display.dart';

// ═════════════════════════════════════════════════════════════════════════════
// CalculatorPage
// ═════════════════════════════════════════════════════════════════════════════

/// The primary calculator screen that integrates the expression display,
/// result display, button pad, and history panel into a unified,
/// responsive layout.
///
/// ## Layout (portrait)
///
/// ```text
/// ┌─────────────────────────────────────┐
/// │  ⌂  status bar area                │
/// ├─────────────────────────────────────┤
/// │  expression display      [Rad] 🔄  │  ← ExpressionDisplay
/// ├─────────────────────────────────────┤
/// │  result display         = 42       │  ← ResultDisplay
/// │                                     │
/// │                                     │  ← (flexible spacing)
/// │                                     │
/// │  ┌────┬────┬────┬────┐             │
/// │  │ AC │ ±  │ %  │ ÷  │             │
/// │  ├────┼────┼────┼────┤             │
/// │  │ 7  │ 8  │ 9  │ ×  │             │  ← ButtonPad
/// │  ├────┼────┼────┼────┤             │
/// │  │ 4  │ 5  │ 6  │ -  │             │
/// │  ├────┼────┼────┼────┤             │
/// │  │ 1  │ 2  │ 3  │ +  │             │
/// │  ├────┼────┼────┼────┤             │
/// │  │ 0   (wide) │ .  │ = │           │
/// │  └────┴────┴────┴────┘             │
/// └─────────────────────────────────────┘
/// ```
///
/// On tapping the history button (list icon in top-left), the
/// [HistoryPanel] slides up as a frosted-glass bottom sheet overlay.
class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  @override
  void initState() {
    super.initState();
    // Subscribe to history stream on page initialisation.
    context.read<HistoryBloc>().add(const SubscribeToHistory());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppleColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ──────────────────────────────────
            _buildTopBar(),

            // ── Expression & Result Displays ─────────────
            const ExpressionDisplay(),
            const ResultDisplay(),

            // ── Flexible spacer pushes buttons to bottom ─
            const Spacer(),

            // ── Button Pad ───────────────────────────────
            const ButtonPad(),
          ],
        ),
      ),
    );
  }

  // ── Top Bar ──────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      child: Row(
        children: [
          // History toggle
          _TopBarButton(
            icon: Icons.format_list_bulleted,
            onPressed: _showHistory,
          ),

          const Spacer(),

          // Angle mode toggle
          BlocBuilder<CalculatorBloc, CalculatorState>(
            builder: (context, state) {
              final angleMode = _extractAngleMode(state);
              return _TopBarButton(
                label: angleMode.label,
                onPressed: () => _toggleAngleMode(context, angleMode),
              );
            },
          ),

          SizedBox(width: 4.w),

          // App name / version
          Text(
            AppConstants.appName,
            style: AppleTextStyles.caption().copyWith(
              color: AppleColors.textTertiary,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  // ── Show History Panel ───────────────────────────

  void _showHistory() {
    AppHaptics.lightTap();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: AppleColors.background.withValues(alpha: 0.6),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.3,
        maxChildSize: 0.85,
        expand: false,
        builder: (_, scrollController) => HistoryPanel(
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  // ── Angle Mode Toggle ───────────────────────────

  void _toggleAngleMode(BuildContext context, AngleMode current) {
    AppHaptics.selection();
    final next = current.toggle;
    context.read<CalculatorBloc>().add(AngleModeChanged(next));
  }

  AngleMode _extractAngleMode(CalculatorState state) => switch (state) {
        CalculatorEditing(:final angleMode) => angleMode,
        CalculatorLoading(:final angleMode) => angleMode,
        CalculatorSuccess(:final angleMode) => angleMode,
        CalculatorError(:final angleMode) => angleMode,
        _ => AngleMode.radians,
      };
}

// ═════════════════════════════════════════════════════════════════════════════
// _TopBarButton
// ═════════════════════════════════════════════════════════════════════════════

/// A small icon / label button used in the top bar.
class _TopBarButton extends StatelessWidget {
  final IconData? icon;
  final String? label;
  final VoidCallback onPressed;

  const _TopBarButton({
    this.icon,
    this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppleColors.surface,
          borderRadius: BorderRadius.all(Radius.circular(8.r)),
        ),
        child: icon != null
            ? Icon(icon, color: AppleColors.textSecondary, size: 18.r)
            : Text(
                label ?? '',
                style: AppleTextStyles.caption().copyWith(
                  color: AppleColors.accent,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
