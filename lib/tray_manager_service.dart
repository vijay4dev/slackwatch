import 'package:flutter/material.dart';
import 'package:slackwatch/app_states.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

class TrayManagerService {
  final AppState appState;
  final GlobalKey<NavigatorState> navigatorKey;

  TrayManagerService({required this.appState, required this.navigatorKey});

  Future<void> init() async {
    await trayManager.setIcon('assets/images/tray_icon.png');
    await trayManager.setToolTip("I'm watching you 👀");
    await _buildMenu();
  }

  Future<void> _buildMenu() async {
    final menu = Menu(
      items: [
        MenuItem(
          key: 'app_title',
          label: '👀 SlackWatch',
          disabled: true,
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'open_settings',
          label: 'Open Settings',
        ),
        MenuItem(
          key: 'test_now',
          label: 'Test Now',
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'quit',
          label: 'Quit SlackWatch',
        ),
      ],
    );
    await trayManager.setContextMenu(menu);
  }

  void openSettings() async {
    final isVisible = await windowManager.isVisible();
    if (isVisible) {
      await windowManager.hide();
    } else {
      await windowManager.show();
      await windowManager.focus();
    }
  }
}