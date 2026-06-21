import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends ValueNotifier<ThemeMode> {
  static const _key = 'theme_mode';
  ThemeNotifier() : super(ThemeMode.dark) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_key);
    if (stored == 'light') value = ThemeMode.light;
    else if (stored == 'system') value = ThemeMode.system;
    else value = ThemeMode.dark;
  }

  Future<void> toggle() async {
    final next = value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    value = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, next == ThemeMode.light ? 'light' : 'dark');
  }

  bool get isDark => value == ThemeMode.dark;
}