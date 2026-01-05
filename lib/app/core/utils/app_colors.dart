import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF5848E8);
  static const Color primaryLight = Color(0xFF8B84FF);

  // Accent Colors
  static const Color accent = Color(0xFFFF6584);
  static const Color accentLight = Color(0xFFFF8FA3);

  // Background Colors
  static const Color background = Color(0xFFF8F9FE);
  static const Color cardBackground = Colors.white;
  static const Color darkBackground = Color(0xFF1A1A2E);

  // Text Colors
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textHint = Color(0xFFB2BEC3);
  static const Color textWhite = Colors.white;

  // Status Colors
  static const Color success = Color(0xFF00B894);
  static const Color error = Color(0xFFFF7675);
  static const Color warning = Color(0xFFFDCB6E);
  static const Color info = Color(0xFF74B9FF);

  // Note Card Colors (Gradients)
  static const List<List<Color>> noteGradients = [
    [Color(0xFFFFD3A5), Color(0xFFFD6585)], // Peach
    [Color(0xFFA8EDEA), Color(0xFFFED6E3)], // Mint
    [Color(0xFFFFE985), Color(0xFFFA742B)], // Orange
    [Color(0xFFC5CAE9), Color(0xFF9FA8DA)], // Purple
    [Color(0xFFB2FEFA), Color(0xFF0ED2F7)], // Cyan
    [Color(0xFFFCCF31), Color(0xFFF55555)], // Yellow-Red
  ];

  // Shadow
  static const Color shadow = Color(0x1A000000);
}
