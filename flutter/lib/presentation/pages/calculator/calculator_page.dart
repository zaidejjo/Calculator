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

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  @override
  void initState() {
    super.initState();
    context.read<HistoryBloc>().add(const SubscribeToHistory());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppleColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            
            // ✅ خذ 20% من المساحة للـ Display
            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: const [
                  ExpressionDisplay(),
                  ResultDisplay(),
                ],
              ),
            ),
            
            // ✅ خذ 80% من المساحة للأزرار
            Expanded(
              flex: 8,
              child: const ButtonPad(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      child: Row(
        children: [
          _TopBarButton(
            icon: Icons.format_list_bulleted,
            onPressed: _showHistory,
          ),
          const Spacer(),
          BlocBuilder<CalculatorBloc, CalculatorState>(
            builder: (context, state) {
              AngleMode angleMode = AngleMode.radians;
              if (state is CalculatorEditing) {
                angleMode = state.angleMode;
              } else if (state is CalculatorLoading) {
                angleMode = state.angleMode;
              } else if (state is CalculatorSuccess) {
                angleMode = state.angleMode;
              } else if (state is CalculatorError) {
                angleMode = state.angleMode;
              }
              return _TopBarButton(
                label: angleMode.label,
                onPressed: () => _toggleAngleMode(context, angleMode),
              );
            },
          ),
          SizedBox(width: 4.w),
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

  void _toggleAngleMode(BuildContext context, AngleMode current) {
    AppHaptics.selection();
    final next = current.toggle;
    context.read<CalculatorBloc>().add(AngleModeChanged(next));
  }
}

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
