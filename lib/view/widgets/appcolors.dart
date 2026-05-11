import 'dart:ui';

import 'package:flutter/cupertino.dart';

class AppColors {
  static const Color background = Color(0xFF1A0A2E);
  static const Color surface = Color(0xFF2D1B4E);
  static const Color surfaceLight = Color(0xFF3D2860);
  static const Color gold = Color(0xFFD4A017);
  static const Color goldLight = Color(0xFFFFD700);
  static const Color goldAccent = Color(0xFFF0C040);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFCCB8E8);
  static const Color textMuted = Color(0xFF8A7AA0);
  static const Color inputBg = Color(0xFF24104A);
  static const Color divider = Color(0xFF4A2E7A);
  static const Color overlay = Color(0x33000000);
}

class AppGradients {
  static final LinearGradient background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: const [Color(0xFF1A0A2E), Color(0xFF0D0520), Color(0xFF1A0A2E)],
    stops: const [0.0, 0.5, 1.0],
  );

  static const LinearGradient gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD700), Color(0xFFD4A017), Color(0xFFB8860B)],
  );

  static const LinearGradient card = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3D2860), Color(0xFF2D1B4E)],
  );
}