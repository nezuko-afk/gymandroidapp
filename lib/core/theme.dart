import 'package:material_ui/material_ui.dart';

/// Palette taken from the Dribbble "Gym training app" reference:
/// near-black canvas, charcoal cards, a neon-lime accent, and an olive
/// tone for "done" states (the Mon/Tue chips in the reference).
abstract final class BColors {
  static const bg = Color(0xFF0B0B0C);
  static const surface = Color(0xFF17171A);
  static const surfaceHigh = Color(0xFF222226);
  static const outline = Color(0xFF34343A);
  static const lime = Color(0xFFE6FF3D);
  static const limeInk = Color(0xFF111200); // text on lime
  static const olive = Color(0xFF5E6220);
  static const oliveInk = Color(0xFFE9EDB0);
  static const text = Color(0xFFF4F4F5);
  static const muted = Color(0xFF8D8D94);
  static const danger = Color(0xFFFF6B5E);

  // Macro accents, kept quiet so lime stays the hero.
  static const protein = lime;
  static const carbs = Color(0xFF9AD0FF);
  static const fat = Color(0xFFFFB86B);
}

const _font = 'PlusJakartaSans';

abstract final class BRadius {
  static const card = 20.0;
  static const pill = 999.0;
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.dark, fontFamily: 'PlusJakartaSans');
  // Plus Jakarta Sans is bundled (assets/fonts), so it works offline from first launch.
  final textTheme = base.textTheme.apply(
    fontFamily: 'PlusJakartaSans',
    bodyColor: BColors.text,
    displayColor: BColors.text,
  );

  return base.copyWith(
    scaffoldBackgroundColor: BColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: BColors.lime,
      onPrimary: BColors.limeInk,
      secondary: BColors.olive,
      onSecondary: BColors.oliveInk,
      surface: BColors.surface,
      onSurface: BColors.text,
      surfaceContainerHighest: BColors.surfaceHigh,
      outline: BColors.outline,
      error: BColors.danger,
    ),
    textTheme: textTheme.copyWith(
      headlineMedium: textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 26,
        letterSpacing: -0.4,
      ),
      titleLarge: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 20),
      titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 16),
      bodyMedium: textTheme.bodyMedium?.copyWith(fontSize: 14),
      bodySmall: textTheme.bodySmall?.copyWith(fontSize: 12, color: BColors.muted),
      labelLarge: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: BColors.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    cardTheme: const CardThemeData(
      color: BColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(BRadius.card))),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: BColors.lime,
        foregroundColor: BColors.limeInk,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: _font, fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: BColors.text,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: BColors.outline),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: _font, fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: const TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: BColors.surfaceHigh,
      hintStyle: const TextStyle(fontFamily: _font, color: BColors.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(BRadius.pill), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(BRadius.pill), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BRadius.pill),
        borderSide: const BorderSide(color: BColors.lime, width: 1.2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: BColors.surface,
      indicatorColor: Colors.transparent,
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? BColors.lime : BColors.muted),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: _font,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: s.contains(WidgetState.selected) ? BColors.lime : BColors.muted,
        ),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: BColors.bg,
      showDragHandle: true,
      dragHandleColor: BColors.outline,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: BColors.surfaceHigh,
      contentTextStyle: TextStyle(fontFamily: _font, color: BColors.text),
      // Actions such as Undo must stand out against the dark snackbar.
      actionTextColor: BColors.lime,
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: const DividerThemeData(color: BColors.outline, thickness: 1, space: 1),
  );
}
