import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF3B98FC); // Brand Blue from Logo
  static const Color primaryDark = Color(0xFF0056B3);
  static const Color primaryLight = Color(0xFFE5F1FF);

  // Design Specific
  static const Color headerBackground = Color(0xFF1E2022); // Dark headers
  static const Color surfaceBackground = Color(
    0xFFF7F9FC,
  ); // Light grey background

  // Accent Colors
  static const Color accent = Color(0xFFFF9800); // Orange
  static const Color accentPurple = Color(0xFF9C27B0);

  // Onboarding Colors
  static const Color onboardingPurple = Color(0xFF8B5CF6);
  static const Color onboardingBlue = Color(0xFF3B82F6);
  static const Color onboardingOrange = Color(0xFFFF8A65);

  // Background Colors
  static const Color background = Color(0xFFF7F9FC);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color cardBackground = Colors.white;
  static const Color cardBackgroundDark = Color(0xFF1E1E1E);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textWhite = Colors.white;

  // Service Category Colors
  static const Color plumbing = Color(0xFF2196F3);
  static const Color electrical = Color(0xFFFFC107);
  static const Color moving = Color(0xFFFF5722);
  static const Color cleaning = Color(0xFF4CAF50);
  static const Color painting = Color(0xFF9C27B0);
  static const Color carpentry = Color(0xFF795548);
  static const Color acRepair = Color(0xFF00BCD4);
  static const Color applianceRepair = Color(0xFFFF9800);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFFC107);
  static const Color info = Color(0xFF2196F3);

  // Rating Color
  static const Color rating = Color(0xFFFFC107);

  // Border Colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderDark = Color(0xFF424242);

  // Shadow Color
  static const Color shadow = Color(0x1A000000);

  // Gradient Colors
  static LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient onboardingGradient1 = LinearGradient(
    colors: [onboardingPurple, Color(0xFFA78BFA)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient onboardingGradient2 = LinearGradient(
    colors: [onboardingBlue, Color(0xFF60A5FA)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient onboardingGradient3 = LinearGradient(
    colors: [onboardingOrange, Color(0xFFFFAB91)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
