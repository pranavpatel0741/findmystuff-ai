import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App theme with FindMyStuff AI logo colors
class AppTheme {
  // Brand Colors (from FindMyStuff AI logo)
  static const Color primaryColor = Color(0xFFF39C12); // Orange
  static const Color primaryDark = Color(0xFFE67E22);
  static const Color accentColor = Color(0xFF16A085); // Teal
  static const Color secondaryColor = Color(
    0xFF16A085,
  ); // Teal as secondary (to fix error)
  static const Color accentLight = Color(0xFF48C9B0);
  static const Color secondaryAccent = Color(0xFF3498DB);

  // Neutral Colors
  static const Color darkColor = Color(0xFF2C3E50); // Dark blue-gray from logo
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  static const Color textLight = Color(0xFF95A5A6);

  // Background Colors
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color cardColor = Color(0xFFFFFFFF);

  // Status Colors
  static const Color successColor = Color(0xFF16A085); // Use teal for success
  static const Color errorColor = Color(0xFFE74C3C);
  static const Color warningColor = Color(0xFFF39C12); // Use primary orange
  static const Color infoColor = Color(0xFF3498DB);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryColor, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentColor, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Spacing System
  static const double spaceXS = 4.0;
  static const double spaceSM = 8.0;
  static const double spaceMD = 16.0;
  static const double spaceLG = 24.0;
  static const double spaceXL = 32.0;
  static const double space2XL = 48.0;
  static const double space3XL = 64.0;

  // Border Radius
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusFull = 999.0;

  // Elevation
  static const double elevationSM = 2.0;
  static const double elevationMD = 4.0;
  static const double elevationLG = 8.0;

  // Typography - Consistent font sizes
  static const double fontSizeXS = 12.0;
  static const double fontSizeSM = 14.0;
  static const double fontSizeMD = 16.0;
  static const double fontSizeLG = 18.0;
  static const double fontSizeXL = 20.0;
  static const double fontSize2XL = 24.0;
  static const double fontSize3XL = 30.0;
  static const double fontSize4XL = 36.0;
  static const double fontSize5XL = 48.0;

  // Screen Breakpoints
  static const double breakpointMobile = 600;
  static const double breakpointTablet = 900;
  static const double breakpointDesktop = 1200;

  /// Check if current screen is mobile
  static bool isMobile(BuildContext context) {
    return MediaQuery.sizeOf(context).width < breakpointMobile;
  }

  /// Check if current screen is tablet
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= breakpointMobile && width < breakpointDesktop;
  }

  /// Check if current screen is desktop
  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= breakpointDesktop;
  }

  /// Get responsive padding based on screen size
  static EdgeInsets getResponsivePadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.symmetric(horizontal: spaceMD);
    } else if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: spaceLG);
    } else {
      return const EdgeInsets.symmetric(horizontal: space2XL);
    }
  }

  /// Side padding for a signed-in page: the phone, tablet or desktop margin,
  /// and on wide screens enough more to keep the content at most [maxWidth]
  /// wide and centred, so a page never stretches across a desktop. Forms
  /// read best at about 720, lists and the desk console at 1100.
  static EdgeInsets pagePadding(
    BuildContext context, {
    double maxWidth = 1100,
  }) {
    final base = getResponsivePadding(context).left;
    final width = MediaQuery.sizeOf(context).width;
    final centred = (width - maxWidth) / 2;
    return EdgeInsets.symmetric(horizontal: centred > base ? centred : base);
  }

  /// Get max content width for responsive layout
  static double getMaxContentWidth(BuildContext context) {
    if (isDesktop(context)) return 1200.0;
    if (isTablet(context)) return 800.0;
    return double.infinity;
  }

  /// Get responsive grid columns
  static int getResponsiveGridCount(BuildContext context) {
    if (isDesktop(context)) return 3;
    if (isTablet(context)) return 2;
    return 1;
  }

  /// Main theme data
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      // One page transition everywhere: the fade-forwards Material uses
      // now, light enough to stay smooth on a phone's browser.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const FadeForwardsPageTransitionsBuilder(),
        },
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: accentColor,
        error: errorColor,
        surface: surfaceColor,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: backgroundColor,

      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        foregroundColor: textPrimary,
        elevation: elevationSM,
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: fontSize2XL,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: elevationSM,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMD),
        ),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: spaceLG,
            vertical: spaceMD,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMD),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: fontSizeMD,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          textStyle: GoogleFonts.poppins(
            fontSize: fontSizeMD,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(color: textLight.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(color: textLight.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: const BorderSide(color: errorColor),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spaceMD,
          vertical: spaceMD,
        ),
        labelStyle: GoogleFonts.poppins(
          fontSize: fontSizeMD,
          color: textSecondary,
        ),
        hintStyle: GoogleFonts.poppins(
          fontSize: fontSizeMD,
          color: textLight,
        ),
      ),

      // Text Theme - Consistent typography
      textTheme: TextTheme(
        displayLarge: GoogleFonts.poppins(
          fontSize: fontSize5XL,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        displayMedium: GoogleFonts.poppins(
          fontSize: fontSize4XL,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        displaySmall: GoogleFonts.poppins(
          fontSize: fontSize3XL,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        headlineLarge: GoogleFonts.poppins(
          fontSize: fontSize3XL,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: fontSize2XL,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        headlineSmall: GoogleFonts.poppins(
          fontSize: fontSizeXL,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: fontSizeLG,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleMedium: GoogleFonts.poppins(
          fontSize: fontSizeMD,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        titleSmall: GoogleFonts.poppins(
          fontSize: fontSizeSM,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: fontSizeLG,
          color: textPrimary,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: fontSizeMD,
          color: textPrimary,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: fontSizeSM,
          color: textSecondary,
        ),
        labelLarge: GoogleFonts.poppins(
          fontSize: fontSizeMD,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: GoogleFonts.poppins(
          fontSize: fontSizeSM,
          fontWeight: FontWeight.w500,
        ),
        labelSmall: GoogleFonts.poppins(
          fontSize: fontSizeXS,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
