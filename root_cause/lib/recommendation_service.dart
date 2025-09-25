import 'dart:convert';
import 'package:http/http.dart' as http;
import 'farm_data.dart';
import 'weather_service.dart';

/// A service to communicate with the crop recommendation AI model.
class RecommendationService {
  // The local URL for your AI model's API endpoint.
  final String _apiUrl = "http://YOUR_API_KEY/recommend_crop/";
  final WeatherService _weatherService = WeatherService();

  /// Gets a crop recommendation from the AI model.
  Future<String> getRecommendation(FarmData farmData) async {
    try {
      // 1. Fetch live weather data first.
      final weatherData = await _weatherService.getCurrentWeather();
      final double temperature = weatherData['temperature']!;
      final double humidity = weatherData['humidity']!;

      // 2. Prepare the payload for the AI model.
      final payload = {
        "n": farmData.nValue ?? 0,
        "p": farmData.pValue ?? 0,
        "k": farmData.kValue ?? 0,
        "temperature": temperature,
        "humidity": humidity,
        "ph": farmData.phValue ?? 0,
        "rainfall": (farmData.rainfallPercentage ?? 0) * 2.5,
        "fertility_impact": farmData.fertilityImpact ?? "low",
        "land_hectares": farmData.landHectares ?? 0.1
      };

      // 3. Send the POST request to the model's API.
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      );

      // 4. Process the response.
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        
        print('AI MODEL RESPONSE: $responseBody'); 
        
        // --- THIS IS THE FIX ---
        // We now look inside the 'top_recommendation' object for the 'crop' key.
        final topRec = responseBody['top_recommendation'];
        if (topRec != null && topRec['crop'] != null) {
          return topRec['crop'];
        } else {
          return 'Could not determine crop';
        }
      } else {
        throw Exception('AI Model Error: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('Error getting recommendation: $e');
      throw Exception('Failed to get recommendation. Please try again.');
    }
  }
}

