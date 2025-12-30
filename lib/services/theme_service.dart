import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemeService {
  static const _storage = FlutterSecureStorage();
  static const _themeKey = 'dark_mode_enabled';

  static final ValueNotifier<ThemeMode> themeNotifier =
  ValueNotifier(ThemeMode.light);

  /// Load saved theme
  static Future<void> loadTheme() async {
    final value = await _storage.read(key: _themeKey);
    if (value == 'true') {
      themeNotifier.value = ThemeMode.dark;
    } else {
      themeNotifier.value = ThemeMode.light;
    }
  }

  /// Toggle theme
  static Future<void> setDarkMode(bool enabled) async {
    await _storage.write(
      key: _themeKey,
      value: enabled.toString(),
    );
    themeNotifier.value =
    enabled ? ThemeMode.dark : ThemeMode.light;
  }

  static bool isDarkMode() {
    return themeNotifier.value == ThemeMode.dark;
  }
}
