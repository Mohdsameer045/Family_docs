import 'package:flutter/material.dart';
import '../services/app_lock_service.dart';
import '../services/theme_service.dart';
import 'lock_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool lockEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final enabled = await AppLockService.isLockEnabled();
    if (mounted) {
      setState(() => lockEnabled = enabled);
    }
  }

  Future<void> _toggleLock(bool value) async {
    if (value) {
      // 🔐 ENABLE → SET PIN
      final success = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => const LockScreen(isSettingPin: true),
        ),
      );

      if (success == true && mounted) {
        setState(() => lockEnabled = true);
      }
    } else {
      // 🔓 DISABLE → VERIFY PIN
      final verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => const LockScreen(isSettingPin: false),
        ),
      );

      if (verified == true) {
        await AppLockService.disableLock();

        if (mounted) {
          setState(() => lockEnabled = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("App lock disabled"),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Settings",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🌗 DARK MODE TOGGLE (FIXED ✅)
          Card(
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: ThemeService.themeNotifier,
              builder: (context, mode, _) {
                final isDark = mode == ThemeMode.dark;

                return SwitchListTile(
                  title: const Text("Dark Mode"),
                  subtitle: const Text("Enable dark theme"),
                  value: isDark, // ✅ ALWAYS CORRECT
                  onChanged: (value) {
                    ThemeService.setDarkMode(value);
                  },
                  secondary: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // 🔐 APP LOCK TOGGLE
          Card(
            child: SwitchListTile(
              title: const Text("App Lock"),
              subtitle: const Text("Enable or disable app lock"),
              value: lockEnabled,
              onChanged: _toggleLock,
              secondary: const Icon(Icons.lock),
            ),
          ),

          const SizedBox(height: 12),

          // 🔑 CHANGE PIN (only if lock enabled)
          if (lockEnabled)
            Card(
              child: ListTile(
                leading: const Icon(Icons.lock_reset),
                title: const Text("Change App PIN"),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () async {
                  final verified = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const LockScreen(isSettingPin: false),
                    ),
                  );

                  if (verified != true) return;

                  final updated = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const LockScreen(isSettingPin: true),
                    ),
                  );

                  if (updated == true && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("PIN updated successfully"),
                      ),
                    );
                  }
                },
              ),
            ),

          const SizedBox(height: 24),

          const Center(
            child: Text(
              "Family Docs",
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
