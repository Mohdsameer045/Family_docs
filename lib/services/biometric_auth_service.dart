import 'package:local_auth/local_auth.dart';

class BiometricAuthService {
  static final LocalAuthentication _auth = LocalAuthentication();

  static Future<bool> authenticate() async {
    try {
      final bool isSupported = await _auth.isDeviceSupported();

      if (!isSupported) return false;

      return await _auth.authenticate(
        localizedReason: 'Authenticate to reset App PIN',
        options: const AuthenticationOptions(
          biometricOnly: false, // ✅ allow device PIN also
          stickyAuth: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}
