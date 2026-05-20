import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light) {
    _loadTheme();
  }

  static const _boxName = 'theme_box';
  static const _key = 'current_theme';

  Future<void> _loadTheme() async {
    try {
      final box = await Hive.openBox(_boxName);
      final savedTheme = box.get(_key) as String?;

      switch (savedTheme) {
        case 'dark':
          state = ThemeMode.dark;
          break;
        case 'light':
          state = ThemeMode.light;
          break;
        default:
          state = ThemeMode.light;
      }
    } catch (_) {
      state = ThemeMode.light;
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    final mode =
        isDark ? ThemeMode.dark : ThemeMode.light;

    state = mode;

    try {
      final box = await Hive.openBox(_boxName);
      await box.put(_key, isDark ? 'dark' : 'light');
    } catch (_) {}
  }
}