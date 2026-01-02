import 'package:shared_preferences/shared_preferences.dart';

class PrefsHelper {
  static Future<SharedPreferences?> _getInstance() async {
    int retries = 3;
    int delay = 100;
    
    while (retries > 0) {
      try {
        await Future.delayed(Duration(milliseconds: delay));
        return await SharedPreferences.getInstance();
      } catch (e) {
        retries--;
        if (retries == 0) {
          return null;
        }
        delay *= 2;
      }
    }
    return null;
  }

  static Future<bool> getBool(String key, {bool defaultValue = false}) async {
    try {
      final prefs = await _getInstance();
      if (prefs == null) return defaultValue;
      return prefs.getBool(key) ?? defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  static Future<bool> setBool(String key, bool value) async {
    int retries = 3;
    int delay = 200;
    
    while (retries > 0) {
      try {
        await Future.delayed(Duration(milliseconds: delay));
        final prefs = await SharedPreferences.getInstance();
        return await prefs.setBool(key, value);
      } catch (e) {
        retries--;
        if (retries == 0) {
          return false;
        }
        delay *= 2;
      }
    }
    return false;
  }

  static Future<String?> getString(String key) async {
    try {
      final prefs = await _getInstance();
      if (prefs == null) return null;
      return prefs.getString(key);
    } catch (e) {
      return null;
    }
  }

  static Future<bool> setString(String key, String value) async {
    int retries = 3;
    int delay = 200;
    
    while (retries > 0) {
      try {
        await Future.delayed(Duration(milliseconds: delay));
        final prefs = await SharedPreferences.getInstance();
        return await prefs.setString(key, value);
      } catch (e) {
        retries--;
        if (retries == 0) {
          return false;
        }
        delay *= 2;
      }
    }
    return false;
  }

  static Future<bool> remove(String key) async {
    try {
      final prefs = await _getInstance();
      if (prefs == null) return false;
      return await prefs.remove(key);
    } catch (e) {
      return false;
    }
  }
}
