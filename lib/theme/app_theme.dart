import 'package:material_ui/material_ui.dart';

abstract final class PlantyColors {
  static const yellow = Color(0xFFF2C616);
  static const darkPetroleo = Color(0xFF0D655C);
  static const azulPetroleo = Color(0xFF91BDB6);
  static const woodBark = Color(0xFF372F24);
  static const mossGreen = Color(0xFF23361A);
  static const figLeaf = Color(0xFF466228);
  static const azeitona = Color(0xFF92A65F);
  static const freshGrown = Color(0xFFDDDEA2);
  static const cardSurface = Color(0xFFF2F4EB);
  static const cardOutline = Color(0x5992A65F);
}

/// Outlined cards on My Garden and All Plants use the same tinted surface.
abstract final class GardenCardTheme {
  static const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
    side: BorderSide(color: PlantyColors.cardOutline),
  );

  static const text = TextStyle(
    fontFamily: 'Google Sans Flex',
    color: PlantyColors.mossGreen,
  );
}

abstract final class AppTheme {
  static const gap = 8.0;
  static const inset = 16.0;
  static const notesTitle = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    letterSpacing: 0,
    color: Color(0xFF1D192B),
  );

  static const _colors = ColorScheme.light(
    primary: Color(0xFF6750A4),
    onPrimary: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1D1B20),
    onSurfaceVariant: Color(0xFF49454F),
    surfaceContainer: Color(0xFFF3EDF7),
    secondaryContainer: Color(0xFFE8DEF8),
    onSecondaryContainer: Color(0xFF4A4459),
    outline: Color(0xFF79747E),
    surfaceContainerLow: Color(0xFFF7F2FA),
    outlineVariant: Color(0xFFCAC4D0),
  );

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: _colors,
    iconTheme: const IconThemeData(color: Color(0xFF1C1B1F)),
    textTheme: TextTheme(
      bodyMedium: TextStyle(
        fontFamily: 'Google Sans Flex',
        fontSize: 20,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: kTextHeightNone,
        color: _colors.onSurface,
      ),
      labelLarge: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 20 / 14,
        letterSpacing: 0.1,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: inset),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: const StadiumBorder(),
      ),
    ),
    cardTheme: CardThemeData(
      color: _colors.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: _colors.outlineVariant),
      ),
    ),
  );
}
