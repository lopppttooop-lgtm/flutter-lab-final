import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pc_component.dart';

/// Local persistence layer using shared_preferences.
/// All reads and writes are wrapped in try/catch with safe fallbacks.
class SettingsService {
  static const String _themeModeKey = 'pc_tracker_theme_mode';
  static const String _selectedCategoryKey = 'pc_tracker_last_category';
  static const String _sortAlphabeticallyKey = 'pc_tracker_sort_az';

  Future<ThemeMode> loadThemeMode() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? stored = prefs.getString(_themeModeKey);
      switch (stored) {
        case 'dark':
          return ThemeMode.dark;
        case 'light':
          return ThemeMode.light;
        default:
          return ThemeMode.system;
      }
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String value = switch (mode) {
        ThemeMode.dark => 'dark',
        ThemeMode.light => 'light',
        ThemeMode.system => 'system',
      };
      await prefs.setString(_themeModeKey, value);
    } catch (_) {
      // Ignore storage errors gracefully.
    }
  }

  Future<ComponentCategory?> loadSelectedCategory() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? stored = prefs.getString(_selectedCategoryKey);
      return ComponentCategory.fromStorageName(stored);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSelectedCategory(ComponentCategory? category) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_selectedCategoryKey, category?.name ?? 'all');
    } catch (_) {
      // Ignore storage errors gracefully.
    }
  }

  Future<bool> loadSortAlphabetically() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_sortAlphabeticallyKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveSortAlphabetically(bool sortAZ) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_sortAlphabeticallyKey, sortAZ);
    } catch (_) {
      // Ignore storage errors gracefully.
    }
  }
}