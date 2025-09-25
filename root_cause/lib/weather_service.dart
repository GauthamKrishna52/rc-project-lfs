import 'dart:convert';
import 'package:http/http.dart' as http;

/// A service dedicated to fetching live weather data.
class WeatherService {
  // --- API DETAILS - IMPORTANT! Using the same key from WeatherDetailScreen ---
  static const String _apiKey = 'YOUR_API_KEY'; // From WeatherDetailScreen
  static const String _location = '9.15,76.53'; // Pallippad, Kerala

  /// Fetches the current temperature and humidity.
  /// Returns a Map with 'temperature' and 'humidity' on success.
  /// Throws an exception on failure.
  Future<Map<String, double>> getCurrentWeather() async {
    final url = Uri.parse(
        'https://api.weatherapi.com/v1/current.json?key=$_apiKey&q=$_location');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final double temperature = data['current']['temp_c'];
        final double humidity = data['current']['humidity'].toDouble();
        return {'temperature': temperature, 'humidity': humidity};
      } else {
        // Handle API errors (e.g., invalid key, location not found)
        final errorBody = json.decode(response.body);
        throw Exception(
            'Weather API Error: ${errorBody['error']['message'] ?? 'Unknown Error'}');
      }
    } catch (e) {
      // Handle network errors or other exceptions
      throw Exception('Failed to fetch weather data. Check your connection.');
    }
  }
}

