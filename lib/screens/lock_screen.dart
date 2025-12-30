import 'package:flutter/material.dart';
import '../services/app_lock_service.dart';
import '../services/biometric_auth_service.dart';

class LockScreen extends StatefulWidget {
  final bool isSettingPin; // true = set new pin, false = verify pin

  const LockScreen({
    super.key,
    required this.isSettingPin,
  });

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final List<int> _pin = [];
  bool _error = false;

  void _addDigit(int digit) {
    if (_pin.length < 4) {
      setState(() {
        _pin.add(digit);
        _error = false;
      });

      if (_pin.length == 4) {
        _handlePinComplete();
      }
    }
  }

  void _removeDigit() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin.removeLast();
        _error = false;
      });
    }
  }

  Future<void> _handlePinComplete() async {
    final enteredPin = _pin.join();

    if (widget.isSettingPin) {
      // 🔐 SAVE PIN
      await AppLockService.savePin(enteredPin);
      Navigator.pop(context, true);
    } else {
      // 🔓 VERIFY PIN
      final isValid =
      await AppLockService.verifyPin(enteredPin);

      if (isValid) {
        Navigator.pop(context, true);
      } else {
        setState(() {
          _pin.clear();
          _error = true;
        });
      }
    }
  }

  // 🔐 FORGOT PIN → DEVICE AUTH
  Future<void> _forgotPin() async {
    final authenticated =
    await BiometricAuthService.authenticate();

    if (!authenticated) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Authentication failed"),
        ),
      );
      return;
    }

    // Allow PIN reset
    final success = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const LockScreen(isSettingPin: true),
      ),
    );

    if (success == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("PIN reset successfully"),
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(height: 40),

            // 🔐 TITLE
            Column(
              children: [
                Icon(
                  Icons.lock,
                  size: 60,
                  color: Colors.green,
                ),
                const SizedBox(height: 16),
                Text(
                  "Family Docs",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.isSettingPin
                      ? "Set 4-digit PIN"
                      : "Enter PIN",
                  style: TextStyle(
                    fontSize: 16,
                    color: textColor.withOpacity(0.6),
                  ),
                ),
                if (_error)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      "Wrong PIN. Try again",
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 14,
                      ),
                    ),
                  ),
              ],
            ),

            // 🔢 PIN DOTS
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return Container(
                  margin: const EdgeInsets.all(8),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < _pin.length
                        ? Colors.green
                        : Colors.grey.shade400,
                  ),
                );
              }),
            ),

            // 🔢 KEYPAD
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  for (var row in [
                    [1, 2, 3],
                    [4, 5, 6],
                    [7, 8, 9],
                  ])
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                      children: row
                          .map(
                            (num) => _KeyButton(
                          number: num,
                          onTap: () => _addDigit(num),
                          isDark: isDark,
                        ),
                      )
                          .toList(),
                    ),
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly,
                    children: [
                      const SizedBox(width: 60),
                      _KeyButton(
                        number: 0,
                        onTap: () => _addDigit(0),
                        isDark: isDark,
                      ),
                      IconButton(
                        icon: const Icon(Icons.backspace),
                        color: textColor,
                        onPressed: _removeDigit,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 🔑 FORGOT PIN (only when verifying)
            if (!widget.isSettingPin)
              TextButton(
                onPressed: _forgotPin,
                child: const Text("Forgot PIN?"),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// 🔘 KEYPAD BUTTON
class _KeyButton extends StatelessWidget {
  final int number;
  final VoidCallback onTap;
  final bool isDark;

  const _KeyButton({
    required this.number,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          padding: const EdgeInsets.all(20),
          backgroundColor:
          isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          foregroundColor:
          isDark ? Colors.white : Colors.black,
        ),
        onPressed: onTap,
        child: Text(
          number.toString(),
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
