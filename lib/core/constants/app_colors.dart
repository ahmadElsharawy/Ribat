import 'package:flutter/material.dart';

/// **لوحة الألوان الخاصة بتطبيق رِبَاط (App Color Palette)**
/// تم اختيار الألوان بعناية لتعكس الهوية الإسلامية الفاخرة والوقار.
abstract class AppColors {
  // --- الألوان الرئيسية (Primary Colors) ---
  /// الأخضر الزمردي الزيتي الرئيسي (تعبيراً عن الأصالة والهدوء)
  static const Color primary = Color(0xFF1B4D3E);
  static const Color primaryLight = Color(0xFF2C6B57);
  static const Color primaryDark = Color(0xFF113329);

  // --- الألوان الثانوية والتأكيدية (Secondary & Accent Colors) ---
  /// الذهبي الإسلامي الملكي (للعناصر التفاعلية والأوسمة والنجاح)
  static const Color accentGold = Color(0xFFC5A059);
  static const Color accentGoldLight = Color(0xFFE5C88A);
  
  /// أحمر لطيف للتنبيهات والصلوات الفائتة
  static const Color errorRed = Color(0xFFD9534F);

  // --- ألوان الثيم الفاتح (Light Theme Palette) ---
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCardBackground = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF1E2923);
  static const Color lightTextSecondary = Color(0xFF6C7A72);
  static const Color lightDivider = Color(0xFFE2E8F0);

  // --- ألوان الثيم الداكن (Dark Theme Palette) ---
  static const Color darkBackground = Color(0xFF101715);
  static const Color darkSurface = Color(0xFF18221F);
  static const Color darkCardBackground = Color(0xFF1E2B27);
  static const Color darkTextPrimary = Color(0xFFEDF2F0);
  static const Color darkTextSecondary = Color(0xFF9CB0A6);
  static const Color darkDivider = Color(0xFF2D3E38);
}
