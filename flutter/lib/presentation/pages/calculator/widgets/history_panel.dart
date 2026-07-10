import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../bloc/history/history_bloc.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../domain/models/calculation.dart';
import '../../../common/glass_panel.dart';
import '../../../theme/apple_colors.dart';
import '../../../theme/apple_text_styles.dart';

// ═════════════════════════════════════════════════════════════════════════════
// HistoryPanel
// ═════════════════════════════════════════════════════════════════════════════

/// A frosted-glass slide-up panel that displays calculation history with
/// slide-to-delete per entry.
///
/// ## Layout
///
/// ```text
/// ┌──────────────────────────────────────────────┐
/// │  History                         [Clear all] │  ← header row
/// ├──────────────────────────────────────────────┤
/// │  2 + 3                                │     │
/// │  5                         swipe ←  🗑️    │  ← slide-to-delete
/// ├──────────────────────────────────────────────┤
/// │  sin(π/2)                            │     │
/// │  1                               🗑️    │
/// ├──────────────────────────────────────────────┤
/// │  ... (scrollable list)                       │
/// └──────────────────────────────────────────────┘
/// ```
class HistoryPanel extends StatelessWidget {
  /// Called when the user wants to close the panel.
  final VoidCallback? onClose;

  const HistoryPanel({super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        return GlassPanel(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Drag Handle ──────────────────────────────
              Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: Container(
                  width: 36.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppleColors.textTertiary,
                    borderRadius: BorderRadius.all(Radius.circular(2.r)),
                  ),
                ),
              ),

              // ── Header ───────────────────────────────────
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 12.w, 8.h),
                child: Row(
                  children: [
                    Text(
                      'History',
                      style: AppleTextStyles.headingLarge(),
                    ),
                    const Spacer(),
                    if (_hasEntries(state))
                      TextButton(
                        onPressed: () => _onClearAll(context),
                        child: Text(
                          'Clear all',
                          style: AppleTextStyles.body().copyWith(
                            color: AppleColors.accentRed,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        color: AppleColors.textSecondary,
                        size: 20.r,
                      ),
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),

              // ── Content ──────────────────────────────────
              Flexible(
                child: _buildContent(context, state),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _hasEntries(HistoryState state) =>
      state is HistoryLoaded && state.entries.isNotEmpty;

  Widget _buildContent(BuildContext context, HistoryState state) {
    return switch (state) {
      HistoryInitial() => _buildEmpty('Open a calculation to see history'),
      HistoryLoading() => _buildLoadingIndicator(),
      HistoryLoaded(:final entries) => entries.isEmpty
          ? _buildEmpty('No calculations yet')
          : _buildList(context, entries),
      HistoryError(:final failure) => _buildError(failure.message),
    };
  }

  Widget _buildEmpty(String message) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 48.h),
      child: Center(
        child: Text(
          message,
          style:
              AppleTextStyles.body().copyWith(color: AppleColors.textTertiary),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 48.h),
      child: const Center(
        child: CircularProgressIndicator(
          color: AppleColors.accent,
          strokeWidth: 2.0,
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 20.w),
      child: Center(
        child: Text(
          message,
          style: AppleTextStyles.body().copyWith(color: AppleColors.accentRed),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<Calculation> entries) {
    return ListView.builder(
      padding: EdgeInsets.only(bottom: 24.h),
      physics: const BouncingScrollPhysics(),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return _HistoryEntryTile(
          calculation: entry,
          onDelete: () => _onDelete(context, entry),
        );
      },
    );
  }

  // ── Event handlers ───────────────────────────────

  void _onDelete(BuildContext context, Calculation entry) {
    if (entry.id != null) {
      AppHaptics.heavyTap();
      context.read<HistoryBloc>().add(DeleteHistoryEntry(entry.id!));
    }
  }

  void _onClearAll(BuildContext context) {
    AppHaptics.heavyTap();
    context.read<HistoryBloc>().add(const ClearHistory());
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// _HistoryEntryTile
// ═════════════════════════════════════════════════════════════════════════════

/// A single history entry with slide-to-delete.
class _HistoryEntryTile extends StatelessWidget {
  final Calculation calculation;
  final VoidCallback onDelete;

  const _HistoryEntryTile({
    required this.calculation,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('HH:mm').format(
      DateTime.fromMillisecondsSinceEpoch(calculation.timestamp),
    );

    return Dismissible(
      key: ValueKey('history_${calculation.id}'),
      direction: DismissDirection.endToStart,
      background: _buildDismissBackground(),
      confirmDismiss: (_) async {
        onDelete();
        return false; // We handle deletion ourselves via the BLoC.
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppleColors.glassDivider,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            // ── Timestamp ────────────────────────────────
            SizedBox(
              width: 44.w,
              child: Text(
                timeStr,
                style: AppleTextStyles.caption().copyWith(
                  color: AppleColors.textTertiary,
                  fontSize: 11.sp,
                ),
              ),
            ),

            // ── Expression & Result ──────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    calculation.expression,
                    style: AppleTextStyles.historyExpression(),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    calculation.result,
                    style: AppleTextStyles.historyResult(),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: EdgeInsets.only(right: 20.w),
      color: AppleColors.accentRed,
      child: Icon(
        Icons.delete_outline,
        color: AppleColors.textPrimary,
        size: 20.r,
      ),
    );
  }
}
