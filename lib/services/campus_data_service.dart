import 'package:flutter/material.dart';
import '../models/campus_models.dart';
import 'ddu_osm_data.dart';

enum AppLanguage { english, amharic, afaanOromo }

class CampusDataService extends ChangeNotifier {
  static final CampusDataService _instance = CampusDataService._internal();
  factory CampusDataService() => _instance;
  CampusDataService._internal() {
    _initDefaultSavedPlaces();
  }

  AppLanguage _currentLanguage = AppLanguage.english;
  AppLanguage get currentLanguage => _currentLanguage;
  String get languageCode => _currentLanguage == AppLanguage.amharic
      ? 'am'
      : (_currentLanguage == AppLanguage.afaanOromo ? 'om' : 'en');

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  bool _show3DBuildings = true;
  bool get show3DBuildings => _show3DBuildings;

  bool _voiceGuidance = true;
  bool get voiceGuidance => _voiceGuidance;

  final bool _offlineMapReady = true;
  bool get offlineMapReady => _offlineMapReady;

  CampusBuilding? _selectedBuilding;
  CampusBuilding? get selectedBuilding => _selectedBuilding;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  BuildingCategory? _selectedCategory;
  BuildingCategory? get selectedCategory => _selectedCategory;

  final List<String> _recentSearches = [
    'Computer Science Lab 3',
    'Registrar Office',
    'Student Cafeteria 1',
    'ICT Center',
  ];
  List<String> get recentSearches => List.unmodifiable(_recentSearches);

  final Map<String, SavedPlace> _savedPlaces = {};
  List<SavedPlace> get savedPlaces => _savedPlaces.values.toList();

  void setLanguage(dynamic lang) {
    if (lang is AppLanguage) {
      _currentLanguage = lang;
    } else if (lang is String) {
      if (lang == 'am') {
        _currentLanguage = AppLanguage.amharic;
      } else if (lang == 'om') {
        _currentLanguage = AppLanguage.afaanOromo;
      } else {
        _currentLanguage = AppLanguage.english;
      }
    }
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  void toggle3DBuildings(bool value) {
    _show3DBuildings = value;
    notifyListeners();
  }

  void toggleVoiceGuidance(bool value) {
    _voiceGuidance = value;
    notifyListeners();
  }

  void setSelectedBuilding(CampusBuilding? building) {
    _selectedBuilding = building;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(BuildingCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void addRecentSearch(String term) {
    if (term.trim().isEmpty) return;
    _recentSearches.remove(term);
    _recentSearches.insert(0, term);
    if (_recentSearches.length > 8) {
      _recentSearches.removeLast();
    }
    notifyListeners();
  }

  void removeRecentSearch(String term) {
    _recentSearches.remove(term);
    notifyListeners();
  }

  void clearRecentSearches() {
    _recentSearches.clear();
    notifyListeners();
  }

  bool isBuildingSaved(String buildingId) {
    return _savedPlaces.containsKey(buildingId);
  }

  void toggleSaveBuilding(String buildingId, {String note = ''}) {
    if (_savedPlaces.containsKey(buildingId)) {
      _savedPlaces.remove(buildingId);
    } else {
      _savedPlaces[buildingId] = SavedPlace(
        buildingId: buildingId,
        customNote: note.isEmpty ? 'My saved campus spot' : note,
        savedAt: DateTime.now(),
      );
    }
    notifyListeners();
  }

  void removeSavedPlace(String buildingId) {
    _savedPlaces.remove(buildingId);
    notifyListeners();
  }

  void _initDefaultSavedPlaces() {
    _savedPlaces['ddu-lib-01'] = SavedPlace(
      buildingId: 'ddu-lib-01',
      customNote: 'My afternoon study desk near 2nd floor window',
      savedAt: DateTime.now().subtract(const Duration(days: 2)),
    );
    _savedPlaces['ddu-cs-lab3'] = SavedPlace(
      buildingId: 'ddu-cs-lab3',
      customNote: 'Networking and coding practicals room',
      savedAt: DateTime.now().subtract(const Duration(days: 5)),
    );
    _savedPlaces['ddu-cafe-01'] = SavedPlace(
      buildingId: 'ddu-cafe-01',
      customNote: 'Grab traditional Ethiopian coffee & lunch here',
      savedAt: DateTime.now().subtract(const Duration(days: 7)),
    );
    _savedPlaces['ddu-admin-01'] = SavedPlace(
      buildingId: 'ddu-admin-01',
      customNote: 'Submit semester clearance documents',
      savedAt: DateTime.now().subtract(const Duration(days: 10)),
    );
  }

  // Campus Data Store for Dire Dawa University loaded from OpenStreetMap
  final List<CampusBuilding> allBuildings = List.from(DduOsmData.allCampusBuildings);

  CampusBuilding get wanaGate => DduOsmData.wanaGate;
  CampusBuilding get toniGate => DduOsmData.toniGate;
  CampusBuilding get mermessaGate => DduOsmData.mermessaGate;
  List<CampusBuilding> get allGates => DduOsmData.allGates;

  // Navigation Steps for DDU Main Library
  final List<NavigationStep> sampleWalkingSteps = const [
    NavigationStep(
      maneuver: ManeuverType.turnRight,
      instruction: 'In 45 m, Turn right past Tech Faculty',
      secondaryInstruction: 'Then continue straight toward Main Library',
      distanceMeters: 45,
      landmarkReference: 'Passing Faculty of Technology Block A on your right',
    ),
    NavigationStep(
      maneuver: ManeuverType.straight,
      instruction: 'Continue straight along Academic Promenade',
      secondaryInstruction: 'Keep between ICT Center and Central Green Lawn',
      distanceMeters: 110,
      landmarkReference: 'ICT Center is visible on your left',
    ),
    NavigationStep(
      maneuver: ManeuverType.slightLeft,
      instruction: 'Turn slight left toward Main Library Entrance',
      secondaryInstruction: 'Proceed up the paved pedestrian ramp',
      distanceMeters: 40,
      landmarkReference: 'Library glass facade and entrance columns ahead',
    ),
    NavigationStep(
      maneuver: ManeuverType.arrive,
      instruction: 'Arrive at DDU Main Library (Floor 1 Entrance)',
      secondaryInstruction: 'Destination is directly in front of you',
      distanceMeters: 15,
      landmarkReference: 'Ground Floor entrance doors',
    ),
  ];

  List<CampusBuilding> get filteredBuildings {
    final cleanQuery = _searchQuery.trim().toLowerCase();
    return allBuildings.where((b) {
      final matchesQuery = cleanQuery.isEmpty ||
          b.name.toLowerCase().contains(cleanQuery) ||
          b.amharicName.toLowerCase().contains(cleanQuery) ||
          b.oromoName.toLowerCase().contains(cleanQuery) ||
          b.code.toLowerCase().contains(cleanQuery) ||
          b.landmarkTag.toLowerCase().contains(cleanQuery) ||
          b.description.toLowerCase().contains(cleanQuery) ||
          (cleanQuery == 'gate' && b.category == BuildingCategory.gates) ||
          (cleanQuery == 'gates' && b.category == BuildingCategory.gates);

      final matchesCategory =
          _selectedCategory == null || b.category == _selectedCategory;

      return matchesQuery && matchesCategory;
    }).toList();
  }

  CampusBuilding? findBuildingById(String id) {
    try {
      return allBuildings.firstWhere((b) => b.id == id);
    } catch (_) {
      // Fallback aliases
      if (id.contains('gate') || id.contains('wana')) {
        return wanaGate;
      }
      return null;
    }
  }

  CampusBuilding? getBuildingById(String id) => findBuildingById(id);

  void toggleBookmark(String buildingId, {String? note}) {
    toggleSaveBuilding(buildingId, note: note ?? '');
  }

  void selectBuilding(CampusBuilding? building) {
    setSelectedBuilding(building);
  }

  CampusBuilding? findBuildingByQr(String qrCode) {
    final clean = qrCode.trim().toLowerCase();
    try {
      return allBuildings.firstWhere((b) {
        final bCode = b.code.toLowerCase();
        final bId = b.id.toLowerCase();
        return bCode.contains(clean) ||
            clean.contains(bCode) ||
            bId.contains(clean) ||
            (clean.contains('wana') && bId.contains('wana')) ||
            (clean.contains('toni') && bId.contains('toni')) ||
            (clean.contains('merm') && bId.contains('merm')) ||
            (clean.contains('tech') && bId.contains('tech')) ||
            (clean.contains('lib') && bId.contains('lib')) ||
            (clean.contains('caf') && bId.contains('cafe')) ||
            (clean.contains('ict') && bId.contains('ict'));
      });
    } catch (_) {
      return null;
    }
  }
}
