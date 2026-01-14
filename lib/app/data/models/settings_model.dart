import 'package:flutter/material.dart';

class SettingsModel {
  final ThemeMode themeMode;
  final String accentColor;
  final String fontSize;
  final TimeOfDay notificationTime;

  SettingsModel({
    this.themeMode = ThemeMode.system,
    this.accentColor = 'blue',
    this.fontSize = 'medium',
    this.notificationTime = const TimeOfDay(hour: 9, minute: 0),
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    ThemeMode mode = ThemeMode.system;
    if (json['theme_mode'] == 'light') mode = ThemeMode.light;
    if (json['theme_mode'] == 'dark') mode = ThemeMode.dark;

    TimeOfDay time = const TimeOfDay(hour: 9, minute: 0);
    if (json['notification_time'] != null) {
      final parts = json['notification_time'].toString().split(':');
      time = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }

    return SettingsModel(
      themeMode: mode,
      accentColor: json['accent_color'] ?? 'blue',
      fontSize: json['font_size'] ?? 'medium',
      notificationTime: time,
    );
  }

  Map<String, dynamic> toJson() {
    String themeModeStr = 'system';
    if (themeMode == ThemeMode.light) themeModeStr = 'light';
    if (themeMode == ThemeMode.dark) themeModeStr = 'dark';

    return {
      'theme_mode': themeModeStr,
      'accent_color': accentColor,
      'font_size': fontSize,
      'notification_time': '${notificationTime.hour.toString().padLeft(2, '0')}:${notificationTime.minute.toString().padLeft(2, '0')}:00',
    };
  }

  SettingsModel copyWith({
    ThemeMode? themeMode,
    String? accentColor,
    String? fontSize,
    TimeOfDay? notificationTime,
  }) {
    return SettingsModel(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      fontSize: fontSize ?? this.fontSize,
      notificationTime: notificationTime ?? this.notificationTime,
    );
  }
}