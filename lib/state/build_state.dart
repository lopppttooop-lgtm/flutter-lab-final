import 'package:flutter/material.dart';

import '../models/pc_component.dart';
import '../services/component_repository.dart';
import '../services/settings_service.dart';

/// Shared application state using ChangeNotifier.
/// Ensures List, Detail, and Form screens always stay in sync after CRUD ops,
/// and persists user preferences via SettingsService.
class BuildState extends ChangeNotifier {
  BuildState({
    required this._repository,
    required this._settingsService,
  });

  final ComponentRepository _repository;
  final SettingsService _settingsService;

  List<PcComponent> _components = <PcComponent>[];
  ThemeMode _themeMode = ThemeMode.system;
  ComponentCategory? _selectedCategory;
  bool _sortAlphabetically = false;
  int _nextLocalId = 101;

  int get totalCount => _components.length;
  ThemeMode get themeMode => _themeMode;
  ComponentCategory? get selectedCategory => _selectedCategory;
  bool get sortAlphabetically => _sortAlphabetically;

  List<PcComponent> get visibleComponents {
    Iterable<PcComponent> filtered = _components;
    if (_selectedCategory != null) {
      filtered = filtered.where(
        (PcComponent item) => item.category == _selectedCategory,
      );
    }
    final List<PcComponent> result = filtered.toList();
    if (_sortAlphabetically) {
      result.sort(
        (PcComponent a, PcComponent b) =>
            a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    }
    return List<PcComponent>.unmodifiable(result);
  }

  Future<void> loadSavedSettings() async {
    _themeMode = await _settingsService.loadThemeMode();
    _selectedCategory = await _settingsService.loadSelectedCategory();
    _sortAlphabetically = await _settingsService.loadSortAlphabetically();
    notifyListeners();
  }

  Future<void> toggleTheme(bool isCurrentlyDark) async {
    _themeMode = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _settingsService.saveThemeMode(_themeMode);
  }

  Future<void> setCategoryFilter(ComponentCategory? category) async {
    _selectedCategory = category;
    notifyListeners();
    await _settingsService.saveSelectedCategory(category);
  }

  Future<void> toggleSortOrder() async {
    _sortAlphabetically = !_sortAlphabetically;
    notifyListeners();
    await _settingsService.saveSortAlphabetically(_sortAlphabetically);
  }

  /// READ (GET list) via ComponentRepository.
  Future<List<PcComponent>> loadComponents({bool simulateError = false}) async {
    if (simulateError) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      throw Exception('Network request failed. Please tap Retry to try again.');
    }

    final List<PcComponent> fetched = await _repository.fetchComponents();
    _components = fetched;
    notifyListeners();
    return visibleComponents;
  }

  /// READ (GET one) via ComponentRepository.
  /// Preserves local edits/additions since JSONPlaceholder is a stateless test API.
  Future<PcComponent> fetchComponentDetail(PcComponent fallback) async {
    try {
      final PcComponent remote =
          await _repository.fetchComponentById(fallback.id);
      final PcComponent? local = findById(fallback.id);
      return local ?? remote;
    } catch (_) {
      return findById(fallback.id) ?? fallback;
    }
  }

  /// CREATE (POST) via ComponentRepository and sync shared state.
  Future<PcComponent> addComponent({
    required String name,
    required String specs,
    required ComponentCategory category,
  }) async {
    final PcComponent draft = PcComponent(
      id: 0,
      name: name,
      specs: specs,
      category: category,
    );

    final PcComponent created = await _repository.createComponent(draft);
    final int uniqueId =
        _components.any((PcComponent c) => c.id == created.id) || created.id <= 0
            ? _nextLocalId++
            : created.id;

    final PcComponent saved = created.copyWith(
      id: uniqueId,
      name: name,
      specs: specs,
      category: category,
    );

    _components.insert(0, saved);
    notifyListeners();
    return saved;
  }

  /// UPDATE (PUT) via ComponentRepository and sync shared state.
  Future<PcComponent> updateComponent(PcComponent updated) async {
    try {
      await _repository.updateComponent(updated);
    } catch (_) {
      // JSONPlaceholder returns HTTP 500 for locally created IDs > 100.
      if (updated.id <= 100) {
        rethrow;
      }
    }

    final int index =
        _components.indexWhere((PcComponent c) => c.id == updated.id);
    if (index != -1) {
      _components[index] = updated;
      notifyListeners();
    }
    return updated;
  }

  /// DELETE (DELETE) via ComponentRepository and sync shared state.
  Future<void> deleteComponent(int id) async {
    await _repository.deleteComponent(id);
    _components.removeWhere((PcComponent c) => c.id == id);
    notifyListeners();
  }

  /// Clears list locally (helps test/capture Empty State cleanly).
  void clearAllComponents() {
    _components.clear();
    notifyListeners();
  }

  PcComponent? findById(int id) {
    for (final PcComponent item in _components) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}