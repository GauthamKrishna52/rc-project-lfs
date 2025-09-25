import 'package:flutter/material.dart';

// A map to hold hardcoded data for different crops.
// In a real app, this would be replaced by data fetched from an API.
const Map<String, Map<String, dynamic>> cropData = {
  'Tomato': {
    'imagePath': 'assets/images/tomato.png', // Placeholder image path
    'timeToHarvest': '60-80 Days',
    'sunlight': '6-8 hours/day',
    'watering': '2-3 times/week',
    'steps': [
      {
        'title': 'Soil Preparation',
        'description':
            'Choose a sunny spot. Mix rich compost or aged manure into your soil to a depth of about 1 foot. Tomatoes thrive in well-drained, nutrient-rich soil.'
      },
      {
        'title': 'Planting Seeds',
        'description':
            'Sow seeds 1/4 inch deep and 1 foot apart. If using seedlings, plant them deep, burying the bottom two-thirds of the stem for a strong root system.'
      },
      {
        'title': 'Watering & Care',
        'description':
            'Water generously a few times a week. Provide support with stakes or cages as the plant grows. Watch for pests and remove any yellowing leaves.'
      },
    ],
    'yield': '30-40 Tons',
    'marketPrice': '₹20-30 / kg',
    'potentialProfit': '₹6,00,000 - ₹12,00,000',
  },
  // You can add more crop data here in the future
  // 'Potato': { ... },
};

/// A screen that displays a detailed planting guide for a specific crop.
///
/// This screen is designed to be simple and highly visual, catering to users
/// with low technical literacy. It receives a [cropName] and displays
/// hardcoded data for that crop.
class RecommendationDetailScreen extends StatelessWidget {
  /// The name of the crop to display details for.
  final String cropName;

  const RecommendationDetailScreen({
    super.key,
    required this.cropName,
  });

  @override
  Widget build(BuildContext context) {
    // Fetch the data for the selected crop. Defaults to Tomato if not found.
    final data = cropData[cropName] ?? cropData['Tomato']!;

    return Scaffold(
      // --- App Bar ---
      // Shows the title of the screen and a back button.
      appBar: AppBar(
        title: Text('$cropName Planting Guide'),
        backgroundColor: Colors.green[700],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header Image ---
            // A large, appealing image of the crop.
            SizedBox(
              height: 250,
              width: double.infinity,
              // In a real app, use Image.network() if URLs are from an API.
              // Added an error builder for robustness.
              child: Image.asset(
                data['imagePath'],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback in case the image fails to load
                  return Container(
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.local_florist,
                      size: 100,
                      color: Colors.grey[400],
                    ),
                  );
                },
              ),
            ),
            // Padding for all content below the image
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Quick Stats Section ---
                  // A row of key statistics with icons for easy understanding.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatCard(
                        icon: Icons.calendar_today,
                        label: 'Time to Harvest',
                        value: data['timeToHarvest'],
                      ),
                      _StatCard(
                        icon: Icons.wb_sunny_outlined,
                        label: 'Sunlight',
                        value: data['sunlight'],
                      ),
                      _StatCard(
                        icon: Icons.water_drop_outlined,
                        label: 'Watering',
                        value: data['watering'],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // --- Step-by-Step Guide Section ---
                  _SectionHeader(title: 'Planting & Care Guide'),
                  const SizedBox(height: 16),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: (data['steps'] as List).length,
                    itemBuilder: (context, index) {
                      final step = (data['steps'] as List)[index];
                      return _StepTile(
                        stepNumber: (index + 1).toString(),
                        title: step['title'],
                        description: step['description'],
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // --- Additional Information Section (API Placeholder) ---
                  // This section displays financial information that would
                  // typically be fetched from a server or AI model.
                  _SectionHeader(title: 'Potential Profit'),
                  const SizedBox(height: 16),
                  _InfoCard(
                    children: [
                      _InfoRow(
                        label: 'Yield per Hectare',
                        value: data['yield'],
                        icon: Icons.grass,
                      ),
                      _InfoRow(
                        label: 'Avg. Market Price',
                        value: data['marketPrice'],
                        icon: Icons.store,
                      ),
                      _InfoRow(
                        label: 'Total Potential Profit',
                        value: data['potentialProfit'],
                        icon: Icons.account_balance_wallet,
                        isHighlighted: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Helper Widgets ---
// These widgets are broken down to keep the main `build` method clean.

/// A widget for the header of each section.
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Colors.green[800],
      ),
    );
  }
}

/// A card to display a key statistic with an icon, value, and label.
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 2.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
          child: Column(
            children: [
              Icon(icon, size: 32, color: Colors.green[600]),
              const SizedBox(height: 8),
              Text(
                value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A widget to display a single step in the planting guide.
class _StepTile extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String description;

  const _StepTile({
    required this.stepNumber,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Colors.green[700],
            radius: 16,
            child: Text(
              stepNumber,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A card to contain the financial information rows.
class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.lightGreen[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: children,
        ),
      ),
    );
  }
}

/// A row for displaying a piece of financial information.
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isHighlighted;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.green[700], size: 20),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: TextStyle(fontSize: 15, color: Colors.grey[800]),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: isHighlighted ? 18 : 16,
              fontWeight:
                  isHighlighted ? FontWeight.bold : FontWeight.normal,
              color: isHighlighted ? Colors.green[900] : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

