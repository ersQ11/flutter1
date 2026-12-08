import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    required this._city,
    this._hostOverride,
  });

  static const darkKey = 'darkMode';
  static const cityKey = 'cityFilter';
  static const hostKey = 'developerApiHost';

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _hostOverride;

  bool get dark => _dark;
  String? get city => _city;
  String? get hostOverride => _hostOverride;

  Future<void> setHostOverride(String? value) async {
    if (value == null) {
      await _prefs.remove(hostKey);
    } else {
      await _prefs.setString(hostKey, value);
    }
    _hostOverride = value;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _prefs.setBool(darkKey, value);
  }

  Future<void> setCity(String? value) async {
    _city = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove(cityKey);
    } else {
      await _prefs.setString(cityKey, value);
    }
  }
}
