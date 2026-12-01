import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfigProvider extends ChangeNotifier {
  static const String _langKey = 'currentLang';

  final SharedPreferences _prefs;
  late String _language;

  ConfigProvider(this._prefs) {
    _language = _prefs.getString(_langKey) ?? 'en';
  }

  String get currentLanguage => _language;

  Future<void> setLanguage(String newLang) async {
    if (_language == newLang) return;
    _language = newLang;
    await _prefs.setString(_langKey, newLang);
    notifyListeners();
  }
}
