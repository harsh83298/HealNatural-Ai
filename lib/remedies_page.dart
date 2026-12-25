import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class RemediesPage extends StatefulWidget {
  const RemediesPage({super.key});

  @override
  _RemediesPageState createState() => _RemediesPageState();
}

class _RemediesPageState extends State<RemediesPage> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String? _selectedDisease;
  Set<String> _favoriteRemedies = {};
  late TabController _tabController;
  late SharedPreferences _prefs;
  late stt.SpeechToText _speech;
  bool _isListening = false;

  final Map<String, List<String>> _remedies = {
    'cold': [
      'Drink warm fluids like herbal tea with honey',
      'Use steam inhalation with eucalyptus oil',
      'Gargle with warm salt water',
      'Stay hydrated and rest well',
      'Use a humidifier in your room',
    ],
'headache': [
      'Apply peppermint oil on forehead',
      'Drink ginger tea',
      'Massage temples gently',
      'Rest in a dark, quiet room',
      'Use a cold compress on the forehead',
    ],
    'cough': [
      'Mix honey with warm water and lemon',
      'Use turmeric milk at night',
      'Steam with eucalyptus oil',
      'Chew tulsi (holy basil) leaves',
      'Drink warm soup or broth',
    ],
    'stomach ache': [
      'Drink warm water with a pinch of salt',
      'Use a heating pad on your stomach',
      'Eat plain rice or bananas',
      'Drink chamomile tea',
      'Avoid spicy or oily food for a day',
    ],
    'body pain': [
      'Take a warm bath with Epsom salt',
      'Do light stretching or yoga',
      'Massage with warm coconut oil',
      'Apply a heating pad to sore areas',
      'Stay hydrated and rest well',
    ],
    'leg pain': [
      'Elevate your legs while resting',
      'Massage with mustard oil',
      'Soak feet in warm water with salt',
      'Do light walking or movement',
      'Apply an ice pack if swollen',
    ],
    'weakness': [
      'Eat small, frequent meals',
      'Drink glucose water or fresh fruit juice',
      'Include bananas and dry fruits in diet',
      'Take enough rest and avoid overexertion',
      'Stay hydrated throughout the day',
    ],
    'loose motion': [
      'Drink ORS (Oral Rehydration Solution)',
      'Eat boiled potatoes or white rice',
      'Drink buttermilk with a pinch of salt',
      'Consume pomegranate juice',
      'Avoid dairy and fried foods temporarily',
    ],
    'arm pain': [
      'Apply a cold compress',
      'Massage gently with pain relief oil',
      'Stretch the arm slowly',
      'Avoid heavy lifting',
      'Keep arm elevated if swollen',
    ],
    'shoulder pain': [
      'Use hot and cold packs alternatively',
      'Rest and avoid heavy lifting',
      'Gentle stretching exercises',
      'Apply turmeric paste for inflammation',
      'Massage with sesame oil',
    ],
    'cramps': [
      'Apply a warm compress to the affected area',
      'Drink water with a pinch of salt and sugar',
      'Massage the muscle gently',
      'Stretch and move around a bit',
      'Drink chamomile or ginger tea',
    ],
    'dehydration': [
      'Drink ORS solution frequently',
      'Sip coconut water for electrolytes',
      'Eat water-rich fruits like watermelon',
      'Avoid caffeine and alcohol',
      'Stay in a cool, shaded place',
    ],
    'pimple': [
      'Apply aloe vera gel to the pimple',
      'Use honey and cinnamon paste',
      'Apply ice cubes wrapped in cloth',
      'Use tea tree oil diluted with water',
      'Wash face with neem water daily',
    ],
    'acne': [
      'Apply turmeric and honey paste',
      'Use green tea toner on the face',
      'Apply apple cider vinegar (diluted)',
      'Use Multani Mitti (Fuller\'s Earth) mask',
      'Drink plenty of water and avoid oily foods',
    ],
    'detanning': [
      'Use curd and turmeric mask',
      'Apply lemon juice and honey mixture',
      'Rub tomato pulp on skin',
      'Use potato juice on affected areas',
      'Exfoliate with oatmeal and yogurt scrub',
    ],
    'toothache': [
      'Rinse with warm salt water',
      'Apply clove oil to the affected area',
      'Cold compress on the cheek',
      'Use garlic paste for pain relief',
      'Rinse with hydrogen peroxide solution (diluted)',
    ],
    'eyepain': [
      'Apply cold compress on closed eyes',
      'Use rose water as eye drops',
      'Take regular screen breaks',
      'Splash cold water on eyes',
      'Use cucumber slices on eyes',
    ],
    'dandruff': [
      'Massage scalp with coconut oil and lemon juice',
      'Apply aloe vera gel on scalp',
      'Use yogurt as a scalp mask',
      'Rinse hair with apple cider vinegar (diluted)',
      'Apply tea tree oil mixed with carrier oil',
    ],
    'diabetes': [
      'Drink bitter gourd juice',
      'Eat fenugreek seeds soaked overnight',
      'Consume cinnamon with honey',
      'Drink amla juice daily',
      'Include flaxseeds in your diet',
    ],
    'kidney stone': [
      'Drink plenty of water throughout the day',
      'Consume lemon juice with olive oil',
      'Drink pomegranate juice',
      'Eat a diet low in oxalates',
      'Avoid high-sodium foods',
    ],
    'sugar': [
      'Eat small meals throughout the day',
      'Choose whole grains over refined grains',
      'Incorporate cinnamon into your diet',
      'Drink apple cider vinegar in water',
      'Avoid sugary snacks and beverages',
    ],
    'weight loss': [
      'Drink green tea with lemon',
      'Eat more fiber-rich foods like fruits and vegetables',
      'Do regular physical exercise like walking or running',
      'Avoid sugary and processed foods',
      'Drink plenty of water before meals',
    ],
    'weight gain': [
      'Consume high-calorie foods like nuts and avocados',
      'Drink smoothies with milk, banana, and peanut butter',
      'Eat multiple meals with snacks throughout the day',
      'Incorporate healthy fats in your diet',
      'Include protein-rich foods like eggs and lean meat',
    ],
    'appendix': [
      'Avoid eating spicy or fried foods',
      'Consume clear soups and broths',
      'Take mild pain relief medication as prescribed',
      'Avoid heavy meals and stick to light, easy-to-digest foods',
      'Stay hydrated and rest well',
    ],
    'acidity': [
      'Drink a glass of lukewarm water with baking soda',
      'Eat a banana to neutralize stomach acid',
      'Avoid acidic foods and beverages',
      'Drink ginger tea',
      'Consume fennel seeds to reduce bloating',
    ],
    'tonsillitis': [
      'Gargle with warm salt water',
      'Drink honey and lemon in warm water',
      'Consume ginger tea for inflammation',
      'Eat soft foods like soups and mashed potatoes',
      'Use throat lozenges or sprays for relief',
    ],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _speech = stt.SpeechToText();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      _favoriteRemedies = _prefs.getStringList('favorites')?.toSet() ?? {};
    });
  }

  Future<void> _saveFavorites() async {
    await _prefs.setStringList('favorites', _favoriteRemedies.toList());
  }

  List<String> get _filteredDiseases {
    if (_searchQuery.isEmpty) return [];
    return _remedies.keys
        .where((key) => key.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  List<String> get _currentRemedies {
    if (_selectedDisease == null || _selectedDisease!.isEmpty) return [];
    return _remedies[_selectedDisease!] ?? [];
  }

  void _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(onResult: (result) {
        setState(() {
          _searchQuery = result.recognizedWords;
          _searchController.text = _searchQuery;
        });
      });
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
  }

  void _toggleFavorite(String remedy) {
    setState(() {
      if (_favoriteRemedies.contains(remedy)) {
        _favoriteRemedies.remove(remedy);
      } else {
        _favoriteRemedies.add(remedy);
      }
      _saveFavorites();
    });
  }

  Widget _buildRemedyCard(String remedy, bool isDark) {
    final isFavorite = _favoriteRemedies.contains(remedy);
    return Card(
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(
          remedy,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
        trailing: IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : (isDark ? Colors.white54 : Colors.grey),
          ),
          onPressed: () => _toggleFavorite(remedy),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.teal.shade50,
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.teal,
        title: const Text("Homemade Remedies"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(child: Text("Search", style: TextStyle(fontSize: 16))),
            Tab(child: Text("Favorites ❤️", style: TextStyle(fontSize: 16))),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSearchTab(isDark),
          _buildFavoritesTab(isDark),
        ],
      ),
    );
  }

  Widget _buildSearchTab(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            style: TextStyle(color: isDark ? Colors.white : Colors.black),
            decoration: InputDecoration(
              hintText: 'Enter disease (e.g., cold, headache)',
              hintStyle: TextStyle(color: isDark ? Colors.grey : Colors.grey.shade600),
              filled: true,
              fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
              suffixIcon: _searchQuery.isEmpty
                  ? IconButton(
                      icon: Icon(Icons.mic, color: isDark ? Colors.white : Colors.teal),
                      onPressed: _isListening ? _stopListening : _startListening,
                    )
                  : IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          _searchQuery = "";
                          _searchController.clear();
                          _selectedDisease = null;
                        });
                      },
                    ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value.trim();
              });
            },
          ),
          const SizedBox(height: 16),
          if (_searchQuery.isNotEmpty && _filteredDiseases.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: _filteredDiseases.length,
                itemBuilder: (context, index) {
                  String disease = _filteredDiseases[index];
                  return ListTile(
                    title: Text(
                      disease,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black),
                    ),
                    onTap: () {
                      setState(() {
                        _selectedDisease = disease;
                      });
                    },
                  );
                },
              ),
            ),
          if (_selectedDisease != null)
            Expanded(
              child: ListView(
                children: _currentRemedies.map((remedy) => _buildRemedyCard(remedy, isDark)).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab(bool isDark) {
    if (_favoriteRemedies.isEmpty) {
      return Center(
        child: Text(
          "No favorites yet ❤️",
          style: TextStyle(fontSize: 16, color: isDark ? Colors.white70 : Colors.black54),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: _favoriteRemedies.map((remedy) => _buildRemedyCard(remedy, isDark)).toList(),
    );
  }
}