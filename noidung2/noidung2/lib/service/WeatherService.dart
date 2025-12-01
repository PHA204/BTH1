import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/Weather.dart';
class WeatherService {
  final String apiKey = '5f3c8e9eefb49a9aa30283c68e30139c';
  final String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  Future<Weather> getWeather(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?q=$cityName&appid=$apiKey&units=metric&lang=vi'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Weather.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('Không tìm thấy thành phố');
      } else {
        throw Exception('Lỗi khi tải dữ liệu thời tiết');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: ${e.toString()}');
    }
  }
}