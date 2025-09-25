import 'package:flutter/material.dart';
import 'farm_data_screen.dart';
import 'recommendation_detail_screen.dart';
import 'weather_detail_screen.dart';
import 'chat_screen.dart'; // --- NEW: Import the chat screen ---

class DashboardScreen extends StatelessWidget {
  final String recommendedCrop;

  const DashboardScreen({
    super.key,
    required this.recommendedCrop,
  });

  // Helper function to get the image path for a given crop.
  String _getImageForCrop(String cropName) {
    // We use .toLowerCase() to make the matching case-insensitive.
    switch (cropName.toLowerCase()) {
      case 'rice':
        return 'assets/images/rice.png';
      case 'maize':
        return 'assets/images/maize.png';
      case 'jute':
        return 'assets/images/jute.png';
      case 'cotton':
        return 'assets/images/cotton.png';
      case 'coconut':
        return 'assets/images/coconut.png';
      case 'papaya':
        return 'assets/images/papaya.png';
      case 'orange':
        return 'assets/images/orange.png';
      case 'apple':
        return 'assets/images/apple.png';
      case 'muskmelon':
        return 'assets/images/muskmelon.png';
      case 'watermelon':
        return 'assets/images/watermelon.png';
      case 'grapes':
        return 'assets/images/grapes.png';
      case 'mango':
        return 'assets/images/mango.png';
      case 'banana':
        return 'assets/images/banana.png';
      case 'pomegranate':
        return 'assets/images/pomegranate.png';
      case 'lentil':
        return 'assets/images/lentil.png';
      case 'blackgram':
        return 'assets/images/blackgram.png';
      case 'mungbean':
        return 'assets/images/mungbean.png';
      case 'mothbeans':
        return 'assets/images/mothbeans.png';
      case 'pigeonpeas':
        return 'assets/images/pigeonpeas.png';
      case 'kidneybeans':
        return 'assets/images/kidneybeans.png';
      case 'chickpea':
        return 'assets/images/chickpea.png';
      case 'coffee':
        return 'assets/images/coffee.png';
      case 'tomato':
        return 'assets/images/tomato.png';
      default:
        // A default placeholder image if the crop is not in our list.
        return 'assets/images/plant.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade200, Colors.green.shade800],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildWelcomeHeader(),
              const SizedBox(height: 24),
              _buildRecommendationCard(context),
              const SizedBox(height: 20),
              _buildWeatherCard(context),
              const SizedBox(height: 20),
              Row(
                children: [
                  // --- MODIFIED: This card now navigates to the ChatbotScreen ---
                  Expanded(
                    child: _buildInfoCard(
                      Icons.chat_bubble_outline,
                      'AI Assistant',
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ChatbotScreen(selectedLanguage: 'en'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildInfoCard(
                      Icons.list_alt_rounded,
                      'My Farm Data',
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const FarmDataScreen()),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    // Capitalize the first letter of the crop name for a nicer display.
    final displayCrop = recommendedCrop.isNotEmpty
        ? recommendedCrop[0].toUpperCase() + recommendedCrop.substring(1)
        : 'Farmer';
        
    return Text(
      'Welcome, $displayCrop Farmer!',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 32,
        fontWeight: FontWeight.bold,
        shadows: [Shadow(blurRadius: 8.0, color: Colors.black38)],
      ),
    );
  }

  Widget _buildRecommendationCard(BuildContext context) {
    // Capitalize the first letter for display.
    final displayCrop = recommendedCrop.isNotEmpty
        ? recommendedCrop[0].toUpperCase() + recommendedCrop.substring(1)
        : 'Unknown';

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white.withOpacity(0.95),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Top Recommendation',
              style: TextStyle(
                fontSize: 14,
                color: Colors.green.shade900,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Image.asset(
                  _getImageForCrop(recommendedCrop),
                  height: 60,
                  width: 60,
                  errorBuilder: (c, o, s) => Icon(Icons.eco, size: 60, color: Colors.green.shade700),
                ),
                const SizedBox(width: 16),
                // --- FIX: Wrapped the text Column in an Expanded widget ---
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayCrop,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[800],
                        ),
                      ),
                      const Text(
                        'High market demand and suitable for your soil type.',
                        style: TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RecommendationDetailScreen(cropName: displayCrop),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text("View Planting Guide"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white.withOpacity(0.9),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const WeatherDetailScreen()),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              const Icon(Icons.wb_cloudy_outlined, color: Colors.blueAccent, size: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weather in Pallippad',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey.shade800),
                    ),
                    Text(
                      'Sunny with partial clouds',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              const Text(
                '29°C',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, VoidCallback onTap) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white.withOpacity(0.9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, size: 36, color: Colors.green.shade700),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
