import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LanguageService {
  static final ValueNotifier<Locale> localeNotifier =
  ValueNotifier(const Locale('en'));

  static const _storage = FlutterSecureStorage();
  static const _key = 'app_language';

  /// Load saved language
  static Future<void> loadLanguage() async {
    final code = await _storage.read(key: _key) ?? 'en';
    localeNotifier.value = Locale(code);
  }

  /// Set Telugu / English
  static Future<void> setTelugu(bool enabled) async {
    final code = enabled ? 'te' : 'en';
    await _storage.write(key: _key, value: code);
    localeNotifier.value = Locale(code);
  }

  static bool isTelugu() {
    return localeNotifier.value.languageCode == 'te';
  }
}
