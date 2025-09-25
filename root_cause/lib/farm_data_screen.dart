import 'package:flutter/material.dart';
import 'farm_data.dart';
import 'farm_data_service.dart';
import 'home_screen.dart';
import 'input_screen.dart';

class FarmDataScreen extends StatefulWidget {
  const FarmDataScreen({super.key});

  @override
  State<FarmDataScreen> createState() => _FarmDataScreenState();
}

class _FarmDataScreenState extends State<FarmDataScreen> {
  Future<FarmData?>? _farmDataFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _farmDataFuture = FarmDataService().loadFarmData();
    });
  }

  void _resetSurvey(BuildContext context) {
    showDialog(context: context, builder: (BuildContext dialogContext) {return AlertDialog(title: const Text('Reset Survey?'), content: const Text('This will delete all your saved farm data. Are you sure?'), actions: <Widget>[TextButton(child: const Text('Cancel'), onPressed: () {Navigator.of(dialogContext).pop();},), TextButton(child: const Text('Reset', style: TextStyle(color: Colors.red)), onPressed: () async {await FarmDataService().deleteFarmData(); if (mounted) {Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const HomeScreen()), (Route<dynamic> route) => false,);}},),],);},);
  }

  void _editSurvey(FarmData currentData) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InputScreen(
          selectedLanguage: currentData.selectedLanguage ?? 'English',
          initialData: currentData,
          isEditing: true,
        ),
      ),
    );

    if (result == true && mounted) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: const Text('My Farm Data'),
        backgroundColor: Colors.green.shade700,
        elevation: 0,
      ),
      body: FutureBuilder<FarmData?>(
        future: _farmDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading data: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Padding(padding: EdgeInsets.all(16.0), child: Text('No farm data found. Please complete the survey first.', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Colors.grey),),),);
          }
          
          final farmData = snapshot.data!;
          return Scaffold(
            backgroundColor: Colors.green.shade50,
            appBar: AppBar(
              title: const Text('My Farm Data'),
              backgroundColor: Colors.green.shade700,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: 'Edit Data',
                  onPressed: () => _editSurvey(farmData),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Reset Survey',
                  onPressed: () => _resetSurvey(context),
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // --- Farm & Soil Card ---
                _buildDataCard(
                  title: 'Farm & Soil', 
                  icon: Icons.grass, 
                  children: [
                    _buildDataRow(Icons.terrain, 'Soil Type', farmData.soilType ?? 'Not specified'), 
                    // --- THE FIX: Changed farmData.rainfall to farmData.rainfallPercentage ---
                    _buildDataRow(Icons.cloudy_snowing, 'Average Rainfall', '${farmData.rainfallPercentage?.toStringAsFixed(0) ?? 'N/A'}%'),
                    // --- NEW: Displaying land size and fertility ---
                    _buildDataRow(Icons.fullscreen, 'Land Size', '${farmData.landHectares?.toString() ?? 'N/A'} hectares'),
                    _buildDataRow(Icons.eco_outlined, 'Last Season Fertility', farmData.fertilityImpact?.capitalize() ?? 'Not specified'),
                  ],
                ),
                const SizedBox(height: 16),

                // --- NEW: Soil Nutrients Card ---
                _buildDataCard(
                  title: 'Soil Nutrients (AI Data)',
                  icon: Icons.science_outlined,
                  children: [
                    _buildDataRow(Icons.opacity, 'Nitrogen (N)', farmData.nValue?.toString() ?? 'Not specified'),
                    _buildDataRow(Icons.opacity, 'Phosphorus (P)', farmData.pValue?.toString() ?? 'Not specified'),
                    _buildDataRow(Icons.opacity, 'Potassium (K)', farmData.kValue?.toString() ?? 'Not specified'),
                    _buildDataRow(Icons.thermostat, 'Soil pH', farmData.phValue?.toString() ?? 'Not specified'),
                  ],
                ),
                const SizedBox(height: 16),

                // --- Cropping History Card ---
                _buildDataCard(
                  title: 'Cropping History', 
                  icon: Icons.history_edu, 
                  children: [
                    _buildDataRow(Icons.eco, 'Last Season\'s Crop', farmData.lastCrops ?? 'Not specified'), 
                    _buildDataRow(Icons.inventory, 'Last Season\'s Yield', '${farmData.lastYield ?? 'N/A'} kg/acre'), 
                    _buildDataRow(Icons.science, 'Fertilizers Used', farmData.fertilizers ?? 'Not specified'), 
                    _buildDataRow(Icons.bug_report, 'Common Pests', farmData.pests ?? 'Not specified'),
                  ],
                ),
                const SizedBox(height: 16),

                // --- Planning & Priorities Card ---
                _buildDataCard(
                  title: 'Planning & Priorities', 
                  icon: Icons.lightbulb_outline, 
                  children: [
                    _buildDataRow(Icons.trending_up, 'Decision Factor', farmData.decisionFactor ?? 'Not specified'), 
                    _buildDataRow(Icons.star_border, 'Top Priority', farmData.priority ?? 'Not specified'),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDataCard({required String title, required IconData icon, required List<Widget> children}) {return Card(elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), child: Padding(padding: const EdgeInsets.all(16.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(icon, color: Colors.green.shade700, size: 28), const SizedBox(width: 12), Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green.shade800,),),],), const Divider(height: 24), ...children,],),),);}
  Widget _buildDataRow(IconData icon, String label, String value) {return Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: Colors.grey.shade600, size: 20), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 14),), const SizedBox(height: 2), Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500,),),],),),],),);}
}

// --- NEW: Helper extension to capitalize the first letter of a string ---
extension StringExtension on String {
    String capitalize() {
      if (this.isEmpty) {
        return "";
      }
      return "${this[0].toUpperCase()}${this.substring(1).toLowerCase()}";
    }
}
