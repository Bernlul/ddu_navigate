import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../models/campus_models.dart';
import 'ddu_osm_data.dart';

enum GpsStatus {
  initializing,
  permissionDenied,
  permissionDeniedForever,
  serviceDisabled,
  liveTracking,
  simulatedCampus,
  outOfService,
  error,
}

class LocationService extends ChangeNotifier {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal() {
    initLocationService();
  }

  // Dire Dawa University Campus Reference Anchor (Main Quad near Tech & Library)
  static const LatLng dduCampusCenter = LatLng(9.62120, 41.84230);
  
  // Key Official Campus Gates
  static const LatLng dduWanaGate = LatLng(9.61965, 41.83705); // Wana Gate (Main Entrance)
  static const LatLng dduToniGate = LatLng(9.62290, 41.83789); // Toni Gate (North-West)
  static const LatLng dduMermessaGate = LatLng(9.61594, 41.83761); // Mermessa Gate (South-West)
  static const LatLng dduMainGate = dduWanaGate;

  GpsStatus _status = GpsStatus.initializing;
  GpsStatus get status => _status;

  LocationPermission _permission = LocationPermission.denied;
  LocationPermission get permission => _permission;
  bool get hasLocationPermission =>
      _permission == LocationPermission.always || _permission == LocationPermission.whileInUse;
  bool get isPermissionDeniedForever => _permission == LocationPermission.deniedForever;
  bool get isLocationServiceDisabled => _status == GpsStatus.serviceDisabled;

  bool _hasPromptedPermission = false;
  bool get hasPromptedPermission => _hasPromptedPermission;
  void markPermissionPrompted() {
    _hasPromptedPermission = true;
  }

  LatLng _currentLocation = dduCampusCenter;
  LatLng get currentLocation => _currentLocation;

  bool _isInsideCampus = true;
  bool get isInsideCampus => _isInsideCampus;
  bool get isOutOfService => !_isInsideCampus;

  CampusBuilding? _nearestBuilding;
  CampusBuilding? get nearestBuilding => _nearestBuilding;

  double _distanceToNearestBuildingMeters = 0.0;
  double get distanceToNearestBuildingMeters => _distanceToNearestBuildingMeters;

  double _accuracyMeters = 5.0;
  double get accuracyMeters => _accuracyMeters;

  double _headingDegrees = 45.0;
  double get headingDegrees => _headingDegrees;

  double _speedMps = 0.0;
  double get speedMps => _speedMps;

  bool _isSimulated = false;
  bool get isSimulated => _isSimulated;

  String _statusMessage = 'Initializing phone GPS...';
  String get statusMessage => _statusMessage;

  StreamSubscription<Position>? _positionSubscription;
  Timer? _simulationTimer;
  int _simulationStep = 0;

  // List of simulated walking waypoints across DDU campus connecting the gates
  static const List<LatLng> _campusWalkingPath = [
    dduWanaGate, // Wana Gate (Main Gate)
    LatLng(9.61980, 41.84090), // Gate Promenade
    LatLng(9.62025, 41.84128), // Admin & Senate Building
    LatLng(9.62102, 41.84152), // Tech Faculty Block A
    LatLng(9.62151, 41.84205), // Central ICT Center
    LatLng(9.62182, 41.84275), // DDU Main Library
    LatLng(9.62120, 41.84360), // Student Union Quad
    LatLng(9.62085, 41.84432), // Student Cafeteria 1
    LatLng(9.62215, 41.84485), // Cafeteria 2
    LatLng(9.62250, 41.83968), // Block 30
    dduToniGate, // Toni Gate
    dduMermessaGate, // Mermessa Gate
  ];

  // Outside campus coordinates (Dire Dawa town) for testing "Out of Service"
  static const List<LatLng> _outsideCampusPath = [
    LatLng(9.60500, 41.82000), // Taiwan Market / City Center
    LatLng(9.60800, 41.82500), // Kebele 01 Area
    LatLng(9.61000, 41.83000), // Near Airport Road (Outside Campus)
  ];

  /// Initialize and check current status
  Future<void> initLocationService() async {
    _status = GpsStatus.initializing;
    _statusMessage = 'Checking GPS access...';
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _status = GpsStatus.serviceDisabled;
        _statusMessage = 'Phone location services are disabled.';
        _fallbackToCampusDefault();
        notifyListeners();
        return;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      _permission = perm;

      if (perm == LocationPermission.denied) {
        _status = GpsStatus.permissionDenied;
        _statusMessage = 'Location permission not granted yet.';
        _fallbackToCampusDefault();
        notifyListeners();
        return;
      }

      if (perm == LocationPermission.deniedForever) {
        _status = GpsStatus.permissionDeniedForever;
        _statusMessage = 'Location permissions denied. Enable in Settings.';
        _fallbackToCampusDefault();
        notifyListeners();
        return;
      }

      // Permissions are already granted! Engage live GPS
      _startLivePositionStream();
      await refreshExactLocation();
    } catch (e) {
      debugPrint('Error initializing location: $e');
      _status = GpsStatus.error;
      _statusMessage = 'GPS Error: $e';
      _fallbackToCampusDefault();
      notifyListeners();
    }
  }

  /// Request location permissions interactively from user
  Future<bool> requestLocationPermission() async {
    try {
      _hasPromptedPermission = true;

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _status = GpsStatus.serviceDisabled;
        _statusMessage = 'Location services are turned off. Please turn on GPS.';
        notifyListeners();
        await Geolocator.openLocationSettings();
        return false;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }

      _permission = perm;

      if (perm == LocationPermission.denied) {
        _status = GpsStatus.permissionDenied;
        _statusMessage = 'Location permission denied. Tap to grant.';
        _fallbackToCampusDefault();
        notifyListeners();
        return false;
      }

      if (perm == LocationPermission.deniedForever) {
        _status = GpsStatus.permissionDeniedForever;
        _statusMessage = 'Location permissions denied. Grant in Settings.';
        _fallbackToCampusDefault();
        notifyListeners();
        await Geolocator.openAppSettings();
        return false;
      }

      // Permission granted! Start tracking immediately
      _startLivePositionStream();
      await refreshExactLocation();
      return true;
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      _status = GpsStatus.error;
      _statusMessage = 'GPS Error: $e';
      notifyListeners();
      return false;
    }
  }

  /// Fetch immediate exact fix from phone GPS hardware
  Future<void> refreshExactLocation() async {
    if (_isSimulated) return;

    try {
      // 1. Immediately read cached position for instant UI rendering
      final cachedPos = await Geolocator.getLastKnownPosition();
      if (cachedPos != null && !_isSimulated) {
        _updateFromPosition(cachedPos);
      }

      // 2. Fetch fresh high-precision GPS coordinate
      final locationSettings = defaultTargetPlatform == TargetPlatform.android
          ? AndroidSettings(
              accuracy: LocationAccuracy.bestForNavigation,
              distanceFilter: 1,
              intervalDuration: const Duration(seconds: 1),
            )
          : defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS
              ? AppleSettings(
                  accuracy: LocationAccuracy.bestForNavigation,
                  distanceFilter: 1,
                  activityType: ActivityType.fitness,
                  pauseLocationUpdatesAutomatically: false,
                )
              : const LocationSettings(
                  accuracy: LocationAccuracy.high,
                  distanceFilter: 1,
                );

      final freshPos = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );
      if (!_isSimulated) {
        _updateFromPosition(freshPos);
      }
    } catch (e) {
      debugPrint('Error refreshing exact location: $e');
    }
  }

  void _startLivePositionStream() {
    _cancelPositionStream();
    _isSimulated = false;

    final locationSettings = defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: 1, // update every 1 meter as user walks
            intervalDuration: const Duration(seconds: 1),
          )
        : defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS
            ? AppleSettings(
                accuracy: LocationAccuracy.bestForNavigation,
                distanceFilter: 1,
                activityType: ActivityType.fitness,
                pauseLocationUpdatesAutomatically: false,
              )
            : const LocationSettings(
                accuracy: LocationAccuracy.high,
                distanceFilter: 1,
              );

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      (Position position) {
        _updateFromPosition(position);
      },
      onError: (err) {
        debugPrint('Location stream error: $err');
        _status = GpsStatus.error;
        _statusMessage = 'GPS signal lost';
        notifyListeners();
      },
    );
  }

  void _updateNearestBuilding() {
    final all = DduOsmData.allCampusBuildings;
    if (all.isEmpty) return;

    CampusBuilding? closest;
    double minDistance = double.infinity;

    for (final b in all) {
      final dist = calculateDistanceMeters(_currentLocation, b.coordinates);
      if (dist < minDistance) {
        minDistance = dist;
        closest = b;
      }
    }

    _nearestBuilding = closest;
    _distanceToNearestBuildingMeters = minDistance;
  }

  void _updateFromPosition(Position pos) {
    final newLoc = LatLng(pos.latitude, pos.longitude);
    _currentLocation = newLoc;
    _accuracyMeters = pos.accuracy;
    _headingDegrees = pos.heading > 0 ? pos.heading : _headingDegrees;
    _speedMps = pos.speed >= 0 ? pos.speed : 0.0;

    _updateNearestBuilding();

    // Check if user is inside Dire Dawa University campus boundary polygon
    final isInside = DduOsmData.isInsideCampus(newLoc);
    _isInsideCampus = isInside;

    if (!isInside) {
      _status = GpsStatus.outOfService;
      final distToWana = calculateDistanceMeters(newLoc, dduWanaGate);
      final km = (distToWana / 1000).toStringAsFixed(1);
      _statusMessage = 'Out of Service • Outside DDU Campus (${km}km from Wana Gate)';
    } else {
      _status = GpsStatus.liveTracking;
      final nearestName = _nearestBuilding?.name ?? 'Campus';
      final m = _distanceToNearestBuildingMeters.round();
      _statusMessage = 'Inside DDU Campus • Near $nearestName (${m}m) • ±${_accuracyMeters.toStringAsFixed(0)}m';
    }

    notifyListeners();
  }

  void _fallbackToCampusDefault() {
    _currentLocation = dduWanaGate;
    _isInsideCampus = true;
    _accuracyMeters = 8.0;
    _updateNearestBuilding();
  }

  /// Toggle or switch to simulated campus walk (useful for testing on campus paths)
  void toggleSimulationMode() {
    if (_isSimulated) {
      // Re-engage live GPS
      _cancelSimulation();
      initLocationService();
    } else {
      // Start simulated campus navigation
      _startSimulation();
    }
  }

  /// Explicitly trigger outside-campus simulation to test the "Out of Service" state
  void toggleOutsideCampusSimulation() {
    _cancelPositionStream();
    _isSimulated = true;
    _isInsideCampus = false;
    _status = GpsStatus.outOfService;
    _currentLocation = _outsideCampusPath.first;
    _accuracyMeters = 15.0;
    _statusMessage = 'Out of Service • Outside DDU Campus (3.2km away)';
    _updateNearestBuilding();

    _simulationTimer?.cancel();
    _simulationTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      _simulationStep = (_simulationStep + 1) % _outsideCampusPath.length;
      final nextLoc = _outsideCampusPath[_simulationStep];
      _headingDegrees = calculateBearing(_currentLocation, nextLoc);
      _currentLocation = nextLoc;
      _speedMps = 1.2;
      _updateNearestBuilding();
      notifyListeners();
    });

    notifyListeners();
  }

  void _startSimulation() {
    _cancelPositionStream();
    _isSimulated = true;
    _isInsideCampus = true;
    _status = GpsStatus.simulatedCampus;
    _statusMessage = 'Campus Walk Simulation • Inside DDU';
    _simulationStep = 0;
    _currentLocation = _campusWalkingPath.first;
    _accuracyMeters = 3.5;
    _updateNearestBuilding();

    _simulationTimer?.cancel();
    _simulationTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      _simulationStep = (_simulationStep + 1) % _campusWalkingPath.length;
      final nextLoc = _campusWalkingPath[_simulationStep];
      _headingDegrees = calculateBearing(_currentLocation, nextLoc);
      _currentLocation = nextLoc;
      _isInsideCampus = DduOsmData.isInsideCampus(nextLoc);
      _speedMps = 1.3; // standard walking speed ~ 4.7 km/h
      _updateNearestBuilding();
      notifyListeners();
    });

    notifyListeners();
  }

  void _cancelSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
  }

  void _cancelPositionStream() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  /// Re-request location permissions or open app settings
  Future<void> requestPermissionsOrOpenSettings() async {
    await requestLocationPermission();
  }

  /// Sets location to a specific campus building or coordinate (manual snap)
  void setManualCampusLocation(LatLng point) {
    _currentLocation = point;
    _isSimulated = true;
    _isInsideCampus = DduOsmData.isInsideCampus(point);
    _updateNearestBuilding();
    if (_isInsideCampus) {
      _status = GpsStatus.simulatedCampus;
      _statusMessage = 'Snapped to Campus Location';
    } else {
      _status = GpsStatus.outOfService;
      _statusMessage = 'Out of Service • Outside DDU Campus';
    }
    notifyListeners();
  }

  /// Calculate distance in meters between two coordinates
  double calculateDistanceMeters(LatLng from, LatLng to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }

  /// Estimated walking duration in minutes
  int calculateWalkingMinutes(LatLng from, LatLng to) {
    final meters = calculateDistanceMeters(from, to);
    // Average walking speed: 1.25 meters/second = 75 meters/minute
    final minutes = (meters / 75.0).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  /// Calculate compass bearing from point A to point B in degrees (0 - 360)
  double calculateBearing(LatLng start, LatLng dest) {
    final startLat = start.latitude * (math.pi / 180.0);
    final startLng = start.longitude * (math.pi / 180.0);
    final endLat = dest.latitude * (math.pi / 180.0);
    final endLng = dest.longitude * (math.pi / 180.0);

    final dLng = endLng - startLng;
    final y = math.sin(dLng) * math.cos(endLat);
    final x = math.cos(startLat) * math.sin(endLat) -
        math.sin(startLat) * math.cos(endLat) * math.cos(dLng);

    double bearing = math.atan2(y, x) * (180.0 / math.pi);
    return (bearing + 360.0) % 360.0;
  }

  @override
  void dispose() {
    _cancelPositionStream();
    _cancelSimulation();
    super.dispose();
  }
}
