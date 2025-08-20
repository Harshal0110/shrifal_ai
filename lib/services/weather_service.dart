// services/weather_service.dart

import 'package:http/http.dart' as http;

class WeatherService {
  static Future<String> fetchWeather({String city = "Pune"}) async {
    final url = Uri.parse("https://wttr.in/$city?format=3");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return response.body.trim(); // e.g., "Pune: 🌤 +30°C"
      } else {
        return "Unable to fetch weather (code: ${response.statusCode})";
      }
    } catch (e) {
      return "Weather service error: $e";
    }
  }
}
