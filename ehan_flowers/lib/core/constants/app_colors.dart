import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Theme: Purple / Violet (FitPulse Style)
  static const Color primary = Color(0xFF8B5CF6); // Vibrant Violet
  static const Color primaryDark = Color(0xFF7C3AED); // Deep Violet
  static const Color primaryLight = Color(0xFFDDD6FE); // Soft Lavender
  static const Color primarySoft = Color(0xFFEDE9FE); // Very soft purple tint

  // Backgrounds
  static const Color background = Color(0xFFF9FAFB); // Pure Light Gray/White
  static const Color backgroundAlt = Color(0xFFF3F4F6); // Slightly deeper gray
  static const Color surface = Color(0xFFFFFFFF); // Card background
  static const Color surfaceDark = Color(
    0xFF1F2937,
  ); // Dark Slate for specific components

  // Text colors
  static const Color textPrimary = Color(0xFF111827); // Almost black
  static const Color textSecondary = Color(0xFF4B5563); // Medium gray
  static const Color textMuted = Color(0xFF9CA3AF); // Light gray
  static const Color textOnDark = Colors.white;

  // Semantic
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color accent = Color(0xFFEC4899); // Pink accent if needed

  // Avatar colors (Modern palette)
  static const List<Color> avatarColors = [
    Color(0xFF8B5CF6), // Purple
    Color(0xFFEC4899), // Pink
    Color(0xFF3B82F6), // Blue
    Color(0xFF10B981), // Green
    Color(0xFFF59E0B), // Orange
    Color(0xFF6366F1), // Indigo
    Color(0xFFF43F5E), // Rose
    Color(0xFF06B6D4), // Cyan
  ];

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xFF1F2937), Colors.transparent],
  );

  static Color shadow = Colors.black.withOpacity(0.04);
  static Color shadowStrong = Colors.black.withOpacity(0.08);
}
