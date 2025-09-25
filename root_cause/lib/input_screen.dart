import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// --- NEW: Import the services ---
import 'recommendation_service.dart';
import 'dashboard_screen.dart';
import 'farm_data.dart';
import 'farm_data_service.dart';

class InputScreen extends StatefulWidget {
  final String selectedLanguage;
  final FarmData? initialData;
  final bool isEditing;

  const InputScreen({
    super.key,
    required this.selectedLanguage,
    this.initialData,
    this.isEditing = false,
  });

  @override
  _InputScreenState createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  // --- NEW: Instantiate the recommendation service ---
  final RecommendationService _recommendationService = RecommendationService();

  // All other state variables and controllers remain the same
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String? _selectedSoilType;
  double _rainfallValue = 50;
  final TextEditingController _lastCropsController = TextEditingController();
  final TextEditingController _lastYieldController = TextEditingController();
  final TextEditingController _fertilizersController = TextEditingController();
  final TextEditingController _pestsController = TextEditingController();
  String? _decisionFactor;
  String? _nextPriority;
  final TextEditingController _nValueController = TextEditingController();
  final TextEditingController _pValueController = TextEditingController();
  final TextEditingController _kValueController = TextEditingController();
  final TextEditingController _phValueController = TextEditingController();
  final TextEditingController _landHectaresController = TextEditingController();
  String? _fertilityImpact;

  // Translations map also remains the same...
  static const Map<String, Map<String, String>> _translations = {
    'English': {
      'title': 'Farm Details Survey',
      'edit_title': 'Edit Farm Details',
      'save_changes': 'Save Changes',
      'location_title': 'Your Farm\'s Location',
      'detect_location': 'Detect Location Automatically',
      'soil_title': 'What does your soil look like?',
      'soil_clay': 'Clay (Heavy, holds water)',
      'soil_sandy': 'Sandy (Light, drains fast)',
      'soil_loam': 'Loam (Dark, ideal mix)',
      'soil_black': 'Black Soil (Rich, fertile)',
      'rainfall_title': 'Average Rainfall in Your Area',
      'rainfall_low': 'Low',
      'rainfall_high': 'High',
      'nutrients_title': 'Soil Nutrient Levels',
      'n_value': 'Nitrogen (N) value (e.g., 90)',
      'p_value': 'Phosphorus (P) value (e.g., 42)',
      'k_value': 'Potassium (K) value (e.g., 43)',
      'ph_value': 'Soil pH value (e.g., 6.5)',
      'vitals_title': 'Farm Vitals',
      'hectares': 'Total land size in hectares (e.g., 2.5)',
      'fertility_q': 'How was last season\'s fertility?',
      'fertility_low': 'Low',
      'fertility_medium': 'Medium',
      'fertility_high': 'High',
      'history_title': 'Cropping History',
      'last_crops': 'Main crops grown last season:',
      'last_yield': 'Average yield last season (kg/acre):',
      'fertilizers': 'Fertilizers/pesticides used:',
      'pests': 'Common pest or disease issues:',
      'planning_title': 'Market & Planning',
      'decision_q': 'How do you decide what to plant?',
      'decision_a1': 'Market price trends',
      'decision_a2': 'Family tradition',
      'decision_a3': 'Neighbor/friend advice',
      'priority_q': 'Your top priority for the next crop?',
      'priority_a1': 'Maximum profit',
      'priority_a2': 'Soil health',
      'priority_a3': 'Lower input cost',
      'review_title': 'Review & Submit',
      'review_edit_title': 'Review & Save',
      'review_text': 'You are ready to get your personalized crop recommendation.',
      'review_edit_text': 'Review your changes and tap the button below to save.',
      'analyze': 'Analyze My Farm',
      'next': 'Next',
      'back': 'Back',
    },
    'മലയാളം': { 'title': 'ഫാം വിശദാംശങ്ങൾ സർവേ', 'location_title': 'നിങ്ങളുടെ ഫാമിന്റെ സ്ഥലം','detect_location': 'സ്ഥലം സ്വയമേവ കണ്ടെത്തുക',
      'soil_title': 'നിങ്ങളുടെ മണ്ണ് എങ്ങനെ കാണപ്പെടുന്നു?',
      'soil_clay': 'കളിമണ്ണ് (ഭാരമുള്ള, വെള്ളം കെട്ടിനിൽക്കുന്നു)',
      'soil_sandy': 'മണൽ (ഭാരം കുറഞ്ഞ, വേഗത്തിൽ ഉണങ്ങുന്നു)',
      'soil_loam': 'ലോം (ഇരുണ്ട, അനുയോജ്യമായ മിശ്രിതം)',
      'soil_black': 'കറുത്ത മണ്ണ് (സമ്പന്നമായ, ഫലഭൂയിഷ്ഠമായ)',
      'rainfall_title': 'നിങ്ങളുടെ പ്രദേശത്തെ ശരാശരി മഴ',
      'rainfall_low': 'കുറഞ്ഞ',
      'rainfall_high': 'ഉയർന്ന',
      'history_title': 'കൃഷി ചരിത്രം',
      'last_crops': 'കഴിഞ്ഞ സീസണിൽ കൃഷി ചെയ്ത പ്രധാന വിളകൾ:',
      'last_yield': 'കഴിഞ്ഞ സീസണിലെ ശരാശരി വിളവ് (kg/acre):',
      'fertilizers': 'ഉപയോഗിച്ച വളങ്ങൾ/കീടനാശിനികൾ:',
      'pests': 'സാധാരണ കീട/രോഗ പ്രശ്നങ്ങൾ:',
      'planning_title': 'വിപണിയും ആസൂത്രണവും',
      'decision_q': 'എന്താണ് നടേണ്ടതെന്ന് നിങ്ങൾ എങ്ങനെ തീരുമാനിക്കുന്നു?',
      'decision_a1': 'വിപണി വിലയുടെ പ്രവണതകൾ',
      'decision_a2': 'കുടുംബ പാരമ്പര്യം',
      'decision_a3': 'അയൽവാസി/സുഹൃത്തിന്റെ ഉപദേശം',
      'priority_q': 'അടുത്ത വിളയ്ക്കുള്ള നിങ്ങളുടെ പ്രധാന മുൻഗണന?',
      'priority_a1': 'പരമാവധി ലാഭം',
      'priority_a2': ' മണ്ണിന്റെ ആരോഗ്യം',
      'priority_a3': 'കുറഞ്ഞ നിക്ഷേപ ചെലവ്',
      'review_title': 'അവലോകനം ചെയ്ത് സമർപ്പിക്കുക',
      'review_text': 'നിങ്ങളുടെ വ്യക്തിഗത വിള ശുപാർശ ലഭിക്കാൻ നിങ്ങൾ തയ്യാറാണ്.',
      'analyze': 'എന്റെ ഫാം വിശകലനം ചെയ്യുക', 'next': 'അടുത്തത്', 'back': 'പുറകോട്ട്',},
    'தமிழ்': {'title': 'பண்ணை விவரங்கள் கணக்கெடுப்பு','location_title': 'உங்கள் பண்ணையின் இடம்',
      'detect_location': 'இடத்தை தானாகக் கண்டறியவும்',
      'soil_title': 'உங்கள் மண் எப்படி இருக்கிறது?',
      'soil_clay': 'களிமண் (கனமானது, நீரைப் பிடிக்கும்)',
      'soil_sandy': 'மணல் (இலகுவானது, வேகமாக வடியும்)',
      'soil_loam': 'வண்டல் (இருண்ட, சிறந்த கலவை)',
      'soil_black': 'கரிசல் மண் (செழிப்பான, வளமான)',
      'rainfall_title': 'உங்கள் பகுதியில் சராசரி மழைப்பொழிவு',
      'rainfall_low': 'குறைந்த',
      'rainfall_high': 'அதிக',
      'history_title': 'பயிரிடல் வரலாறு',
      'last_crops': 'கடந்த பருவத்தில் பயிரிடப்பட்ட முக்கிய பயிர்கள்:',
      'last_yield': 'கடந்த பருவத்தில் சராசரி விளைச்சல் (kg/acre):',
      'fertilizers': 'பயன்படுத்தப்பட்ட உரங்கள்/பூச்சிக்கொல்லிகள்:',
      'pests': 'பொதுவான பூச்சி அல்லது நோய் பிரச்சினைகள்:',
      'planning_title': 'சந்தை மற்றும் திட்டமிடல்',
      'decision_q': 'என்ன பயிரிடுவது என்று எப்படி தீர்மானிக்கிறீர்கள்?',
      'decision_a1': 'சந்தை விலை போக்குகள்',
      'decision_a2': 'குடும்ப பாரம்பரியம்',
      'decision_a3': 'அண்டை வீட்டுக்காரர்/நண்பர் ஆலோசனை',
      'priority_q': 'அடுத்த பயிருக்கான உங்கள் முக்கிய முன்னுரிமை என்ன?',
      'priority_a1': 'அதிகபட்ச லாபம்',
      'priority_a2': 'மண் ஆரோக்கியம்',
      'priority_a3': 'குறைந்த உள்ளீட்டு செலவு',
      'review_title': 'மதிப்பாய்வு செய்து சமர்ப்பிக்கவும்',
      'review_text': 'உங்கள் தனிப்பயனாக்கப்பட்ட பயிர் பரிந்துரையைப் பெற நீங்கள் தயாராக உள்ளீர்கள்.',
      'analyze': 'என் பண்ணையை பகுப்பாய்வு செய்','next': 'அடுத்து','back': 'பின்னால்',},
    'हिन्दी': {'title': 'खेत विवरण सर्वेक्षण','location_title': 'आपके खेत का स्थान',
      'detect_location': 'स्थान का स्वचालित रूप से पता लगाएं',
      'soil_title': 'आपकी मिट्टी कैसी दिखती है?',
      'soil_clay': 'चिकनी मिट्टी (भारी, पानी रखती है)',
      'soil_sandy': 'रेतीली (हल्की, जल्दी सूख जाती है)',
      'soil_loam': 'दोमट (गहरा, आदर्श मिश्रण)',
      'soil_black': 'काली मिट्टी (समृद्ध, उपजाऊ)',
      'rainfall_title': 'आपके क्षेत्र में औसत वर्षा',
      'rainfall_low': 'कम',
      'rainfall_high': 'अधिक',
      'history_title': 'फसल का इतिहास',
      'last_crops': 'पिछले सीजन में उगाई गई मुख्य फसलें:',
      'last_yield': 'पिछले सीजन में औसत उपज (kg/acre):',
      'fertilizers': 'उपयोग किए गए उर्वरक/कीटनाशक:',
      'pests': 'आम कीट या रोग संबंधी समस्याएं:',
      'planning_title': 'बाजार और योजना',
      'decision_q': 'क्या लगाना है यह आप कैसे तय करते हैं?',
      'decision_a1': 'बाजार मूल्य के रुझान',
      'decision_a2': 'पारिवारिक परंपरा',
      'decision_a3': 'पड़ोसी/मित्र की सलाह',
      'priority_q': 'अगली फसल के लिए आपकी सर्वोच्च प्राथमिकता क्या है?',
      'priority_a1': 'अधिकतम लाभ',
      'priority_a2': 'मिट्टी का स्वास्थ्य',
      'priority_a3': 'कम इनपुट लागत',
      'review_title': 'समीक्षा करें और सबमिट करें',
      'review_text': 'आप अपनी व्यक्तिगत फसल सिफारिश प्राप्त करने के लिए तैयार हैं।',
      'analyze': 'मेरे खेत का विश्लेषण करें','next': 'अगला','back': 'वापस',},
  };

  // initState and dispose methods remain the same...
  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.initialData != null) {
      final data = widget.initialData!;
      _selectedSoilType = data.soilType;
      _rainfallValue = data.rainfallPercentage ?? 50.0;
      _lastCropsController.text = data.lastCrops ?? '';
      _lastYieldController.text = data.lastYield ?? '';
      _fertilizersController.text = data.fertilizers ?? '';
      _pestsController.text = data.pests ?? '';
      _decisionFactor = data.decisionFactor;
      _nextPriority = data.priority;
      _nValueController.text = data.nValue?.toString() ?? '';
      _pValueController.text = data.pValue?.toString() ?? '';
      _kValueController.text = data.kValue?.toString() ?? '';
      _phValueController.text = data.phValue?.toString() ?? '';
      _landHectaresController.text = data.landHectares?.toString() ?? '';
      _fertilityImpact = data.fertilityImpact;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _lastCropsController.dispose();
    _lastYieldController.dispose();
    _fertilizersController.dispose();
    _pestsController.dispose();
    _nValueController.dispose();
    _pValueController.dispose();
    _kValueController.dispose();
    _phValueController.dispose();
    _landHectaresController.dispose();
    super.dispose();
  }
  
  // _t function and the main build method remain the same...
  String _t(String key) {
    if (widget.isEditing) {
      final editKey = '${key}_edit';
      if (_translations[widget.selectedLanguage]?.containsKey(editKey) ?? false) {
        return _translations[widget.selectedLanguage]![editKey]!;
      }
    }
    return _translations[widget.selectedLanguage]?[key] ?? _translations['English']![key]!;
  }
  
  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildLocationPage(),
      _buildSoilPage(),
      _buildRainfallPage(),
      _buildNutrientsPage(),
      _buildVitalsPage(),
      _buildHistoryPage(),
      _buildPlanningPage(),
      _buildReviewPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? _t('edit_title') : _t('title')),
        backgroundColor: Colors.green.shade700,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: (_currentPage + 1) / pages.length,
            backgroundColor: Colors.green.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (int page) {
          setState(() {
            _currentPage = page;
          });
        },
        children: pages,
      ),
      bottomNavigationBar: _buildNavigationButtons(pages.length),
    );
  }

  // --- _buildReviewPage is the only one we need to change ---
  Widget _buildReviewPage() {
    return _buildPageContent(
      title: widget.isEditing ? _t('review_edit_title') : _t('review_title'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.green, size: 80),
          const SizedBox(height: 20),
          Text(
            widget.isEditing ? _t('review_edit_text') : _t('review_text'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            // --- MODIFIED: The onPressed logic is now much smarter ---
            onPressed: () async {
              // 1. Gather all data into a FarmData object
              final farmData = FarmData(
                selectedLanguage: widget.selectedLanguage,
                soilType: _selectedSoilType,
                rainfallPercentage: _rainfallValue,
                lastCrops: _lastCropsController.text,
                lastYield: _lastYieldController.text,
                fertilizers: _fertilizersController.text,
                pests: _pestsController.text,
                decisionFactor: _decisionFactor,
                priority: _nextPriority,
                nValue: double.tryParse(_nValueController.text),
                pValue: double.tryParse(_pValueController.text),
                kValue: double.tryParse(_kValueController.text),
                phValue: double.tryParse(_phValueController.text),
                landHectares: double.tryParse(_landHectaresController.text),
                fertilityImpact: _fertilityImpact,
              );

              // 2. Save the data locally, regardless of mode.
              await FarmDataService().saveFarmData(farmData);
              if (!mounted) return;

              // 3. Handle navigation and API call logic
              if (widget.isEditing) {
                // If editing, just pop back. No need to call API again.
                Navigator.pop(context, true);
              } else {
                // --- THIS IS THE NEW LOGIC FOR THE INITIAL SURVEY ---
                // a. Show a loading dialog
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (BuildContext context) {
                    return const Dialog(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(width: 20),
                            Text("Analyzing Farm..."),
                          ],
                        ),
                      ),
                    );
                  },
                );

                try {
                  // b. Call the recommendation service
                  final recommendedCrop = await _recommendationService.getRecommendation(farmData);

                  if (!mounted) return;
                  Navigator.pop(context); // Close the loading dialog

                  // c. Navigate to Dashboard, passing the result
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DashboardScreen(
                        recommendedCrop: recommendedCrop,
                      ),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;
                  Navigator.pop(context); // Close the loading dialog
                  // d. Show an error message if something goes wrong
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: Text(widget.isEditing ? _t('save_changes') : _t('analyze')),
          ),
        ],
      ),
    );
  }

  // --- All other page-building and helper widgets are unchanged ---
  Widget _buildPageContent({required String title, required Widget child}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
  Widget _buildLocationPage() {
    return _buildPageContent(title: _t('location_title'), child: ElevatedButton.icon(icon: const Icon(Icons.my_location), label: Text(_t('detect_location')), style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50), textStyle: const TextStyle(fontSize: 18),), onPressed: () {},),);
  }
  Widget _buildSoilPage() {
    return _buildPageContent(title: _t('soil_title'), child: Column(children: [_buildSelectableCard('assets/images/soil_clay.png', _t('soil_clay'), 'clay'), const SizedBox(height: 16), _buildSelectableCard('assets/images/soil_sandy.png', _t('soil_sandy'), 'sandy'), const SizedBox(height: 16), _buildSelectableCard('assets/images/soil_loam.png', _t('soil_loam'), 'loam'), const SizedBox(height: 16), _buildSelectableCard('assets/images/soil_black.png', _t('soil_black'), 'black'),],),);
  }
  Widget _buildRainfallPage() {
     return _buildPageContent(title: _t('rainfall_title'), child: Column(children: [const SizedBox(height: 20), Slider(value: _rainfallValue, min: 0, max: 100, divisions: 100, label: _rainfallValue.round().toString(), activeColor: Colors.green, inactiveColor: Colors.green.shade100, onChanged: (double value) {setState(() {_rainfallValue = value;});},), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_t('rainfall_low'), style: const TextStyle(fontWeight: FontWeight.bold)), Text(_t('rainfall_high'), style: const TextStyle(fontWeight: FontWeight.bold))],),],),);
  }
  Widget _buildNutrientsPage() {
    return _buildPageContent(title: _t('nutrients_title'), child: Column(children: [_buildTextField(_nValueController, _t('n_value'), isNumber: true), const SizedBox(height: 16), _buildTextField(_pValueController, _t('p_value'), isNumber: true), const SizedBox(height: 16), _buildTextField(_kValueController, _t('k_value'), isNumber: true), const SizedBox(height: 16), _buildTextField(_phValueController, _t('ph_value'), isNumber: true),],),);
  }
  Widget _buildVitalsPage() {
    return _buildPageContent(title: _t('vitals_title'), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildTextField(_landHectaresController, _t('hectares'), isNumber: true), const SizedBox(height: 24), Text(_t('fertility_q'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)), _buildRadioOption(_t('fertility_low'), 'low', _fertilityImpact, (val) => setState(() => _fertilityImpact = val)), _buildRadioOption(_t('fertility_medium'), 'medium', _fertilityImpact, (val) => setState(() => _fertilityImpact = val)), _buildRadioOption(_t('fertility_high'), 'high', _fertilityImpact, (val) => setState(() => _fertilityImpact = val)),],),);
  }
   Widget _buildHistoryPage() {
    return _buildPageContent(title: _t('history_title'), child: Column(children: [_buildTextField(_lastCropsController, _t('last_crops')), const SizedBox(height: 16), _buildTextField(_lastYieldController, _t('last_yield'), isNumber: true), const SizedBox(height: 16), _buildTextField(_fertilizersController, _t('fertilizers')), const SizedBox(height: 16), _buildTextField(_pestsController, _t('pests')),],),);
  }
  Widget _buildPlanningPage() {
    return _buildPageContent(title: _t('planning_title'), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_t('decision_q'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)), _buildRadioOption(_t('decision_a1'), 'market', _decisionFactor, (val) => setState(() => _decisionFactor = val)), _buildRadioOption(_t('decision_a2'), 'tradition', _decisionFactor, (val) => setState(() => _decisionFactor = val)), _buildRadioOption(_t('decision_a3'), 'advice', _decisionFactor, (val) => setState(() => _decisionFactor = val)), const SizedBox(height: 24), Text(_t('priority_q'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)), _buildRadioOption(_t('priority_a1'), 'profit', _nextPriority, (val) => setState(() => _nextPriority = val)), _buildRadioOption(_t('priority_a2'), 'health', _nextPriority, (val) => setState(() => _nextPriority = val)), _buildRadioOption(_t('priority_a3'), 'cost', _nextPriority, (val) => setState(() => _nextPriority = val)),],),);
  }
  Widget _buildSelectableCard(String imagePath, String title, String value) {
    bool isSelected = _selectedSoilType == value;
    return GestureDetector(onTap: () => setState(() => _selectedSoilType = value), child: Card(elevation: isSelected ? 8 : 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? Colors.green.shade600 : Colors.transparent, width: 3,),), child: Padding(padding: const EdgeInsets.all(16.0), child: Row(children: [Image.asset(imagePath, height: 50, width: 50, fit: BoxFit.cover, errorBuilder: (c, o, s) => const Icon(Icons.image, size: 50, color: Colors.grey)), const SizedBox(width: 16), Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),],),),),);
  }
  Widget _buildTextField(TextEditingController controller, String label, {bool isNumber = false}) {
    return TextField(controller: controller, keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text, inputFormatters: isNumber ? [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*'))] : [], decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.green.shade700, width: 2),),),);
  }
  Widget _buildRadioOption(String title, String value, String? groupValue, ValueChanged<String?> onChanged) {
    return RadioListTile<String>(title: Text(title), value: value, groupValue: groupValue, onChanged: onChanged, activeColor: Colors.green.shade700, contentPadding: EdgeInsets.zero,);
  }
  Widget _buildNavigationButtons(int totalPages) {
    return Padding(padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_currentPage > 0 ? TextButton.icon(icon: const Icon(Icons.arrow_back), label: Text(_t('back')), onPressed: () {_pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut,);},) : const SizedBox(), _currentPage < totalPages - 1 ? ElevatedButton.icon(icon: const Icon(Icons.arrow_forward), label: Text(_t('next')), style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600, foregroundColor: Colors.white,), onPressed: () {_pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn,);},) : const SizedBox(),],),);
  }
}

