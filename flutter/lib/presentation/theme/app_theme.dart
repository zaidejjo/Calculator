import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'apple_colors.dart';
import 'apple_text_styles.dart';

/// App-wide [ThemeData] wrapping [AppleColors] and [AppleTextStyles].
///
/// The calculator suite uses a **dark-only** Apple Design System.
/// No light theme is provided — pure black backgrounds are the
/// spec for both iOS and macOS calculator experiences.
class AppTheme {
  AppTheme._(); // utility class — no instances

  /// The single dark theme used by the entire app.
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppleColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppleColors.accent,
          secondary: AppleColors.accentBlue,
          surface: AppleColors.surface,
          error: AppleColors.accentRed,
          onPrimary: AppleColors.textPrimary,
          onSecondary: AppleColors.textPrimary,
          onSurface: AppleColors.textPrimary,
          onError: AppleColors.textPrimary,
        ),
        fontFamily: AppleTextStyles.sfProText,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppleColors.background,
          foregroundColor: AppleColors.textPrimary,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontFamily: AppleTextStyles.sfProText,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppleColors.textPrimary,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppleColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: AppleColors.glassDivider,
          thickness: 0.5,
          space: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppleColors.surface,
          hintStyle: AppleTextStyles.caption().copyWith(
                color: AppleColors.textTertiary,
              ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppleColors.background,
          selectedItemColor: AppleColors.accent,
          unselectedItemColor: AppleColors.textTertiary,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        tabBarTheme: const TabBarThemeData(
          labelColor: AppleColors.accent,
          unselectedLabelColor: AppleColors.textTertiary,
          indicatorColor: AppleColors.accent,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppleColors.surfaceElevated,
          contentTextStyle: AppleTextStyles.body(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          behavior: SnackBarBehavior.floating,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppleColors.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: AppleColors.accent,
          inactiveTrackColor: AppleColors.textTertiary.withValues(alpha: 0.3),
          thumbColor: AppleColors.accent,
          overlayColor: AppleColors.accent.withValues(alpha: 0.12),
          valueIndicatorColor: AppleColors.surfaceElevated,
          valueIndicatorTextStyle: AppleTextStyles.caption(),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppleColors.accent;
            }
            return AppleColors.textTertiary;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppleColors.accent.withValues(alpha: 0.3);
            }
            return AppleColors.textTertiary.withValues(alpha: 0.2);
          }),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppleColors.accent;
            }
            return Colors.transparent;
          }),
          checkColor: WidgetStateProperty.all(AppleColors.background),
          side: const BorderSide(color: AppleColors.textTertiary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        // The Cupertino theme is used directly for pages wrapped in
        // `CupertinoTabScaffold`.  The Material theme above is the
        // fallback for dialogs, menus, and snack bars.
      );

  /// Cupertino theme override for native iOS/macOS feel.
  static CupertinoThemeData get cupertino => const CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: AppleColors.accent,
        scaffoldBackgroundColor: AppleColors.background,
        barBackgroundColor: AppleColors.background,
        textTheme: CupertinoTextThemeData(
          primaryColor: AppleColors.textPrimary,
          textStyle: TextStyle(
            fontFamily: AppleTextStyles.sfProText,
            fontSize: 15,
            color: AppleColors.textPrimary,
          ),
          navTitleTextStyle: TextStyle(
            fontFamily: AppleTextStyles.sfProDisplay,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppleColors.textPrimary,
          ),
          navLargeTitleTextStyle: TextStyle(
            fontFamily: AppleTextStyles.sfProDisplay,
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: AppleColors.textPrimary,
          ),
          tabLabelTextStyle: TextStyle(
            fontFamily: AppleTextStyles.sfProText,
            fontSize: 10,
            color: AppleColors.textTertiary,
          ),
        ),
      );
}
