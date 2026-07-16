import 'package:flutter/material.dart';

/// Centralised theme configuration for KiotPro POS.
/// Import this file and use [AppTheme.light] wherever a [ThemeData] is needed.
class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0070D2),
          brightness: Brightness.light,
        ),
        fontFamily: 'Inter',
      );
}
