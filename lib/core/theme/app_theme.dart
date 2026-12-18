import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'design_tokens.dart';

/// Light — Edizione diurna
ThemeData buildLightTheme() {
  final ThemeData base = ThemeData.light(useMaterial3: true);
  final ColorScheme scheme = ColorScheme.light(
    primary: DesignTokens.azzurro,
    onPrimary: Colors.white,
    secondary: DesignTokens.ocra,
    onSecondary: DesignTokens.ink,
    tertiary: DesignTokens.rosso,
    onTertiary: Colors.white,
    error: DesignTokens.rossoDeep,
    onError: Colors.white,
    surface: DesignTokens.card,
    onSurface: DesignTokens.ink,
    surfaceContainerHighest: DesignTokens.paperDeep,
    onSurfaceVariant: DesignTokens.inkSoft,
    outline: DesignTokens.inkSoft,
    outlineVariant: DesignTokens.inkSoft.withOpacity(0.5),
    shadow: DesignTokens.ink.withOpacity(0.14),
    scrim: DesignTokens.ink.withOpacity(0.45),
    inverseSurface: DesignTokens.notte,
    onInverseSurface: DesignTokens.notteText,
    inversePrimary: DesignTokens.azzurroLight,
  );

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: DesignTokens.paper,
    textTheme: _textThemeLight(base.textTheme),
    appBarTheme: _appBarThemeLight(scheme),
    elevatedButtonTheme: _elevatedButtonTheme(scheme),
    filledButtonTheme: _filledButtonTheme(scheme),
    outlinedButtonTheme: _outlinedButtonTheme(scheme),
    textButtonTheme: _textButtonTheme(scheme),
    inputDecorationTheme: _inputDecorationThemeLight(scheme),
    tabBarTheme: _tabBarTheme(scheme),
    snackBarTheme: _snackBarThemeLight(scheme),
    dialogTheme: _dialogThemeLight(scheme),
    bottomSheetTheme: _bottomSheetThemeLight(scheme),
    chipTheme: _chipThemeLight(scheme),
    cardTheme: _cardThemeLight(scheme),
    dividerTheme: _dividerThemeLight(scheme),
    progressIndicatorTheme: _progressIndicatorTheme(scheme),
    tooltipTheme: _tooltipThemeLight(scheme),
    navigationBarTheme: _navigationBarThemeLight(scheme),
    extensions: [_AlbumColorsLight()],
  );
}

/// Dark — Edizione notturna
ThemeData buildDarkTheme() {
  final ThemeData base = ThemeData.dark(useMaterial3: true);
  final ColorScheme scheme = ColorScheme.dark(
    primary: DesignTokens.azzurroLight,
    onPrimary: DesignTokens.notte,
    secondary: DesignTokens.ocraLight,
    onSecondary: DesignTokens.notte,
    tertiary: DesignTokens.rossoLight,
    onTertiary: DesignTokens.notte,
    error: DesignTokens.rossoLight,
    onError: DesignTokens.notte,
    surface: DesignTokens.notteSurface,
    onSurface: DesignTokens.notteText,
    surfaceContainerHighest: DesignTokens.notteRaised,
    onSurfaceVariant: DesignTokens.notteTextSoft,
    outline: DesignTokens.notteOutline,
    outlineVariant: DesignTokens.notteOutline.withOpacity(0.5),
    shadow: Colors.black.withOpacity(0.35),
    scrim: Colors.black.withOpacity(0.5),
    inverseSurface: DesignTokens.paper,
    onInverseSurface: DesignTokens.ink,
    inversePrimary: DesignTokens.azzurro,
  );

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: DesignTokens.notte,
    textTheme: _textThemeDark(base.textTheme),
    appBarTheme: _appBarThemeDark(scheme),
    elevatedButtonTheme: _elevatedButtonTheme(scheme),
    filledButtonTheme: _filledButtonTheme(scheme),
    outlinedButtonTheme: _outlinedButtonTheme(scheme),
    textButtonTheme: _textButtonTheme(scheme),
    inputDecorationTheme: _inputDecorationThemeDark(scheme),
    tabBarTheme: _tabBarTheme(scheme),
    snackBarTheme: _snackBarThemeDark(scheme),
    dialogTheme: _dialogThemeDark(scheme),
    bottomSheetTheme: _bottomSheetThemeDark(scheme),
    chipTheme: _chipThemeDark(scheme),
    cardTheme: _cardThemeDark(scheme),
    dividerTheme: _dividerThemeDark(scheme),
    progressIndicatorTheme: _progressIndicatorTheme(scheme),
    tooltipTheme: _tooltipThemeDark(scheme),
    navigationBarTheme: _navigationBarThemeDark(scheme),
    extensions: [_AlbumColorsDark()],
  );
}

// ──────────────────────────────────────────────────────────────────────
// TextTheme
// ──────────────────────────────────────────────────────────────────────

TextTheme _textThemeLight(TextTheme base) => base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontFamily: DesignTokens.fontDisplay,
        fontSize: DesignTokens.fontSizeDisplayL,
        fontWeight: FontWeight.w400,
        height: 0.98,
        letterSpacing: 0.44,
        color: DesignTokens.ink,
      ),
      displayMedium: base.displayMedium?.copyWith(
        fontFamily: DesignTokens.fontDisplay,
        fontSize: DesignTokens.fontSizeDisplayM,
        fontWeight: FontWeight.w400,
        height: 1.0,
        color: DesignTokens.ink,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontFamily: DesignTokens.fontDisplay,
        fontSize: DesignTokens.fontSizeHeadlineL,
        fontWeight: FontWeight.w400,
        height: 1.05,
        letterSpacing: 0.28,
        color: DesignTokens.ink,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontFamily: DesignTokens.fontDisplay,
        fontSize: DesignTokens.fontSizeHeadlineM,
        fontWeight: FontWeight.w400,
        height: 1.1,
        color: DesignTokens.ink,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeTitleL,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: DesignTokens.ink,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeTitleM,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: DesignTokens.ink,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyL,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: DesignTokens.ink,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: DesignTokens.inkSoft,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeLabelL,
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: 0.84,
        color: DesignTokens.ink,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeLabelS,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.88,
        color: DesignTokens.ink,
      ),
    );

TextTheme _textThemeDark(TextTheme base) => base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontFamily: DesignTokens.fontDisplay,
        fontSize: DesignTokens.fontSizeDisplayL,
        fontWeight: FontWeight.w400,
        height: 0.98,
        letterSpacing: 0.44,
        color: DesignTokens.notteText,
      ),
      displayMedium: base.displayMedium?.copyWith(
        fontFamily: DesignTokens.fontDisplay,
        fontSize: DesignTokens.fontSizeDisplayM,
        fontWeight: FontWeight.w400,
        height: 1.0,
        color: DesignTokens.notteText,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontFamily: DesignTokens.fontDisplay,
        fontSize: DesignTokens.fontSizeHeadlineL,
        fontWeight: FontWeight.w400,
        height: 1.05,
        letterSpacing: 0.28,
        color: DesignTokens.notteText,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontFamily: DesignTokens.fontDisplay,
        fontSize: DesignTokens.fontSizeHeadlineM,
        fontWeight: FontWeight.w400,
        height: 1.1,
        color: DesignTokens.notteText,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeTitleL,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: DesignTokens.notteText,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeTitleM,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: DesignTokens.notteText,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyL,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: DesignTokens.notteText,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: DesignTokens.notteTextSoft,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeLabelL,
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: 0.84,
        color: DesignTokens.notteText,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeLabelS,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.88,
        color: DesignTokens.notteText,
      ),
    );

// ──────────────────────────────────────────────────────────────────────
// Component themes
// ──────────────────────────────────────────────────────────────────────

AppBarTheme _appBarThemeLight(ColorScheme s) => AppBarTheme(
      backgroundColor: DesignTokens.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: DesignTokens.ink, size: 24),
      titleTextStyle: TextStyle(
        fontFamily: DesignTokens.fontDisplay,
        fontSize: DesignTokens.fontSizeHeadlineL,
        fontWeight: FontWeight.w400,
        color: DesignTokens.ink,
      ),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: DesignTokens.paper,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

AppBarTheme _appBarThemeDark(ColorScheme s) => AppBarTheme(
      backgroundColor: DesignTokens.notte,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: DesignTokens.notteText, size: 24),
      titleTextStyle: TextStyle(
        fontFamily: DesignTokens.fontDisplay,
        fontSize: DesignTokens.fontSizeHeadlineL,
        fontWeight: FontWeight.w400,
        color: DesignTokens.notteText,
      ),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: DesignTokens.notte,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

ElevatedButtonThemeData _elevatedButtonTheme(ColorScheme s) =>
    ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: s.primary,
        foregroundColor: s.onPrimary,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusM),
          side: BorderSide(color: s.primary, width: 2),
        ),
        textStyle: TextStyle(
          fontFamily: DesignTokens.fontBody,
          fontSize: DesignTokens.fontSizeLabelL,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.84,
        ),
        elevation: 0,
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return s.primary == DesignTokens.azzurro
                ? DesignTokens.azzurroDeep.withOpacity(0.12)
                : DesignTokens.notte.withOpacity(0.12);
          }
          return null;
        }),
      ),
    );

FilledButtonThemeData _filledButtonTheme(ColorScheme s) => FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: s.secondary,
        foregroundColor: s.onSecondary,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusM),
          side: BorderSide(color: s.secondary, width: 2),
        ),
        textStyle: TextStyle(
          fontFamily: DesignTokens.fontBody,
          fontSize: DesignTokens.fontSizeLabelL,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.84,
        ),
        elevation: 0,
      ),
    );

OutlinedButtonThemeData _outlinedButtonTheme(ColorScheme s) =>
    OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: s.primary,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusM),
          side: BorderSide(color: s.outline, width: 2),
        ),
        textStyle: TextStyle(
          fontFamily: DesignTokens.fontBody,
          fontSize: DesignTokens.fontSizeLabelL,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.84,
        ),
        backgroundColor: Colors.transparent,
      ),
    );

TextButtonThemeData _textButtonTheme(ColorScheme s) => TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: s.primary,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: TextStyle(
          fontFamily: DesignTokens.fontBody,
          fontSize: DesignTokens.fontSizeLabelL,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.84,
        ),
      ),
    );

InputDecorationTheme _inputDecorationThemeLight(ColorScheme s) =>
    InputDecorationTheme(
      filled: true,
      fillColor: DesignTokens.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.inkSoft, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.inkSoft, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.azzurro, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.rossoDeep, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.rossoDeep, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.inkSoft.withOpacity(0.4), width: 1.5),
      ),
      labelStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.inkSoft,
      ),
      hintStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.inkSoft.withOpacity(0.6),
      ),
      errorStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.rossoDeep,
      ),
      floatingLabelStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w700,
        color: DesignTokens.azzurro,
      ),
      suffixIconColor: DesignTokens.inkSoft,
      prefixIconColor: DesignTokens.inkSoft,
    );

InputDecorationTheme _inputDecorationThemeDark(ColorScheme s) =>
    InputDecorationTheme(
      filled: true,
      fillColor: DesignTokens.notteRaised,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.notteOutline, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.notteOutline, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.azzurroLight, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.rossoLight, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.rossoLight, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        borderSide: BorderSide(color: DesignTokens.notteOutline.withOpacity(0.4), width: 1.5),
      ),
      labelStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.notteTextSoft,
      ),
      hintStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.notteTextSoft.withOpacity(0.6),
      ),
      errorStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.rossoLight,
      ),
      floatingLabelStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w700,
        color: DesignTokens.azzurroLight,
      ),
      suffixIconColor: DesignTokens.notteTextSoft,
      prefixIconColor: DesignTokens.notteTextSoft,
    );

TabBarThemeData _tabBarTheme(ColorScheme s) => TabBarThemeData(
      labelColor: s.primary,
      unselectedLabelColor: s.onSurfaceVariant,
      indicatorColor: s.primary,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeLabelL,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.84,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeLabelL,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.84,
      ),
      dividerColor: Colors.transparent,
      overlayColor: WidgetStateProperty.all(Colors.transparent),
    );

SnackBarThemeData _snackBarThemeLight(ColorScheme s) => SnackBarThemeData(
      backgroundColor: DesignTokens.card,
      contentTextStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.ink,
      ),
      actionTextColor: DesignTokens.azzurro,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusM),
        side: BorderSide(color: DesignTokens.ink, width: 2),
      ),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
    );

SnackBarThemeData _snackBarThemeDark(ColorScheme s) => SnackBarThemeData(
      backgroundColor: DesignTokens.notteRaised,
      contentTextStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.notteText,
      ),
      actionTextColor: DesignTokens.azzurroLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusM),
        side: BorderSide(color: DesignTokens.notteText, width: 2),
      ),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
    );

DialogThemeData _dialogThemeLight(ColorScheme s) => DialogThemeData(
      backgroundColor: DesignTokens.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        side: BorderSide(color: DesignTokens.ink, width: 2),
      ),
      titleTextStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeTitleL,
        fontWeight: FontWeight.w700,
        color: DesignTokens.ink,
      ),
      contentTextStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.ink,
      ),
    );

DialogThemeData _dialogThemeDark(ColorScheme s) => DialogThemeData(
      backgroundColor: DesignTokens.notteSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        side: BorderSide(color: DesignTokens.notteText, width: 2),
      ),
      titleTextStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeTitleL,
        fontWeight: FontWeight.w700,
        color: DesignTokens.notteText,
      ),
      contentTextStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.notteText,
      ),
    );

BottomSheetThemeData _bottomSheetThemeLight(ColorScheme s) => BottomSheetThemeData(
      backgroundColor: DesignTokens.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.radiusL)),
        side: BorderSide(color: DesignTokens.ink, width: 2),
      ),
      modalBackgroundColor: DesignTokens.card,
      dragHandleColor: DesignTokens.paperDeep,
      dragHandleSize: const Size(32, 4),
      constraints: const BoxConstraints(minHeight: 100),
    );

BottomSheetThemeData _bottomSheetThemeDark(ColorScheme s) => BottomSheetThemeData(
      backgroundColor: DesignTokens.notteSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.radiusL)),
        side: BorderSide(color: DesignTokens.notteText, width: 2),
      ),
      modalBackgroundColor: DesignTokens.notteSurface,
      dragHandleColor: DesignTokens.notteOutline,
      dragHandleSize: const Size(32, 4),
      constraints: const BoxConstraints(minHeight: 100),
    );

ChipThemeData _chipThemeLight(ColorScheme s) => ChipThemeData(
      backgroundColor: DesignTokens.card,
      labelStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeLabelL,
        fontWeight: FontWeight.w800,
        color: DesignTokens.ink,
      ),
      side: BorderSide(color: DesignTokens.ink, width: 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
        side: BorderSide(color: DesignTokens.ink, width: 2),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
      elevation: 0,
      pressElevation: 0,
    );

ChipThemeData _chipThemeDark(ColorScheme s) => ChipThemeData(
      backgroundColor: DesignTokens.notteSurface,
      labelStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeLabelL,
        fontWeight: FontWeight.w800,
        color: DesignTokens.notteText,
      ),
      side: BorderSide(color: DesignTokens.notteText, width: 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
        side: BorderSide(color: DesignTokens.notteText, width: 2),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
      elevation: 0,
      pressElevation: 0,
    );

CardThemeData _cardThemeLight(ColorScheme s) => CardThemeData(
      color: DesignTokens.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        side: BorderSide(color: DesignTokens.ink, width: 2),
      ),
      shadowColor: DesignTokens.ink.withOpacity(0.14),
    );

CardThemeData _cardThemeDark(ColorScheme s) => CardThemeData(
      color: DesignTokens.notteSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        side: BorderSide(color: DesignTokens.notteText.withOpacity(0.22), width: 2),
      ),
      shadowColor: Colors.black.withOpacity(0.35),
    );

DividerThemeData _dividerThemeLight(ColorScheme s) => DividerThemeData(
      color: DesignTokens.paperDeep,
      thickness: 1,
      space: DesignTokens.spaceL,
    );

DividerThemeData _dividerThemeDark(ColorScheme s) => DividerThemeData(
      color: DesignTokens.notteOutline.withOpacity(0.3),
      thickness: 1,
      space: DesignTokens.spaceL,
    );

ProgressIndicatorThemeData _progressIndicatorTheme(ColorScheme s) =>
    ProgressIndicatorThemeData(
      color: s.primary,
      linearTrackColor: s.outlineVariant,
      circularTrackColor: s.outlineVariant,
    );

TooltipThemeData _tooltipThemeLight(ColorScheme s) => TooltipThemeData(
      decoration: BoxDecoration(
        color: DesignTokens.ink,
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
      ),
      textStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.card,
      ),
      preferBelow: true,
      verticalOffset: 8,
    );

TooltipThemeData _tooltipThemeDark(ColorScheme s) => TooltipThemeData(
      decoration: BoxDecoration(
        color: DesignTokens.notteText,
        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
      ),
      textStyle: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyM,
        fontWeight: FontWeight.w500,
        color: DesignTokens.notte,
      ),
      preferBelow: true,
      verticalOffset: 8,
    );

NavigationBarThemeData _navigationBarThemeLight(ColorScheme s) =>
    NavigationBarThemeData(
      backgroundColor: DesignTokens.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: DesignTokens.azzurro.withOpacity(0.12),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeLabelS,
        fontWeight: FontWeight.w700,
        color: states.contains(WidgetState.selected) ? DesignTokens.azzurro : DesignTokens.inkSoft,
      )),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
        color: states.contains(WidgetState.selected) ? DesignTokens.azzurro : DesignTokens.inkSoft,
        size: 24,
      )),
    );

NavigationBarThemeData _navigationBarThemeDark(ColorScheme s) =>
    NavigationBarThemeData(
      backgroundColor: DesignTokens.notte,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: DesignTokens.azzurroLight.withOpacity(0.12),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeLabelS,
        fontWeight: FontWeight.w700,
        color: states.contains(WidgetState.selected) ? DesignTokens.azzurroLight : DesignTokens.notteTextSoft,
      )),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
        color: states.contains(WidgetState.selected) ? DesignTokens.azzurroLight : DesignTokens.notteTextSoft,
        size: 24,
      )),
    );

// ──────────────────────────────────────────────────────────────────────
// ThemeExtension for semantic album colours (avoids raw hex in widgets)
// ──────────────────────────────────────────────────────────────────────

abstract class AlbumColors extends ThemeExtension<AlbumColors> {
  Color get paper;
  Color get paperDeep;
  Color get card;
  Color get ink;
  Color get inkSoft;
  Color get azzurro;
  Color get azzurroDeep;
  Color get rosso;
  Color get rossoDeep;
  Color get ocra;
  Color get verde;
  Color get verdeDeep;
  Color get notte;
  Color get notteSurface;
  Color get notteRaised;
  Color get notteText;
  Color get notteTextSoft;
  Color get notteOutline;
  Color get azzurroLight;
  Color get ocraLight;
  Color get rossoLight;
  Color get verdeLight;
}

class _AlbumColorsLight extends AlbumColors {
  @override Color get paper => DesignTokens.paper;
  @override Color get paperDeep => DesignTokens.paperDeep;
  @override Color get card => DesignTokens.card;
  @override Color get ink => DesignTokens.ink;
  @override Color get inkSoft => DesignTokens.inkSoft;
  @override Color get azzurro => DesignTokens.azzurro;
  @override Color get azzurroDeep => DesignTokens.azzurroDeep;
  @override Color get rosso => DesignTokens.rosso;
  @override Color get rossoDeep => DesignTokens.rossoDeep;
  @override Color get ocra => DesignTokens.ocra;
  @override Color get verde => DesignTokens.verde;
  @override Color get verdeDeep => DesignTokens.verdeDeep;
  @override Color get notte => DesignTokens.notte;
  @override Color get notteSurface => DesignTokens.notteSurface;
  @override Color get notteRaised => DesignTokens.notteRaised;
  @override Color get notteText => DesignTokens.notteText;
  @override Color get notteTextSoft => DesignTokens.notteTextSoft;
  @override Color get notteOutline => DesignTokens.notteOutline;
  @override Color get azzurroLight => DesignTokens.azzurroLight;
  @override Color get ocraLight => DesignTokens.ocraLight;
  @override Color get rossoLight => DesignTokens.rossoLight;
  @override Color get verdeLight => DesignTokens.verdeLight;

  @override AlbumColors copyWith({Color? paper, Color? paperDeep, Color? card, Color? ink, Color? inkSoft, Color? azzurro, Color? azzurroDeep, Color? rosso, Color? rossoDeep, Color? ocra, Color? verde, Color? verdeDeep, Color? notte, Color? notteSurface, Color? notteRaised, Color? notteText, Color? notteTextSoft, Color? notteOutline, Color? azzurroLight, Color? ocraLight, Color? rossoLight, Color? verdeLight}) => _AlbumColorsLight();

  @override AlbumColors lerp(ThemeExtension<AlbumColors>? other, double t) => this;
}

class _AlbumColorsDark extends AlbumColors {
  @override Color get paper => DesignTokens.paper;
  @override Color get paperDeep => DesignTokens.paperDeep;
  @override Color get card => DesignTokens.card;
  @override Color get ink => DesignTokens.ink;
  @override Color get inkSoft => DesignTokens.inkSoft;
  @override Color get azzurro => DesignTokens.azzurro;
  @override Color get azzurroDeep => DesignTokens.azzurroDeep;
  @override Color get rosso => DesignTokens.rosso;
  @override Color get rossoDeep => DesignTokens.rossoDeep;
  @override Color get ocra => DesignTokens.ocra;
  @override Color get verde => DesignTokens.verde;
  @override Color get verdeDeep => DesignTokens.verdeDeep;
  @override Color get notte => DesignTokens.notte;
  @override Color get notteSurface => DesignTokens.notteSurface;
  @override Color get notteRaised => DesignTokens.notteRaised;
  @override Color get notteText => DesignTokens.notteText;
  @override Color get notteTextSoft => DesignTokens.notteTextSoft;
  @override Color get notteOutline => DesignTokens.notteOutline;
  @override Color get azzurroLight => DesignTokens.azzurroLight;
  @override Color get ocraLight => DesignTokens.ocraLight;
  @override Color get rossoLight => DesignTokens.rossoLight;
  @override Color get verdeLight => DesignTokens.verdeLight;

  @override AlbumColors copyWith({Color? paper, Color? paperDeep, Color? card, Color? ink, Color? inkSoft, Color? azzurro, Color? azzurroDeep, Color? rosso, Color? rossoDeep, Color? ocra, Color? verde, Color? verdeDeep, Color? notte, Color? notteSurface, Color? notteRaised, Color? notteText, Color? notteTextSoft, Color? notteOutline, Color? azzurroLight, Color? ocraLight, Color? rossoLight, Color? verdeLight}) => _AlbumColorsDark();

  @override AlbumColors lerp(ThemeExtension<AlbumColors>? other, double t) => this;
}