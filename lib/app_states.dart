import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum IdleStatus { watching, idleDetected, triggered }

class AppState extends ChangeNotifier {
  final SharedPreferences _prefs;

  IdleStatus _idleStatus = IdleStatus.watching;
  int _idleDurationMinutes = 5;
  List<String> _youtubeUrls = [];
  bool _isFirstLaunch = true;
  bool _isSettingsOpen = false;
  String? _lastToastMessage;
  String? _customSoundPath;

  AppState(this._prefs) {
    _load();
  }

  IdleStatus get idleStatus => _idleStatus;
  int get idleDurationMinutes => _idleDurationMinutes;
  List<String> get youtubeUrls => List.unmodifiable(_youtubeUrls);
  bool get isFirstLaunch => _isFirstLaunch;
  bool get isSettingsOpen => _isSettingsOpen;
  String? get lastToastMessage => _lastToastMessage;
  String? get customSoundPath => _customSoundPath;

  void _load() {
    _idleDurationMinutes = _prefs.getInt('idle_duration') ?? 5;
    _youtubeUrls = _prefs.getStringList('youtube_urls') ?? [];
    _isFirstLaunch = _prefs.getBool('has_launched') != true;
    _customSoundPath = _prefs.getString('custom_sound_path');
  }

  void markLaunched() {
    _isFirstLaunch = false;
    _prefs.setBool('has_launched', true);
    notifyListeners();
  }

  void setCustomSoundPath(String? path) {
    _customSoundPath = path;
    if (path != null) {
      _prefs.setString('custom_sound_path', path);
    } else {
      _prefs.remove('custom_sound_path');
    }
    notifyListeners();
  }

  void setIdleDuration(int minutes) {
    _idleDurationMinutes = minutes;
    _prefs.setInt('idle_duration', minutes);
    notifyListeners();
  }

  void addYoutubeUrl(String url) {
    if (!_youtubeUrls.contains(url)) {
      _youtubeUrls.add(url);
      _prefs.setStringList('youtube_urls', _youtubeUrls);
      notifyListeners();
    }
  }

  void removeYoutubeUrl(String url) {
    _youtubeUrls.remove(url);
    _prefs.setStringList('youtube_urls', _youtubeUrls);
    notifyListeners();
  }

  void setIdleStatus(IdleStatus status) {
    _idleStatus = status;
    notifyListeners();
  }

  void setSettingsOpen(bool open) {
    _isSettingsOpen = open;
    notifyListeners();
  }

  void showToast(String message) {
    _lastToastMessage = message;
    notifyListeners();
    Future.delayed(const Duration(seconds: 3), () {
      _lastToastMessage = null;
      notifyListeners();
    });
  }

  void quit() {
    exit(0);
  }
}