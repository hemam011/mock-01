import 'package:material_ui/material_ui.dart';

/// CalmCampus palette built around lavender, white, light blue and mint green.
abstract final class AppColors {
  // Lavender — primary identity
  static const lavender = Color(0xFFB39DDB);
  static const lavenderDeep = Color(0xFF7E57C2);
  static const lavenderSoft = Color(0xFFF2ECFB);

  // White & soft surfaces
  static const white = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFF8F9FE);

  // Light blue — calm accents
  static const lightBlue = Color(0xFFD9EEFF);
  static const blueAccent = Color(0xFF5B9BD5);
  static const blueSoft = Color(0xFFEBF6FF);

  // Mint green — restorative accents
  static const mint = Color(0xFFB8F2E1);
  static const mintDeep = Color(0xFF2F9E7E);
  static const mintSoft = Color(0xFFE5FAF3);

  // Text & subtle borders
  static const ink = Color(0xFF2E2A45);
  static const muted = Color(0xFF736E8C);
  static const border = Color(0xFFE9E5F4);
}
