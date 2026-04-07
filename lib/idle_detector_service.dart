import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:local_notifier/local_notifier.dart';
import 'package:slackwatch/app_states.dart';
import 'package:url_launcher/url_launcher.dart';

import 'internet_checker.dart';
import 'audio_service.dart';

class IdleDetectorService {
  final AppState appState;

  Timer? _timer;
  bool _hasTriggered = false;
  bool _wasIdle = false;

  static const _pollInterval = Duration(seconds: 20);

  IdleDetectorService({required this.appState});

  void start() {
    _timer = Timer.periodic(_pollInterval, (_) => _check());
  }

  void stop() {
    _timer?.cancel();
  }

  Future<void> _check() async {
    final idleSeconds = await _getIdleSeconds();
    if (idleSeconds == null) return;

    final thresholdSeconds = appState.idleDurationMinutes * 60;

    if (idleSeconds >= thresholdSeconds) {
      _wasIdle = true;
      appState.setIdleStatus(IdleStatus.idleDetected);

      if (!_hasTriggered) {
        _hasTriggered = true;
        await _trigger();
      }
    } else {
      if (_wasIdle) {
        _hasTriggered = false;
        _wasIdle = false;
      }
      appState.setIdleStatus(IdleStatus.watching);
    }
  }

  Future<int?> _getIdleSeconds() async {
    try {
      final result = await Process.run(
        'bash',
        [
          '-c',
          r"ioreg -c IOHIDSystem | grep HIDIdleTime | awk '{print $NF}'",
        ],
      );
      final raw = result.stdout.toString().trim();
      if (raw.isEmpty) return null;
      final nanoseconds = int.tryParse(raw);
      if (nanoseconds == null) return null;
      return nanoseconds ~/ 1000000000;
    } catch (_) {
      return null;
    }
  }

  Future<void> triggerNow() async {
    if (_hasTriggered) return;
    _hasTriggered = true;
    appState.setIdleStatus(IdleStatus.triggered);
    await _trigger();
    await Future.delayed(const Duration(seconds: 3));
    _hasTriggered = false;
    appState.setIdleStatus(IdleStatus.watching);
  }

  Future<void> _trigger() async {
    appState.setIdleStatus(IdleStatus.triggered);

    final notification = LocalNotification(
      title: 'Caught you slacking! 😤',
      body: 'Hope that YouTube break was worth it.',
    );
    await notification.show();

    final hasInternet = await InternetChecker.check();

    if (hasInternet && appState.youtubeUrls.isNotEmpty) {
      final urls = appState.youtubeUrls;
      final randomUrl = urls[Random().nextInt(urls.length)];
      final uri = Uri.tryParse(randomUrl);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      appState.showToast('Distraction launched! 🎬');
    } else {
      await AudioService.playAlert(customPath: appState.customSoundPath);
      appState.showToast(
        hasInternet
            ? 'No URLs set! Add some videos, slacker. 🔊'
            : 'No internet! Playing sound instead. 🔊',
      );
    }
  }
}