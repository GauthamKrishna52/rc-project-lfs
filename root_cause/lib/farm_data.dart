// farm_data.dart

import 'dart:convert';

/// A model class to hold all the data collected from the survey.
class FarmData {
  // --- Existing Data ---
  final String? selectedLanguage;
  final String? soilType;
  final double? rainfallPercentage; // Renamed for clarity
  final String? lastCrops;
  final String? lastYield;
  final String? fertilizers;
  final String? pests;
  final String? decisionFactor;
  final String? priority;

  // --- NEW: Data for AI Model ---
  final double? nValue; // Nitrogen
  final double? pValue; // Phosphorus
  final double? kValue; // Potassium
  final double? phValue; // pH of soil
  final String? fertilityImpact;
  final double? landHectares;

  FarmData({
    this.selectedLanguage,
    this.soilType,
    this.rainfallPercentage,
    this.lastCrops,
    this.lastYield,
    this.fertilizers,
    this.pests,
    this.decisionFactor,
    this.priority,
    // --- NEW ---
    this.nValue,
    this.pValue,
    this.kValue,
    this.phValue,
    this.fertilityImpact,
    this.landHectares,
  });

  /// Converts the FarmData object into a Map so it can be saved as JSON.
  Map<String, dynamic> toJson() {
    return {
      'selectedLanguage': selectedLanguage,
      'soilType': soilType,
      'rainfallPercentage': rainfallPercentage,
      'lastCrops': lastCrops,
      'lastYield': lastYield,
      'fertilizers': fertilizers,
      'pests': pests,
      'decisionFactor': decisionFactor,
      'priority': priority,
      // --- NEW ---
      'nValue': nValue,
      'pValue': pValue,
      'kValue': kValue,
      'phValue': phValue,
      'fertilityImpact': fertilityImpact,
      'landHectares': landHectares,
    };
  }

  /// Creates a FarmData object from a Map (retrieved from JSON).
  factory FarmData.fromJson(Map<String, dynamic> json) {
    return FarmData(
      selectedLanguage: json['selectedLanguage'],
      soilType: json['soilType'],
      rainfallPercentage: json['rainfallPercentage'],
      lastCrops: json['lastCrops'],
      lastYield: json['lastYield'],
      fertilizers: json['fertilizers'],
      pests: json['pests'],
      decisionFactor: json['decisionFactor'],
      priority: json['priority'],
      // --- NEW ---
      nValue: json['nValue'],
      pValue: json['pValue'],
      kValue: json['kValue'],
      phValue: json['phValue'],
      fertilityImpact: json['fertilityImpact'],
      landHectares: json['landHectares'],
    );
  }
}