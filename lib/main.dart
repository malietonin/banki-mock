import 'package:flutter/material.dart';
import 'theme/app_colors.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const BankiApp());
}

class BankiApp extends StatefulWidget {
  const BankiApp({super.key});

  @override
  State<BankiApp> createState() => _BankiAppState();
}

class _BankiAppState extends State<BankiApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  static const Color _lightBackground = Color(0xFFFAFAFA);
  static const Color _lightPrimary = Color(0xFF168577);
  static const Color _lightText = Color(0xFF111111);

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final primary = isLight ? _lightPrimary : AppColors.primary;
    final secondary = isLight ? _lightPrimary : AppColors.primaryDark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: isLight ? _lightBackground : AppColors.background,
      primaryColor: primary,
      colorScheme: isLight
          ? ColorScheme.light(
              primary: primary,
              secondary: secondary,
              surface: Colors.white,
              onSurface: _lightText,
            )
          : ColorScheme.dark(
              primary: AppColors.primary,
              secondary: AppColors.primaryDark,
              surface: AppColors.surface,
            ),
      appBarTheme: AppBarTheme(
        backgroundColor: isLight ? _lightPrimary : AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isLight ? _lightPrimary : AppColors.primaryDark,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      dividerColor: isLight ? const Color(0xFFE5E7E8) : AppColors.divider,
      listTileTheme: ListTileThemeData(
        iconColor: primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Banki App',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: HomeScreen(
        themeMode: _themeMode,
        onThemeChanged: _setThemeMode,
      ),
    );
  }
}