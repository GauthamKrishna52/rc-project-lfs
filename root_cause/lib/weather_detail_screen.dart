import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

/*
* =================================================================================
* Root Cause - Detailed Weather Page (Refactored for WeatherAPI.com)
* =================================================================================
*
* This is the updated screen, now using WeatherAPI.com for data.
* It fetches real-time forecast data for Pallippad, Kerala.
*
*/

class WeatherDetailScreen extends StatefulWidget {
  const WeatherDetailScreen({super.key});

  @override
  State<WeatherDetailScreen> createState() => _WeatherDetailScreenState();
}

class _WeatherDetailScreenState extends State<WeatherDetailScreen> {
  // --- STATE VARIABLES ---
  bool _isLoading = true;
  Map<String, dynamic>? _weatherData;
  String? _error;

  // --- API DETAILS - IMPORTANT! REPLACE WITH YOUR WeatherAPI.com KEY ---
  final String _apiKey = 'YOUR_API_KEY'; // 👈 REPLACE THIS!
  final String _location = '9.15,76.53'; // Pallippad, Kerala

  @override
  void initState() {
    super.initState();
    _fetchWeatherData();
  }

  /// Fetches weather data from WeatherAPI.com.
  Future<void> _fetchWeatherData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // WeatherAPI.com uses a different URL structure
      final url = Uri.parse(
          'https://api.weatherapi.com/v1/forecast.json?key=$_apiKey&q=$_location&days=7&aqi=no&alerts=no');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        if (!mounted) return;
        setState(() {
          _weatherData = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        final errorBody = json.decode(response.body);
        throw Exception('Failed to load weather data: ${errorBody['error']['message'] ?? 'Unknown API Error'}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not fetch weather data.\nPlease check your connection and API Key.';
        _isLoading = false;
      });
    }
  }

  /// Returns a background gradient based on the current weather condition.
  LinearGradient _getWeatherBackground() {
    if (_weatherData == null || _weatherData!['current']['is_day'] == 0) {
      // Night or null data
      return const LinearGradient(colors: [Color(0xFF2C3E50), Color(0xFF465A71)], begin: Alignment.topCenter, end: Alignment.bottomCenter);
    }
    
    String conditionText = _weatherData!['current']['condition']['text'].toString().toLowerCase();

    if (conditionText.contains('sunny') || conditionText.contains('clear')) {
      return const LinearGradient(colors: [Color(0xFF4A90E2), Color(0xFF87CEEB)], begin: Alignment.topCenter, end: Alignment.bottomCenter);
    } else if (conditionText.contains('cloudy') || conditionText.contains('overcast')) {
      return const LinearGradient(colors: [Color(0xFF7D7E7D), Color(0xFFBCC1C6)], begin: Alignment.topCenter, end: Alignment.bottomCenter);
    } else if (conditionText.contains('rain') || conditionText.contains('drizzle') || conditionText.contains('showers')) {
      return const LinearGradient(colors: [Color(0xFF576C7A), Color(0xFF8A9BA8)], begin: Alignment.topCenter, end: Alignment.bottomCenter);
    }
    // Default gradient
    return const LinearGradient(colors: [Color(0xFF4A90E2), Color(0xFF87CEEB)], begin: Alignment.topCenter, end: Alignment.bottomCenter);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Weather Forecast'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: _getWeatherBackground()),
        child: SafeArea(
          child: Center(
            child: _buildBodyContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildBodyContent() {
    if (_isLoading) {
      return const CircularProgressIndicator(color: Colors.white);
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18)),
      );
    }
    if (_weatherData != null) {
      return RefreshIndicator(
        onRefresh: _fetchWeatherData,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          children: [
            _buildCurrentWeather(),
            const SizedBox(height: 24),
            _buildHourlyForecast(),
            const SizedBox(height: 24),
            _build7DayForecast(),
          ],
        ),
      );
    }
    return const Text('Something went wrong.', style: TextStyle(color: Colors.white));
  }

  Widget _buildCurrentWeather() {
    final current = _weatherData!['current'];
    final location = _weatherData!['location'];
    
    return Column(
      children: [
        Text('${location['name']}, ${location['region']}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w300, color: Colors.white)),
        const SizedBox(height: 10),
        Text('${current['temp_c'].round()}°C', style: const TextStyle(fontSize: 82, fontWeight: FontWeight.w200, color: Colors.white)),
        Image.network('https:${current['condition']['icon']}', width: 100, height: 100, scale: 0.5),
        Text(current['condition']['text'], style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.w500)),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildWeatherDetailItem('Feels Like', '${current['feelslike_c'].round()}°'),
            _buildWeatherDetailItem('Humidity', '${current['humidity']}%'),
            _buildWeatherDetailItem('Wind', '${current['wind_kph'].round()} km/h'),
          ],
        ),
      ],
    );
  }

  Widget _buildWeatherDetailItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.white70)),
      ],
    );
  }

  Widget _buildHourlyForecast() {
    final hours = _weatherData!['forecast']['forecastday'][0]['hour'] as List;
    final now = DateTime.now();
    // Filter for hours that are in the future
    final futureHours = hours.where((h) => DateTime.parse(h['time']).isAfter(now)).toList();

    return Card(
      color: Colors.white.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TODAY\'S FORECAST', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            const Divider(color: Colors.white30),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: futureHours.length,
                itemBuilder: (context, index) {
                  final item = futureHours[index];
                  final time = DateTime.parse(item['time']);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(DateFormat.j().format(time), style: const TextStyle(color: Colors.white)),
                        Image.network('https:${item['condition']['icon']}', width: 50, height: 50),
                        Text('${item['temp_c'].round()}°', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _build7DayForecast() {
    final daily = _weatherData!['forecast']['forecastday'] as List;
    return Card(
      color: Colors.white.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('7-DAY FORECAST', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            const Divider(color: Colors.white30),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: daily.length,
              itemBuilder: (context, index) {
                final item = daily[index];
                final date = DateTime.parse(item['date']);
                String dayText = (index == 0) ? 'Today' : (index == 1) ? 'Tomorrow' : DateFormat.EEEE().format(date);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(width: 100, child: Text(dayText, style: const TextStyle(color: Colors.white, fontSize: 16))),
                      Image.network('https:${item['day']['condition']['icon']}', width: 40, height: 40),
                      Text('${item['day']['maxtemp_c'].round()}° / ${item['day']['mintemp_c'].round()}°', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

