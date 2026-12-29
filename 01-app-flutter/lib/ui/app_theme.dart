import 'package:flutter/material.dart';

abstract final class AppPalette {
  static const Color tinta = Color(0xFF0A1220);
  static const Color hielo = Color(0xFFEDF2FA);

  static const Color indigo = Color(0xFF4A57E3);
  static const Color indigoClaro = Color(0xFFA7B3FF);

  static const Color cian = Color(0xFF0E93AC);
  static const Color cianClaro = Color(0xFF6FE0F2);

  static const Color magenta = Color(0xFFAD2E79);
  static const Color magentaClaro = Color(0xFFF58FCE);

  static const Color pendiente = magenta;
  static const Color pendienteOscuro = magentaClaro;
  static const Color enProceso = Color(0xFF1D64B5);
  static const Color enProcesoOscuro = Color(0xFF7CBDF7);
  static const Color resuelto = Color(0xFF12805A);
  static const Color resueltoOscuro = Color(0xFF5BDCA8);
}

const String kDisplayFont = 'Space Grotesk';
const String kBodyFont = 'Manrope';

TextTheme _textTheme(Color body, Color strong) {
  TextStyle display(double size, FontWeight w, {double? spacing}) => TextStyle(
    fontFamily: kDisplayFont,
    fontSize: size,
    fontWeight: w,
    letterSpacing: spacing ?? -0.4,
    color: strong,
  );
  TextStyle text(double size, FontWeight w, {Color? color, double? spacing}) =>
      TextStyle(
        fontFamily: kBodyFont,
        fontSize: size,
        fontWeight: w,
        letterSpacing: spacing ?? 0,
        color: color ?? body,
      );

  return TextTheme(
    displayLarge: display(52, FontWeight.w700, spacing: -1.2),
    displayMedium: display(42, FontWeight.w700, spacing: -1),
    displaySmall: display(34, FontWeight.w700, spacing: -0.8),
    headlineLarge: display(30, FontWeight.w700, spacing: -0.6),
    headlineMedium: display(26, FontWeight.w600),
    headlineSmall: display(22, FontWeight.w600),
    titleLarge: display(19, FontWeight.w600, spacing: -0.2),
    titleMedium: display(16, FontWeight.w600, spacing: 0),
    titleSmall: display(14, FontWeight.w600, spacing: 0.1),
    bodyLarge: text(16, FontWeight.w500),
    bodyMedium: text(14, FontWeight.w500),
    bodySmall: text(12, FontWeight.w500),
    labelLarge: text(15, FontWeight.w700, spacing: 0.2),
    labelMedium: text(13, FontWeight.w600, spacing: 0.3),
    labelSmall: text(11, FontWeight.w600, spacing: 0.4),
  );
}

const ColorScheme _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppPalette.indigo,
  onPrimary: Colors.white,
  primaryContainer: Color(0xFFDFE3FF),
  onPrimaryContainer: Color(0xFF1B2380),
  secondary: AppPalette.cian,
  onSecondary: Colors.white,
  secondaryContainer: Color(0xFFCDEFF6),
  onSecondaryContainer: Color(0xFF07404C),
  tertiary: AppPalette.magenta,
  onTertiary: Colors.white,
  tertiaryContainer: Color(0xFFFBDCEE),
  onTertiaryContainer: Color(0xFF5C1440),
  error: Color(0xFFC4344B),
  onError: Colors.white,
  errorContainer: Color(0xFFFFDADD),
  onErrorContainer: Color(0xFF660D1D),
  surface: AppPalette.hielo,
  onSurface: Color(0xFF171F38),
  onSurfaceVariant: Color(0xFF49527A),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: Color(0xFFF4F7FC),
  surfaceContainer: Color(0xFFEFF3FA),
  surfaceContainerHigh: Color(0xFFE7EDF7),
  surfaceContainerHighest: Color(0xFFDFE6F3),
  outline: Color(0xFF747FA3),
  outlineVariant: Color(0xFFC6CFE3),
  shadow: Color(0xFF0A1220),
  scrim: Color(0xFF0A1220),
  inverseSurface: Color(0xFF1B2438),
  onInverseSurface: Color(0xFFEDF2FA),
  inversePrimary: AppPalette.indigoClaro,
  surfaceTint: AppPalette.indigo,
);

const ColorScheme _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: AppPalette.indigoClaro,
  onPrimary: Color(0xFF171E6E),
  primaryContainer: Color(0xFF3540B2),
  onPrimaryContainer: Color(0xFFDFE3FF),
  secondary: AppPalette.cianClaro,
  onSecondary: Color(0xFF00363F),
  secondaryContainer: Color(0xFF0A5260),
  onSecondaryContainer: Color(0xFFC5F1FA),
  tertiary: AppPalette.magentaClaro,
  onTertiary: Color(0xFF55123B),
  tertiaryContainer: Color(0xFF7E2159),
  onTertiaryContainer: Color(0xFFFFD8EE),
  error: Color(0xFFFFB3B9),
  onError: Color(0xFF561220),
  errorContainer: Color(0xFF8C2337),
  onErrorContainer: Color(0xFFFFDADD),
  surface: AppPalette.tinta,
  onSurface: Color(0xFFE3E9F6),
  onSurfaceVariant: Color(0xFFB4BDD6),
  surfaceContainerLowest: Color(0xFF060B15),
  surfaceContainerLow: Color(0xFF0E1728),
  surfaceContainer: Color(0xFF121C30),
  surfaceContainerHigh: Color(0xFF18243C),
  surfaceContainerHighest: Color(0xFF1F2C47),
  outline: Color(0xFF8792AC),
  outlineVariant: Color(0xFF2C3854),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFFE3E9F6),
  onInverseSurface: Color(0xFF1B2438),
  inversePrimary: AppPalette.indigo,
  surfaceTint: AppPalette.indigoClaro,
);

ThemeData buildAppTheme(Brightness brightness) {
  final scheme = brightness == Brightness.dark ? _darkScheme : _lightScheme;
  final textTheme = _textTheme(scheme.onSurfaceVariant, scheme.onSurface);
  final dark = brightness == Brightness.dark;

  final fieldFill = dark
      ? Colors.white.withValues(alpha: 0.06)
      : Colors.white.withValues(alpha: 0.62);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: textTheme,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: IconThemeData(color: scheme.onSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      labelStyle: textTheme.bodyMedium,
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: dark
              ? Colors.white.withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.9),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.error, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: textTheme.labelLarge,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(
          color: dark
              ? Colors.white.withValues(alpha: 0.22)
              : scheme.outlineVariant,
        ),
        foregroundColor: scheme.onSurface,
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        foregroundColor: scheme.primary,
        textStyle: textTheme.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 4,
      highlightElevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: scheme.primary.withValues(alpha: dark ? 0.28 : 0.14),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => textTheme.labelSmall!.copyWith(
          color: states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? scheme.onPrimary
            : scheme.outline,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? scheme.primary
            : scheme.surfaceContainerHighest,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.transparent
            : scheme.outlineVariant,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: textTheme.headlineSmall,
      contentTextStyle: textTheme.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onInverseSurface,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.6),
      thickness: 1,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
    ),
    dropdownMenuTheme: DropdownMenuThemeData(textStyle: textTheme.bodyMedium),
  );
}
