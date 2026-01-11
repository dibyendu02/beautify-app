import 'package:flutter/material.dart';

class AppColors {
  // Primary colors from design
  static const Color primary = Color(0xFF8B5FBF); // Purple from design
  static const Color primaryDark = Color(0xFF051850); // Dark blue from gradient
  static const Color secondary = Color(0xFFE91E63); // Pink accent
  
  // Gradient colors
  static const Color gradientStart = Color(0xFF051850); // Dark Blue
  static const Color gradientMiddle = Color(0xFF630164); // Purple
  static const Color gradientEnd = Color(0xFF6437B2); // Purple variant
  
  // Neutral colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color darkGrey = Color(0xFF424242);
  
  // Background colors
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  
  // Text colors
  static const Color textPrimary = Color(0xFF2C2C2C);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  
  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
  
  // Button colors
  static const Color buttonPrimary = Color(0xFF8B5FBF);
  static const Color buttonSecondary = Color(0xFFE8E8E8);
  
  // Border colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color focusBorder = Color(0xFF8B5FBF);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [gradientStart, gradientMiddle, gradientEnd],
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF8F9FA)],
  );
}