import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String LAST_CITY_KEY = 'last_city';

  Future<void> saveLastCity(String cityName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(LAST_CITY_KEY, cityName);
  }

  Future<String?> getLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(LAST_CITY_KEY);
  }
}