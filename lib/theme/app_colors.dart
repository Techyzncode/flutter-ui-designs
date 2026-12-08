import 'package:flutter/material.dart';

/// All brand colours in ONE place.
///
/// Why? If the brand orange ever changes, you edit one line here instead of
/// hunting through 20 files. Every screen imports `AppColors` and uses these.
///
/// `abstract final class` = a class you can't create objects from or extend.
/// It's just a neat namespace for constants: AppColors.accent, AppColors.ink...
abstract final class AppColors {
  // 0xFF at the start = fully opaque. The next 6 hex digits are RRGGBB.
  static const paper = Color(0xFFF5F4F0); // warm off-white background
  static const ink = Color(0xFF111111); // near-black text (pure black looks harsh)
  static const muted = Color(0xFF6B6A65); // secondary text
  static const line = Color(0xFFE0DED6); // borders and dividers
  static const accent = Color(0xFFE8692E); // Techyzncode orange
  static const card = Colors.white;
}

/// Spacing scale. Using fixed steps (4, 8, 12, 16, 24...) instead of random
/// numbers is what makes a UI feel "designed" and consistent.
abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}
