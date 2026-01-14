import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'storage_service.dart';

class ThemeService extends GetxService {
  final _storage = Get.find<StorageService>();
  final _themeMode = Rx<ThemeMode>(ThemeMode.system);
  final _accentColor = 'blue'.obs;
  final _fontSize = 'medium'.obs;

  ThemeMode get themeMode => _themeMode.value;
  String get accentColor => _accentColor.value;
  String get fontSize => _fontSize.value;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  void _loadSettings() {
    final themeModeStr = _storage.getThemeMode();
    _themeMode.value = _getThemeModeFromString(themeModeStr);
    _accentColor.value = _storage.getAccentColor();
    _fontSize.value = _storage.getFontSize();
  }

  ThemeMode _getThemeModeFromString(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _getStringFromThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      default:
        return 'system';
    }
  }

  Future<void> changeThemeMode(ThemeMode mode) async {
    _themeMode.value = mode;
    await _storage.setThemeMode(_getStringFromThemeMode(mode));
    Get.changeThemeMode(mode);
  }

  Future<void> changeAccentColor(String color) async {
    _accentColor.value = color;
    await _storage.setAccentColor(color);
  }

  Future<void> changeFontSize(String size) async {
    _fontSize.value = size;
    await _storage.setFontSize(size);
  }

  Color getAccentColorValue() {
    switch (_accentColor.value) {
      case 'blue':
        return Colors.blue;
      case 'purple':
        return Colors.purple;
      case 'green':
        return Colors.green;
      case 'orange':
        return Colors.orange;
      case 'pink':
        return Colors.pink;
      default:
        return Colors.blue;
    }
  }

  double getFontSizeValue() {
    switch (_fontSize.value) {
      case 'small':
        return 16.0;
      case 'large':
        return 22.0;
      default:
        return 18.0;
    }
  }
}