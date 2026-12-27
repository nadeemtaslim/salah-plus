import 'package:flutter/material.dart';
import 'salah_colors.dart';

enum AppThemePreset {
  royalEmerald,
  makkahBlackGold,
  madinahGreen,
  pearlWhite,
  midnightBlue,
  amoledBlack,
  system,
}

extension AppThemePresetX on AppThemePreset {
  String get key => name;

  String label(String lang) {
    switch (this) {
      case AppThemePreset.royalEmerald:
        return 'Royal Emerald';
      case AppThemePreset.makkahBlackGold:
        return 'Makkah Black & Gold';
      case AppThemePreset.madinahGreen:
        return 'Madinah Green';
      case AppThemePreset.pearlWhite:
        return 'Pearl White';
      case AppThemePreset.midnightBlue:
        return 'Midnight Blue';
      case AppThemePreset.amoledBlack:
        return 'AMOLED Black';
      case AppThemePreset.system:
        return 'System Default';
    }
  }

  static AppThemePreset fromKey(String? key) {
    return AppThemePreset.values.firstWhere(
      (e) => e.name == key,
      orElse: () => AppThemePreset.royalEmerald,
    );
  }
}

class SalahTheme {
  SalahTheme._();

  static String fontFamilyForLocale(String lang) {
    switch (lang) {
      case 'ar':
        return 'Amiri';
      case 'ur':
        return 'NotoNastaliqUrdu';
      case 'bn':
        return 'NotoSansBengali';
      case 'hi':
        return 'NotoSansDevanagari';
      default:
        return 'Inter';
    }
  }

  static ThemeData light({
    AppThemePreset preset = AppThemePreset.royalEmerald,
    String lang = 'en',
  }) {
    final isPearl = preset == AppThemePreset.pearlWhite;
    final isMadinah = preset == AppThemePreset.madinahGreen;
    final primary = isMadinah
        ? SalahColors.madinahGreen
        : SalahColors.royalEmerald;
    final scaffold = isPearl
        ? SalahColors.pureWhite
        : (isMadinah ? SalahColors.madinahLight : SalahColors.ivoryWhite);
    final surface = SalahColors.pureWhite;
    final border = SalahColors.softBorder;

    return _buildTheme(
      brightness: Brightness.light,
      primary: primary,
      secondary: SalahColors.champagneGold,
      scaffold: scaffold,
      surface: surface,
      onSurface: SalahColors.charcoal,
      border: border,
      lang: lang,
    );
  }

  static ThemeData dark({
    AppThemePreset preset = AppThemePreset.royalEmerald,
    String lang = 'en',
  }) {
    switch (preset) {
      case AppThemePreset.makkahBlackGold:
        return _buildTheme(
          brightness: Brightness.dark,
          primary: SalahColors.champagneGold,
          secondary: SalahColors.softGold,
          scaffold: SalahColors.makkahObsidian,
          surface: SalahColors.makkahCard,
          onSurface: SalahColors.ivoryWhite,
          border: const Color(0xFF2E2A20),
          lang: lang,
        );
      case AppThemePreset.midnightBlue:
        return _buildTheme(
          brightness: Brightness.dark,
          primary: SalahColors.champagneGold,
          secondary: const Color(0xFF7CB7FF),
          scaffold: SalahColors.midnightBlue,
          surface: SalahColors.midnightBlueCard,
          onSurface: SalahColors.ivoryWhite,
          border: const Color(0xFF203A5C),
          lang: lang,
        );
      case AppThemePreset.amoledBlack:
        return _buildTheme(
          brightness: Brightness.dark,
          primary: SalahColors.champagneGold,
          secondary: SalahColors.royalEmerald,
          scaffold: SalahColors.amoledBlack,
          surface: const Color(0xFF0E0E0E),
          onSurface: SalahColors.ivoryWhite,
          border: const Color(0xFF222222),
          lang: lang,
        );
      default:
        return _buildTheme(
          brightness: Brightness.dark,
          primary: SalahColors.champagneGold,
          secondary: SalahColors.royalEmerald,
          scaffold: SalahColors.midnightGreen,
          surface: const Color(0xFF0D2D27),
          onSurface: SalahColors.ivoryWhite,
          border: const Color(0xFF1A463E),
          lang: lang,
        );
    }
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color primary,
    required Color secondary,
    required Color scaffold,
    required Color surface,
    required Color onSurface,
    required Color border,
    required String lang,
  }) {
    final isDark = brightness == Brightness.dark;
    final family = fontFamilyForLocale(lang);
    final baseScheme = ColorScheme.fromSeed(
      seedColor: SalahColors.royalEmerald,
      brightness: brightness,
      primary: primary,
      secondary: secondary,
      surface: surface,
      onSurface: onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: scaffold,
      fontFamily: family,
      fontFamilyFallback: const [
        'Inter',
        'NotoSansBengali',
        'NotoSansDevanagari',
        'Amiri',
        'NotoNastaliqUrdu',
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: family,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: onSurface,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: isDark
            ? SalahColors.champagneGold.withValues(alpha: 0.24)
            : SalahColors.royalEmerald.withValues(alpha: 0.14),
        checkmarkColor: isDark ? SalahColors.champagneGold : SalahColors.royalEmerald,
        labelStyle: TextStyle(
          fontFamily: family,
          color: onSurface,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: family,
          color: isDark ? SalahColors.softGold : SalahColors.deepEmerald,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark
                ? SalahColors.champagneGold.withValues(alpha: 0.24)
                : SalahColors.royalEmerald.withValues(alpha: 0.14);
          }
          return surface;
        }),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark
              ? SalahColors.champagneGold
              : SalahColors.royalEmerald,
          foregroundColor: isDark
              ? SalahColors.deepEmerald
              : SalahColors.pureWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: family,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: isDark
            ? SalahColors.champagneGold.withValues(alpha: 0.18)
            : SalahColors.royalEmerald.withValues(alpha: 0.12),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: family,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? (isDark ? SalahColors.champagneGold : SalahColors.royalEmerald)
                : onSurface.withValues(alpha: 0.65),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (isDark ? SalahColors.champagneGold : SalahColors.royalEmerald)
                : onSurface.withValues(alpha: 0.6),
          );
        }),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontFamily: family,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        titleLarge: TextStyle(
          fontFamily: family,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        titleMedium: TextStyle(
          fontFamily: family,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        bodyLarge: TextStyle(fontFamily: family, color: onSurface),
        bodyMedium: TextStyle(
          fontFamily: family,
          color: onSurface.withValues(alpha: 0.85),
        ),
        bodySmall: TextStyle(
          fontFamily: family,
          color: onSurface.withValues(alpha: 0.62),
        ),
      ),
    );
  }
}
