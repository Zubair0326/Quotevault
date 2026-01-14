import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/theme_service.dart';
import '../../../services/notification_service.dart';

class SettingsController extends GetxController {
  final ThemeService _themeService = Get.find();
  final NotificationService _notificationService = Get.find();

  final selectedThemeMode = Rx<ThemeMode>(ThemeMode.system);
  final selectedAccentColor = 'blue'.obs;
  final selectedFontSize = 'medium'.obs;
  final notificationTime = const TimeOfDay(hour: 9, minute: 0).obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  void _loadSettings() {
    selectedThemeMode.value = _themeService.themeMode;
    selectedAccentColor.value = _themeService.accentColor;
    selectedFontSize.value = _themeService.fontSize;
  }

  Future<void> changeThemeMode(ThemeMode mode) async {
    selectedThemeMode.value = mode;
    await _themeService.changeThemeMode(mode);
  }

  Future<void> changeAccentColor(String color) async {
    selectedAccentColor.value = color;
    await _themeService.changeAccentColor(color);
  }

  Future<void> changeFontSize(String size) async {
    selectedFontSize.value = size;
    await _themeService.changeFontSize(size);
  }

  Future<void> changeNotificationTime(TimeOfDay time) async {
    notificationTime.value = time;
    await _notificationService.scheduleDailyQuoteNotification(
      time.hour,
      time.minute,
    );
    Get.snackbar('Success', 'Notification time updated');
  }

  Future<void> pickNotificationTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: notificationTime.value,
    );

    if (time != null) {
      await changeNotificationTime(time);
    }
  }
}