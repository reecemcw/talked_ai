// lib/utils/constants.dart

import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Talked';
  static const String appTagline = 'How would someone else respond';
  
  // Crisis Resources
  static const String crisisHotline = '988'; // US Suicide & Crisis Lifeline
  static const String crisisText = 'Text HOME to 741741'; // Crisis Text Line
  
  // API Configuration (DO NOT hardcode in production!)
  // API Configuration - For now, we'll set this up later via Firebase Cloud Functions
  // DO NOT hardcode your API key here!
  static const String openAIApiKey = '';
  
  // Question Options for Onboarding
  static const List<String> ageRanges = [
    '13-17',
    '18-24',
    '25-34',
    '35+',
  ];
  
  static const List<String> helpTopics = [
    'Anxiety & Stress',
    'Depression',
    'Relationships',
    'Work/School Pressure',
    'Self-esteem',
    'Family Issues',
    'Other',
  ];
  
  static const List<String> communicationStyles = [
    'Sympathetic - Warm and understanding',
    'Direct - Straightforward and practical',
    'Objective - Neutral and analytical',
  ];
  
  // Firestore Collections
  static const String usersCollection = 'users';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';
}

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF4A90E2);
  static const Color primaryDark = Color(0xFF2E5C8A);
  static const Color accent = Color(0xFF50C878);
  
  // Background
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  
  // Text
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  static const Color textLight = Color(0xFFBDC3C7);
  
  // Chat Bubbles
  static const Color userBubble = Color(0xFF4A90E2);
  static const Color assistantBubble = Color(0xFFE8EEF2);
  
  // Status
  static const Color success = Color(0xFF50C878);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  
  // Personas
  static const Color supportivePersona = Color(0xFF9B59B6);
  static const Color practicalPersona = Color(0xFF3498DB);
  static const Color analyticalPersona = Color(0xFF1ABC9C);
}

class AppTextStyles {
  static const TextStyle h1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle h2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle h3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle body = TextStyle(
    fontSize: 16,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle bodySecondary = TextStyle(
    fontSize: 16,
    color: AppColors.textSecondary,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 14,
    color: AppColors.textSecondary,
  );
  
  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accent,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.textLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.textLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}