import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppLockService {
  static const _storage = FlutterSecureStorage();

  static const _pinKey = 'app_lock_pin';
  static const _enabledKey = 'app_lock_enabled';

  /// Check if app lock is enabled
  static Future<bool> isLockEnabled() async {
    final value = await _storage.read(key: _enabledKey);
    return value == 'true';
  }

  /// Enable app lock
  static Future<void> enableLock() async {
    await _storage.write(key: _enabledKey, value: 'true');
  }

  /// Disable app lock
  static Future<void> disableLock() async {
    await _storage.write(key: _enabledKey, value: 'false');
    await _storage.delete(key: _pinKey);
  }

  /// Save PIN
  static Future<void> savePin(String pin) async {
    await _storage.write(key: _pinKey, value: pin);
    await enableLock();
  }

  /// Verify PIN
  static Future<bool> verifyPin(String enteredPin) async {
    final storedPin = await _storage.read(key: _pinKey);
    return storedPin == enteredPin;
  }
}
