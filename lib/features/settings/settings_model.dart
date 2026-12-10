import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User settings backed by shared_preferences. Created from an instance
/// loaded before runApp, so the first frame already has the right theme.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs);

  static const _darkKey = 'dark_mode';
  static const _regionKey = 'default_region';
  static const _photoKey = 'photo_path';

  static const regions = ['Africa', 'Americas', 'Asia', 'Europe', 'Oceania'];

  final SharedPreferences _prefs;

  bool get darkMode => _prefs.getBool(_darkKey) ?? false;

  /// Null means "all regions".
  String? get defaultRegion => _prefs.getString(_regionKey);

  String? get photoPath => _prefs.getString(_photoKey);

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(_darkKey, value);
    notifyListeners();
  }

  Future<void> setDefaultRegion(String? region) async {
    if (region == null) {
      await _prefs.remove(_regionKey);
    } else {
      await _prefs.setString(_regionKey, region);
    }
    notifyListeners();
  }

  Future<void> setPhotoPath(String path) async {
    await _prefs.setString(_photoKey, path);
    notifyListeners();
  }
}
