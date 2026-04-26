import 'package:flutter/material.dart';

/// Design System complet pour FlaGest
/// Inspiré des meilleures applications de gestion (Payme, Square, Shopify)
class FlagestColors {
  // Couleurs principales - Dégradé Violet/Cyan unique
  static const Color primary = Color(0xFF6366F1); // Indigo vibrant
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);
  
  static const Color secondary = Color(0xFF06B6D4); // Cyan moderne
  static const Color secondaryLight = Color(0xFF22D3EE);
  static const Color secondaryDark = Color(0xFF0891B2);
  
  // Dégradé principal
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Couleurs sémantiques
  static const Color success = Color(0xFF10B981); // Vert émeraude
  static const Color warning = Color(0xFFF59E0B); // Ambre
  static const Color error = Color(0xFFEF4444); // Rouge vif
  static const Color info = Color(0xFF3B82F6); // Bleu
  
  // Couleurs neutres
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  
  // Mode sombre
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF334155);
  
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextTertiary = Color(0xFF64748B);
  
  // Couleurs par statut
  static const Color paid = Color(0xFF10B981);
  static const Color pending = Color(0xFFF59E0B);
  static const Color overdue = Color(0xFFEF4444);
  static const Color draft = Color(0xFF64748B);
  
  // Couleurs par type de document
  static const Color invoice = Color(0xFF6366F1);
  static const Color proforma = Color(0xFF06B6D4);
  static const Color deliveryNote = Color(0xFF10B981);
  static const Color creditNote = Color(0xFFF59E0B);
}

/// Typographie
class FlagestTypography {
  static const String fontFamily = 'Poppins';
  
  // Titres
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
    height: 1.2,
  );
  
  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.25,
    height: 1.3,
  );
  
  static const TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );
  
  static const TextStyle h4 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );
  
  // Corps de texte
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.normal,
    height: 1.4,
  );
  
  // Labels et boutons
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );
  
  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
  
  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
  
  // Chiffres et montants
  static const TextStyle amount = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  
  static const TextStyle amountLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.bold,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

/// Espacements et dimensions
class FlagestSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  
  static const double borderRadius = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusSmall = 8.0;
  
  static const double iconSize = 24.0;
  static const double iconSizeLarge = 32.0;
  static const double iconSizeSmall = 20.0;
  
  static const double avatarSize = 40.0;
  static const double avatarSizeLarge = 56.0;
  static const double avatarSizeSmall = 32.0;
}

/// Ombres et élévations
class FlagestShadows {
  static List<BoxShadow> get sm => [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];
  
  static List<BoxShadow> get md => [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ];
  
  static List<BoxShadow> get lg => [
        BoxShadow(
          color: Colors.black.withOpacity(0.12),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ];
  
  static List<BoxShadow> get floating => [
        BoxShadow(
          color: FlagestColors.primary.withOpacity(0.3),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ];
}

/// Thème clair
ThemeData flagestLightTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    
    // Couleurs principales
    primaryColor: FlagestColors.primary,
    scaffoldBackgroundColor: FlagestColors.background,
    colorScheme: const ColorScheme.light(
      primary: FlagestColors.primary,
      secondary: FlagestColors.secondary,
      tertiary: FlagestColors.info,
      error: FlagestColors.error,
      surface: FlagestColors.surface,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: FlagestColors.textPrimary,
      onError: Colors.white,
    ),
    
    // Typographie
    textTheme: const TextTheme(
      displayLarge: FlagestTypography.h1,
      displayMedium: FlagestTypography.h2,
      displaySmall: FlagestTypography.h3,
      headlineMedium: FlagestTypography.h4,
      bodyLarge: FlagestTypography.bodyLarge,
      bodyMedium: FlagestTypography.bodyMedium,
      bodySmall: FlagestTypography.bodySmall,
      labelLarge: FlagestTypography.labelLarge,
      labelMedium: FlagestTypography.labelMedium,
    ).apply(
      fontFamily: FlagestTypography.fontFamily,
      bodyColor: FlagestColors.textPrimary,
      displayColor: FlagestColors.textPrimary,
    ),
    
    // AppBar
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: FlagestColors.surface,
      foregroundColor: FlagestColors.textPrimary,
      titleTextStyle: FlagestTypography.h4,
      iconTheme: IconThemeData(color: FlagestColors.textPrimary),
    ),
    
    // Cards
    cardTheme: CardTheme(
      elevation: 0,
      color: FlagestColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        side: BorderSide(color: FlagestColors.surfaceVariant, width: 1),
      ),
    ),
    
    // Boutons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        ),
        textStyle: FlagestTypography.button,
        gradient: FlagestColors.primaryGradient,
      ),
    ),
    
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        ),
        side: const BorderSide(color: FlagestColors.primary, width: 1.5),
        textStyle: FlagestTypography.button,
      ),
    ),
    
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: FlagestTypography.button.copyWith(color: FlagestColors.primary),
      ),
    ),
    
    // Input
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: FlagestColors.surfaceVariant,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        borderSide: const BorderSide(color: FlagestColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        borderSide: const BorderSide(color: FlagestColors.error, width: 1.5),
      ),
      hintStyle: FlagestTypography.bodyMedium.copyWith(color: FlagestColors.textTertiary),
    ),
    
    // Floating Action Button
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 0,
      backgroundColor: FlagestColors.primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(FlagestSpacing.borderRadiusLarge)),
      ),
    ),
    
    // Bottom Navigation
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: FlagestColors.surface,
      selectedItemColor: FlagestColors.primary,
      unselectedItemColor: FlagestColors.textTertiary,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    
    // Divider
    dividerTheme: const DividerThemeData(
      color: FlagestColors.surfaceVariant,
      thickness: 1,
      space: 1,
    ),
    
    // Chip
    chipTheme: ChipThemeData(
      backgroundColor: FlagestColors.surfaceVariant,
      selectedColor: FlagestColors.primaryLight,
      labelStyle: FlagestTypography.bodySmall,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadiusSmall),
      ),
    ),
  );
}

/// Thème sombre
ThemeData flagestDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    
    // Couleurs principales
    primaryColor: FlagestColors.primary,
    scaffoldBackgroundColor: FlagestColors.darkBackground,
    colorScheme: const ColorScheme.dark(
      primary: FlagestColors.primary,
      secondary: FlagestColors.secondary,
      tertiary: FlagestColors.info,
      error: FlagestColors.error,
      surface: FlagestColors.darkSurface,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: FlagestColors.darkTextPrimary,
      onError: Colors.white,
    ),
    
    // Typographie
    textTheme: const TextTheme(
      displayLarge: FlagestTypography.h1,
      displayMedium: FlagestTypography.h2,
      displaySmall: FlagestTypography.h3,
      headlineMedium: FlagestTypography.h4,
      bodyLarge: FlagestTypography.bodyLarge,
      bodyMedium: FlagestTypography.bodyMedium,
      bodySmall: FlagestTypography.bodySmall,
      labelLarge: FlagestTypography.labelLarge,
      labelMedium: FlagestTypography.labelMedium,
    ).apply(
      fontFamily: FlagestTypography.fontFamily,
      bodyColor: FlagestColors.darkTextPrimary,
      displayColor: FlagestColors.darkTextPrimary,
    ),
    
    // AppBar
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: FlagestColors.darkSurface,
      foregroundColor: FlagestColors.darkTextPrimary,
      titleTextStyle: FlagestTypography.h4,
      iconTheme: IconThemeData(color: FlagestColors.darkTextPrimary),
    ),
    
    // Cards
    cardTheme: CardTheme(
      elevation: 0,
      color: FlagestColors.darkSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        side: BorderSide(color: FlagestColors.darkSurfaceVariant, width: 1),
      ),
    ),
    
    // Boutons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        ),
        textStyle: FlagestTypography.button,
        gradient: FlagestColors.primaryGradient,
      ),
    ),
    
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        ),
        side: const BorderSide(color: FlagestColors.primary, width: 1.5),
        textStyle: FlagestTypography.button,
      ),
    ),
    
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: FlagestTypography.button.copyWith(color: FlagestColors.primary),
      ),
    ),
    
    // Input
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: FlagestColors.darkSurfaceVariant,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        borderSide: const BorderSide(color: FlagestColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadius),
        borderSide: const BorderSide(color: FlagestColors.error, width: 1.5),
      ),
      hintStyle: FlagestTypography.bodyMedium.copyWith(color: FlagestColors.darkTextTertiary),
    ),
    
    // Floating Action Button
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 0,
      backgroundColor: FlagestColors.primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(FlagestSpacing.borderRadiusLarge)),
      ),
    ),
    
    // Bottom Navigation
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: FlagestColors.darkSurface,
      selectedItemColor: FlagestColors.primary,
      unselectedItemColor: FlagestColors.darkTextTertiary,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    
    // Divider
    dividerTheme: const DividerThemeData(
      color: FlagestColors.darkSurfaceVariant,
      thickness: 1,
      space: 1,
    ),
    
    // Chip
    chipTheme: ChipThemeData(
      backgroundColor: FlagestColors.darkSurfaceVariant,
      selectedColor: FlagestColors.primaryDark,
      labelStyle: FlagestTypography.bodySmall,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FlagestSpacing.borderRadiusSmall),
      ),
    ),
  );
}
