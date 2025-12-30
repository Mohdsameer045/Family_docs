import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/lock_screen.dart';
import 'services/app_lock_service.dart';
import 'services/theme_service.dart';

class FamilyDocsApp extends StatelessWidget {
  const FamilyDocsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Family Docs',
          debugShowCheckedModeBanner: false,
          themeMode: mode,

          theme: ThemeData(
            brightness: Brightness.light,
            colorSchemeSeed: Colors.blue,
            useMaterial3: true,
          ),

          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorSchemeSeed: Colors.blue,
            useMaterial3: true,
          ),

          home: const LockGate(),
        );
      },
    );
  }
}

/// 🔐 APP LOCK CONTROLLER (PHONEPE-STYLE – FINAL)
class LockGate extends StatefulWidget {
  const LockGate({super.key});

  /// 🚫 Pause lock during trusted flows
  static bool suspendLock = false;

  /// 🕒 Ignore resume events until this time
  static DateTime? ignoreUntil;

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate>
    with WidgetsBindingObserver {

  bool unlocked = false;
  bool checking = false;
  DateTime? _backgroundTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkLock();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    final now = DateTime.now();

    // 🚫 Ignore trusted resumes (gallery, crop, picker)
    if (LockGate.ignoreUntil != null &&
        now.isBefore(LockGate.ignoreUntil!)) {
      return;
    }

    if (LockGate.suspendLock) return;

    final lockEnabled = await AppLockService.isLockEnabled();
    if (!lockEnabled) return;

    if (state == AppLifecycleState.paused) {
      _backgroundTime = DateTime.now();
    }

    if (state == AppLifecycleState.resumed) {
      if (_backgroundTime == null) return;

      final elapsed =
      DateTime.now().difference(_backgroundTime!);
      _backgroundTime = null;

      // 🔐 Ask PIN only for real background cases
      if (elapsed.inSeconds >= 0) {
        if (mounted) setState(() => unlocked = false);
        _checkLock();
      }
    }
  }

  Future<void> _checkLock() async {
    if (checking) return;
    checking = true;

    final enabled = await AppLockService.isLockEnabled();

    if (!enabled) {
      if (mounted) setState(() => unlocked = true);
      checking = false;
      return;
    }

    final success = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const LockScreen(isSettingPin: false),
      ),
    );

    if (success == true && mounted) {
      setState(() => unlocked = true);
    }

    checking = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!unlocked) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return const HomeScreen();
  }
}
