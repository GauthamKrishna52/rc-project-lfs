    import 'dart:convert';
    import 'package:shared_preferences/shared_preferences.dart';
    import 'farm_data.dart';

    /// A service class to handle all data operations with local storage.
    class FarmDataService {
      static const _key = 'farmData'; // The key we use to save data in storage.

      /// Saves the user's survey data to the device.
      Future<void> saveFarmData(FarmData data) async {
        final prefs = await SharedPreferences.getInstance();
        final String jsonString = jsonEncode(data.toJson());
        await prefs.setString(_key, jsonString);
      }

      /// Loads the user's survey data from the device.
      /// Returns null if no data has been saved yet.
      Future<FarmData?> loadFarmData() async {
        final prefs = await SharedPreferences.getInstance();
        final String? jsonString = prefs.getString(_key);
        if (jsonString != null) {
          return FarmData.fromJson(jsonDecode(jsonString));
        }
        return null;
      }

      /// Deletes all saved survey data from the device.
      Future<void> deleteFarmData() async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_key);
      }
    }
    
