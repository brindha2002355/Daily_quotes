import 'dart:ui';
import 'package:flutter/cupertino.dart';

class AppColors {
  static const Color background = Color(0xFFD3D6F6);
  static const Color surface = Color(0xFFE8EAFF);
  static const Color surfaceLight = Color(0xFFF0F2FF);
  static const Color gold = Color(0xFFD7D513);
  static const Color goldLight = Color(0xFFE8E620);
  static const Color goldAccent = Color(0xFFEDEB30);
  static const Color textPrimary = Color(0xFFD7D513);       // yellow quote text
  static const Color textSecondary = Color(0xFF1A1A2E);     // dark on light bg
  static const Color textMuted = Color(0xFF444480);
  static const Color inputBg = Color(0xFFE0E3FF);
  static const Color divider = Color(0xFF00087E);
  static const Color overlay = Color(0x33000000);
}

class AppGradients {
  static final LinearGradient background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: const [Color(0xFFD3D6F6), Color(0xFFB8C8F0), Color(0xFFD3D6F6)],
    stops: const [0.0, 0.5, 1.0],
  );

  static const LinearGradient gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE8E620), Color(0xFFD7D513), Color(0xFFC4C210)],
  );

  static const LinearGradient card = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE8EAFF), Color(0xFFD3D6F6)],
  );


}