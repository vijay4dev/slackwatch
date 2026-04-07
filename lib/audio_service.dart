import 'dart:io';
import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> playAlert({String? customPath}) async {
    try {
      if (customPath != null && File(customPath).existsSync()) {
        await _player.play(DeviceFileSource(customPath));
      } else {
        await _player.play(AssetSource('sounds/alert.mp3'));
      }
    } catch (_) {
      // Fallback: use macOS system sound via afplay
      try {
        await Process.run('afplay', ['/System/Library/Sounds/Funk.aiff']);
      } catch (_) {
        // Silently ignore if both fail
      }
    }
  }

  static Future<void> testSound({String? customPath}) async {
    await playAlert(customPath: customPath);
  }
}