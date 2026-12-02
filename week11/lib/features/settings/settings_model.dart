import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, {required this._dark, required this._city});

  static const darkKey = 'darkMode';
  static const cityKey = 'cityFilter';

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;

  bool get dark => _dark;
  String? get city => _city;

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
