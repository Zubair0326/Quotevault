import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  late SharedPreferences _prefs;

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // Theme
  String getThemeMode() => _prefs.getString('theme_mode') ?? 'system';
  Future<bool> setThemeMode(String mode) => _prefs.setString('theme_mode', mode);

  // Accent Color
  String getAccentColor() => _prefs.getString('accent_color') ?? 'blue';
  Future<bool> setAccentColor(String color) => _prefs.setString('accent_color', color);

  // Font Size
  String getFontSize() => _prefs.getString('font_size') ?? 'medium';
  Future<bool> setFontSize(String size) => _prefs.setString('font_size', size);

  // Notification Time
  int getNotificationHour() => _prefs.getInt('notification_hour') ?? 9;
  int getNotificationMinute() => _prefs.getInt('notification_minute') ?? 0;
  Future<bool> setNotificationTime(int hour, int minute) async {
    await _prefs.setInt('notification_hour', hour);
    return _prefs.setInt('notification_minute', minute);
  }

  // Daily Quote
  String? getDailyQuoteId() => _prefs.getString('daily_quote_id');
  String? getDailyQuoteDate() => _prefs.getString('daily_quote_date');
  Future<bool> setDailyQuote(String quoteId, String date) async {
    await _prefs.setString('daily_quote_id', quoteId);
    return _prefs.setString('daily_quote_date', date);
  }

  // Onboarding
  bool hasSeenOnboarding() => _prefs.getBool('seen_onboarding') ?? false;
  Future<bool> setSeenOnboarding() => _prefs.setBool('seen_onboarding', true);

  // Clear all data
  Future<bool> clearAll() => _prefs.clear();
}