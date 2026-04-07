import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:slackwatch/app_states.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import 'tray_manager_service.dart';
import 'idle_detector_service.dart';
import 'settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize window manager
  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(480, 580),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: true,
    titleBarStyle: TitleBarStyle.hidden,
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.hide();
  });

  // Initialize local notifier
  await localNotifier.setup(appName: 'SlackWatch');

  // Load preferences
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppState(prefs),
        ),
      ],
      child: const SlackWatchApp(),
    ),
  );
}

class SlackWatchApp extends StatefulWidget {
  const SlackWatchApp({super.key});

  @override
  State<SlackWatchApp> createState() => _SlackWatchAppState();
}

class _SlackWatchAppState extends State<SlackWatchApp> with TrayListener {
  late TrayManagerService _trayService;
  late IdleDetectorService _idleService;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    trayManager.addListener(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final appState = context.read<AppState>();

      _trayService = TrayManagerService(appState: appState, navigatorKey: _navigatorKey);
      await _trayService.init();

      _idleService = IdleDetectorService(
        appState: appState,
      );

      _idleService.start();

      if (appState.isFirstLaunch) {
        await Future.delayed(const Duration(milliseconds: 300));

        _trayService.openSettings(); // No context needed now

        appState.markLaunched();
      }
    });
  }

  @override
  void dispose() {
    trayManager.removeListener(this);
    _idleService.stop();
    super.dispose();
  }

  @override
  void onTrayIconMouseDown() {
    _trayService.openSettings();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    final appState = context.read<AppState>();
    if (menuItem.key == 'open_settings') {
      _trayService.openSettings();
    } else if (menuItem.key == 'test_now') {
      _idleService.triggerNow();
    } else if (menuItem.key == 'quit') {
      appState.quit();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'SlackWatch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1C1C1E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF30D158),
          surface: Color(0xFF2C2C2E),
          onSurface: Colors.white,
        ),
        fontFamily: '.AppleSystemUIFont',
      ),
      home: const SettingsScreen(), // No main window; tray app only
    );
  }
}