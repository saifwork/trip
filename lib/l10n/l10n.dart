// FILE: lib/l10n/l10n.dart
import 'package:flutter/material.dart';

class L10n {
  static final all = [
    // English
    const Locale('en', 'SA'), // English - Saudi Arabia
    const Locale('en', 'EG'), // English - Egypt
    // Arabic
    const Locale('ar', 'SA'), // Arabic - Saudi Arabia
    const Locale('ar', 'EG'), // Arabic - Egypt
  ];

  // Optional: helper to get the locale name for display
  static String getLanguageName(Locale locale) {
    switch (locale.languageCode) {
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية';
      default:
        return locale.languageCode;
    }
  }
}
