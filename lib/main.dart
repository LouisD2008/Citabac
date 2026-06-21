import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/main_shell.dart';
import 'services/theme_notifier.dart';

final themeNotifier = ThemeNotifier();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ignqextsztajixwdiove.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlnbnFleHRzenRhaml4d2Rpb3ZlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM5MzIzNTAsImV4cCI6MjA4OTUwODM1MH0.HZCiBP32Saf9pxhjsPbS5qVNFgDECgx3MDhBXyFDTkk',
  );

  runApp(const BacCitationsApp());
}

class BacCitationsApp extends StatelessWidget {
  const BacCitationsApp({super.key});

  // Dark theme — original look
  ThemeData _darkTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF6C63FF),
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFF0F0F1A),
      textTheme: GoogleFonts.loraTextTheme(ThemeData.dark().textTheme),
      primaryTextTheme: GoogleFonts.playfairDisplayTextTheme(
        ThemeData.dark().primaryTextTheme,
      ),
    );
  }

  // Light theme — cream + dark ink
  ThemeData _lightTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF6C63FF),
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF5F1E8),
      textTheme: GoogleFonts.loraTextTheme(ThemeData.light().textTheme),
      primaryTextTheme: GoogleFonts.playfairDisplayTextTheme(
        ThemeData.light().primaryTextTheme,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Citations Bac',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: _lightTheme(),
          darkTheme: _darkTheme(),
          home: const MainShell(),
        );
      },
    );
  }
}