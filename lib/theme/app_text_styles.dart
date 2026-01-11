import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  // Safe font getter with system fonts only (no network dependency)
  static TextStyle _safeSystemFont({
    required String fontFamily,
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
  }) {
    // Always use system fonts to avoid network issues
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      // Use Flutter's default font handling for better platform compatibility
      fontFamily: _getSystemFontFamily(),
      letterSpacing: 0.0,
      height: 1.2,
    );
  }

  // Get appropriate system font family based on platform
  static String? _getSystemFontFamily() {
    // Return null to use Flutter's default font handling
    // This ensures proper platform font fallbacks
    return null;
  }

  // Heading styles
  static TextStyle get h1 => _safeSystemFont(
    fontFamily: 'Poppins',
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get h2 => _safeSystemFont(
    fontFamily: 'Poppins',
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get h3 => _safeSystemFont(
    fontFamily: 'Poppins',
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get h4 => _safeSystemFont(
    fontFamily: 'Poppins',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get h5 => _safeSystemFont(
    fontFamily: 'Poppins',
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get h6 => _safeSystemFont(
    fontFamily: 'Poppins',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  // Body text styles
  static TextStyle get bodyLarge => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get bodyMedium => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get bodySmall => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  
  // Button styles
  static TextStyle get buttonLarge => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textOnPrimary,
  );
  
  static TextStyle get buttonMedium => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textOnPrimary,
  );
  
  static TextStyle get buttonSmall => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textOnPrimary,
  );
  
  // Label styles
  static TextStyle get labelLarge => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get labelMedium => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
  
  static TextStyle get labelSmall => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
  
  // Caption styles
  static TextStyle get caption => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  
  // Brand styles
  static TextStyle get brandTitle => _safeSystemFont(
    fontFamily: 'Poppins',
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
  );
  
  static TextStyle get brandSubtitle => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.white.withAlpha(204), // 0.8 * 255 = ~204
  );
  
  // Input field styles
  static TextStyle get inputText => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get inputHint => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  
  static TextStyle get inputLabel => _safeSystemFont(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );
}