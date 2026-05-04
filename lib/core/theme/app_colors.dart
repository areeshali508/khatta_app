import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF00A86B);
  static const Color primaryDark = Color(0xFF007A4D);
  static const Color primaryLight = Color(0xFFE6F7F1);
  static const Color primaryGradientStart = Color(0xFF00C17C);
  static const Color primaryGradientEnd = Color(0xFF007A4D);

  static const Color accent = Color(0xFFFFC107);
  static const Color accentLight = Color(0xFFFFF8E1);

  static const Color success = Color(0xFF00A86B);
  static const Color successLight = Color(0xFFE6F7F1);
  static const Color danger = Color(0xFFE53935);
  static const Color dangerLight = Color(0xFFFFEBEE);
  static const Color warning = Color(0xFFFB8C00);
  static const Color warningLight = Color(0xFFFFF3E0);

  static const Color background = Color(0xFFF5F7FA);
  static const Color surfaceLight = Color(0xFFF0F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE0EBE4);
  static const Color divider = Color(0xFFEEF2EE);

  static const Color textPrimary = Color(0xFF0D1F1A);
  static const Color textSecondary = Color(0xFF52736A);
  static const Color textHint = Color(0xFF9DB4AC);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  static const Color udhaar = Color(0xFFE53935);
  static const Color udhaarLight = Color(0xFFFFEBEE);
  static const Color payment = Color(0xFF00A86B);
  static const Color paymentLight = Color(0xFFE6F7F1);

  static const Color cardShadow = Color(0x12000000);
  static const Color shadowMedium = Color(0x1A00A86B);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGradientStart, primaryGradientEnd],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF00C17C), Color(0xFF005C3A)],
  );
}
