import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/campus_models.dart';
import 'location_service.dart';

enum NavigationPhase {
  offRoadApproach,
  headOut,
  approachingTurn,
  turnNow,
  wrongDirection,
  moveBackward,
  arrived,
}

class NavigationGuidanceState {
  final NavigationPhase phase;
  final ManeuverType maneuver;
  final String instruction;
  final String secondaryInstruction;
  final double distanceToNextManeuver;
  final double totalRemainingMeters;
  final int etaMinutes;
  final LatLng? offRoadSnapPoint;
  final bool isOffRoad;
  final bool isWarning;
  final double targetBearing;
  final double headingDelta;
  final List<LatLng> activeRoutePolyline;
  final int currentWaypointIndex;

  const NavigationGuidanceState({
    required this.phase,
    required this.maneuver,
    required this.instruction,
    required this.secondaryInstruction,
    required this.distanceToNextManeuver,
    required this.totalRemainingMeters,
    required this.etaMinutes,
    this.offRoadSnapPoint,
    this.isOffRoad = false,
    this.isWarning = false,
    required this.targetBearing,
    required this.headingDelta,
    required this.activeRoutePolyline,
    required this.currentWaypointIndex,
  });

  Color get themeColor {
    switch (phase) {
      case NavigationPhase.offRoadApproach:
        return const Color(0xFF0284C7); // Sky Blue
      case NavigationPhase.turnNow:
        return const Color(0xFFF59E0B); // Amber Alert
      case NavigationPhase.approachingTurn:
        return const Color(0xFF38BDF8); // Light Cyan
      case NavigationPhase.headOut:
        return const Color(0xFF10B981); // Emerald Green
      case NavigationPhase.wrongDirection:
        return const Color(0xFFEF4444); // Bright Red
      case NavigationPhase.moveBackward:
        return const Color(0xFFDC2626); // Crimson Red
      case NavigationPhase.arrived:
        return const Color(0xFF10B981); // Emerald Green
    }
  }

  IconData get bannerIcon {
    switch (phase) {
      case NavigationPhase.offRoadApproach:
        return Icons.alt_route_rounded;
      case NavigationPhase.turnNow:
        return maneuver == ManeuverType.turnLeft ? Icons.turn_left_rounded : Icons.turn_right_rounded;
      case NavigationPhase.approachingTurn:
        return maneuver == ManeuverType.turnLeft ? Icons.turn_slight_left_rounded : Icons.turn_slight_right_rounded;
      case NavigationPhase.headOut:
        return Icons.arrow_upward_rounded;
      case NavigationPhase.wrongDirection:
        return Icons.warning_amber_rounded;
      case NavigationPhase.moveBackward:
        return Icons.u_turn_left_rounded;
      case NavigationPhase.arrived:
        return Icons.flag_rounded;
    }
  }
}

class ActiveNavigationService extends ChangeNotifier {
  static final ActiveNavigationService _instance = ActiveNavigationService._internal();
  factory ActiveNavigationService() => _instance;
  ActiveNavigationService._internal();

  final LocationService _locationService = LocationService();

  CampusBuilding? _destination;
  CampusBuilding? get destination => _destination;

  NavigationGuidanceState? _currentState;
  NavigationGuidanceState? get currentState => _currentState;

  bool _isNavigating = false;
  bool get isNavigating => _isNavigating;

  // Track if user was previously prompted to turn and has completed it
  bool _hasTriggeredTurnNow = false;
  int _lastTurnedJunctionIndex = -1;

  // Campus Walkway network segments
  static final List<List<LatLng>> campusWalkways = [
    // Main Gate Promenade to Senate & Academic Spine
    [
      const LatLng(9.61915, 41.84022), // Main Gate
      const LatLng(9.61980, 41.84090),
      const LatLng(9.62025, 41.84128), // Senate Hall
      const LatLng(9.62102, 41.84152), // Tech Faculty
      const LatLng(9.62151, 41.84205), // Central Quad
      const LatLng(9.62182, 41.84275), // Main Library
    ],
    // Library to Dormitories Spine
    [
      const LatLng(9.62182, 41.84275), // Library
      const LatLng(9.62242, 41.84180), // CNCS
      const LatLng(9.62350, 41.84220), // Female Dorms
    ],
    // Tech Faculty to Cafeteria & Student Union
    [
      const LatLng(9.62102, 41.84152), // Tech Faculty
      const LatLng(9.62055, 41.84348), // CBE
      const LatLng(9.62120, 41.84360), // Student Union
      const LatLng(9.62085, 41.84432), // Cafeteria 1
      const LatLng(9.62215, 41.84485), // Cafeteria 2
      const LatLng(9.62310, 41.84410), // Male Dorms
    ],
    // South Path to Clinic & Sports Stadium
    [
      const LatLng(9.62025, 41.84128), // Senate
      const LatLng(9.61985, 41.84452), // Health Clinic
      const LatLng(9.61860, 41.84380), // Stadium
    ],
    // Mosque connector
    [
      const LatLng(9.62102, 41.84152),
      const LatLng(9.62200, 41.84110),
      const LatLng(9.62290, 41.84080), // Mosque
    ],
  ];

  void startNavigation(CampusBuilding dest) {
    _destination = dest;
    _isNavigating = true;
    _hasTriggeredTurnNow = false;
    _lastTurnedJunctionIndex = -1;

    _locationService.removeListener(_onLocationOrHeadingChanged);
    _locationService.addListener(_onLocationOrHeadingChanged);

    _updateGuidance();
    notifyListeners();
  }

  void stopNavigation() {
    _isNavigating = false;
    _destination = null;
    _currentState = null;
    _locationService.removeListener(_onLocationOrHeadingChanged);
    notifyListeners();
  }

  void _onLocationOrHeadingChanged() {
    if (!_isNavigating || _destination == null) return;
    _updateGuidance();
  }

  void _updateGuidance() {
    final dest = _destination;
    if (dest == null) return;

    final userLoc = _locationService.currentLocation;
    final userHeading = _locationService.headingDegrees;
    final destLoc = dest.coordinates;

    // 1. Check distance to final destination
    final distToDest = _locationService.calculateDistanceMeters(userLoc, destLoc);
    if (distToDest <= 10.0) {
      _currentState = NavigationGuidanceState(
        phase: NavigationPhase.arrived,
        maneuver: ManeuverType.arrive,
        instruction: 'You have arrived at ${dest.name}',
        secondaryInstruction: 'Destination is directly in front of you',
        distanceToNextManeuver: distToDest,
        totalRemainingMeters: distToDest,
        etaMinutes: 0,
        targetBearing: userHeading,
        headingDelta: 0,
        activeRoutePolyline: [userLoc, destLoc],
        currentWaypointIndex: 0,
      );
      notifyListeners();
      return;
    }

    // 2. Off-Road Detection: Find closest projection point on campus walkway network
    final snapResult = _findClosestPointOnWalkways(userLoc);
    final distanceToRoad = snapResult.distanceMeters;
    final roadSnapPoint = snapResult.closestPoint;

    // Build the dynamic route polyline
    final routePoints = _generateDynamicPath(userLoc, roadSnapPoint, destLoc, distanceToRoad);

    // If user is more than 8 meters away from the walkway, activate Off-Road Guidance Mode!
    if (distanceToRoad > 8.0) {
      final bearingToRoad = _locationService.calculateBearing(userLoc, roadSnapPoint);
      final headingDelta = _calculateHeadingDelta(userHeading, bearingToRoad);

      _currentState = NavigationGuidanceState(
        phase: NavigationPhase.offRoadApproach,
        maneuver: ManeuverType.offRoadConnect,
        instruction: 'Head towards walkway (${distanceToRoad.round()}m)',
        secondaryInstruction: 'Follow the connector arrow to join the campus road',
        distanceToNextManeuver: distanceToRoad,
        totalRemainingMeters: distToDest,
        etaMinutes: _locationService.calculateWalkingMinutes(userLoc, destLoc),
        offRoadSnapPoint: roadSnapPoint,
        isOffRoad: true,
        targetBearing: bearingToRoad,
        headingDelta: headingDelta,
        activeRoutePolyline: routePoints,
        currentWaypointIndex: 0,
      );
      notifyListeners();
      return;
    }

    // 3. User is On-Road: evaluate waypoints along route
    int targetIdx = 1;
    if (routePoints.length > 2) {
      for (int i = 0; i < routePoints.length - 1; i++) {
        final d = _locationService.calculateDistanceMeters(userLoc, routePoints[i]);
        if (d < 12.0 && i + 1 < routePoints.length) {
          targetIdx = i + 1;
        }
      }
    }
    targetIdx = targetIdx.clamp(1, math.max(1, routePoints.length - 1));

    final targetPoint = routePoints[targetIdx];
    final distanceToTarget = _locationService.calculateDistanceMeters(userLoc, targetPoint);
    final targetBearing = _locationService.calculateBearing(userLoc, targetPoint);
    final headingDelta = _calculateHeadingDelta(userHeading, targetBearing);

    // 4. Direction Checks: Wrong Direction & Move Backward
    // If heading delta >= 135°, user is walking or facing backwards (opposite)
    if (headingDelta >= 135.0) {
      _currentState = NavigationGuidanceState(
        phase: NavigationPhase.moveBackward,
        maneuver: ManeuverType.uTurn,
        instruction: 'Move backward / Make a U-turn',
        secondaryInstruction: 'You are moving away from ${dest.name}',
        distanceToNextManeuver: distanceToTarget,
        totalRemainingMeters: distToDest,
        etaMinutes: _locationService.calculateWalkingMinutes(userLoc, destLoc),
        isWarning: true,
        targetBearing: targetBearing,
        headingDelta: headingDelta,
        activeRoutePolyline: routePoints,
        currentWaypointIndex: targetIdx,
      );
      notifyListeners();
      return;
    }

    // If heading delta between 85° and 135°, wrong direction drift
    if (headingDelta >= 85.0) {
      final turnDir = _determineTurnSide(userHeading, targetBearing);
      _currentState = NavigationGuidanceState(
        phase: NavigationPhase.wrongDirection,
        maneuver: ManeuverType.wrongDirection,
        instruction: 'Wrong direction! Turn $turnDir',
        secondaryInstruction: 'Re-align your direction with the guide arrow',
        distanceToNextManeuver: distanceToTarget,
        totalRemainingMeters: distToDest,
        etaMinutes: _locationService.calculateWalkingMinutes(userLoc, destLoc),
        isWarning: true,
        targetBearing: targetBearing,
        headingDelta: headingDelta,
        activeRoutePolyline: routePoints,
        currentWaypointIndex: targetIdx,
      );
      notifyListeners();
      return;
    }

    // 5. Turn Junction Calculation
    // Check if there is an upcoming corner after targetPoint
    ManeuverType nextManeuver = ManeuverType.straight;
    double cornerAngle = 0.0;
    if (targetIdx + 1 < routePoints.length) {
      final nextNextPoint = routePoints[targetIdx + 1];
      final currentLegBearing = _locationService.calculateBearing(userLoc, targetPoint);
      final nextLegBearing = _locationService.calculateBearing(targetPoint, nextNextPoint);
      cornerAngle = (nextLegBearing - currentLegBearing + 360) % 360;
      if (cornerAngle > 180) cornerAngle -= 360;

      if (cornerAngle > 35) {
        nextManeuver = ManeuverType.turnRight;
      } else if (cornerAngle < -35) {
        nextManeuver = ManeuverType.turnLeft;
      }
    }

    // Exact Moment Turn Triggering:
    // If approaching junction within <= 7 meters and there is an actual turn:
    if (distanceToTarget <= 7.0 && nextManeuver != ManeuverType.straight) {
      _hasTriggeredTurnNow = true;
      _lastTurnedJunctionIndex = targetIdx;

      final turnStr = nextManeuver == ManeuverType.turnRight ? 'Turn right' : 'Turn left';
      _currentState = NavigationGuidanceState(
        phase: NavigationPhase.turnNow,
        maneuver: nextManeuver,
        instruction: '$turnStr now',
        secondaryInstruction: 'Proceed into the next walkway path',
        distanceToNextManeuver: distanceToTarget,
        totalRemainingMeters: distToDest,
        etaMinutes: _locationService.calculateWalkingMinutes(userLoc, destLoc),
        targetBearing: targetBearing,
        headingDelta: headingDelta,
        activeRoutePolyline: routePoints,
        currentWaypointIndex: targetIdx,
      );
      notifyListeners();
      return;
    }

    // In 8m - 20m window: Approaching turn
    if (distanceToTarget <= 22.0 && nextManeuver != ManeuverType.straight) {
      final turnStr = nextManeuver == ManeuverType.turnRight ? 'Turn right' : 'Turn left';
      _currentState = NavigationGuidanceState(
        phase: NavigationPhase.approachingTurn,
        maneuver: nextManeuver,
        instruction: 'In ${distanceToTarget.round()}m, $turnStr',
        secondaryInstruction: 'Prepare to turn at the upcoming intersection',
        distanceToNextManeuver: distanceToTarget,
        totalRemainingMeters: distToDest,
        etaMinutes: _locationService.calculateWalkingMinutes(userLoc, destLoc),
        targetBearing: targetBearing,
        headingDelta: headingDelta,
        activeRoutePolyline: routePoints,
        currentWaypointIndex: targetIdx,
      );
      notifyListeners();
      return;
    }

    // 6. User has turned onto the new corridor: State becomes "Head Out"
    final isAligingAfterTurn = _hasTriggeredTurnNow && _lastTurnedJunctionIndex == targetIdx - 1;
    final instruction = isAligingAfterTurn
        ? 'Head out straight along walkway'
        : 'Continue straight';
    final secondary = isAligingAfterTurn
        ? 'Walkway path is confirmed. Continue toward ${dest.name}'
        : 'Proceed along the highlighted walkway';

    _currentState = NavigationGuidanceState(
      phase: NavigationPhase.headOut,
      maneuver: ManeuverType.headOut,
      instruction: instruction,
      secondaryInstruction: secondary,
      distanceToNextManeuver: distanceToTarget,
      totalRemainingMeters: distToDest,
      etaMinutes: _locationService.calculateWalkingMinutes(userLoc, destLoc),
      targetBearing: targetBearing,
      headingDelta: headingDelta,
      activeRoutePolyline: routePoints,
      currentWaypointIndex: targetIdx,
    );
    notifyListeners();
  }

  String _determineTurnSide(double userHeading, double targetBearing) {
    double diff = (targetBearing - userHeading + 360) % 360;
    if (diff > 180) diff -= 360;
    return diff > 0 ? 'right' : 'left';
  }

  double _calculateHeadingDelta(double h1, double h2) {
    double diff = (h1 - h2).abs() % 360;
    return diff > 180 ? 360 - diff : diff;
  }

  _SnapResult _findClosestPointOnWalkways(LatLng p) {
    double minDistance = double.infinity;
    LatLng bestPoint = p;

    for (final walkway in campusWalkways) {
      for (int i = 0; i < walkway.length - 1; i++) {
        final a = walkway[i];
        final b = walkway[i + 1];
        final proj = _projectPointOnSegment(p, a, b);
        final d = _locationService.calculateDistanceMeters(p, proj);
        if (d < minDistance) {
          minDistance = d;
          bestPoint = proj;
        }
      }
    }
    return _SnapResult(closestPoint: bestPoint, distanceMeters: minDistance);
  }

  LatLng _projectPointOnSegment(LatLng p, LatLng a, LatLng b) {
    final dx = b.longitude - a.longitude;
    final dy = b.latitude - a.latitude;
    if (dx == 0 && dy == 0) return a;

    final t = ((p.longitude - a.longitude) * dx + (p.latitude - a.latitude) * dy) / (dx * dx + dy * dy);
    final clampedT = t.clamp(0.0, 1.0);
    return LatLng(a.latitude + clampedT * dy, a.longitude + clampedT * dx);
  }

  List<LatLng> _generateDynamicPath(LatLng userLoc, LatLng snapRoadPoint, LatLng destLoc, double offRoadDist) {
    final path = <LatLng>[userLoc];

    // If far from road, first waypoint is the snap point on the road
    if (offRoadDist > 8.0) {
      path.add(snapRoadPoint);
    }

    final allNodes = <LatLng>[
      const LatLng(9.61915, 41.84022), // Main Gate
      const LatLng(9.61980, 41.84090),
      const LatLng(9.62025, 41.84128), // Senate Hall
      const LatLng(9.62102, 41.84152), // Tech Faculty
      const LatLng(9.62151, 41.84205), // Central Quad
      const LatLng(9.62182, 41.84275), // Main Library
      const LatLng(9.62242, 41.84180), // CNCS
      const LatLng(9.62055, 41.84348), // CBE
      const LatLng(9.62120, 41.84360), // Student Union
      const LatLng(9.62085, 41.84432), // Cafeteria 1
    ];

    LatLng nearestToRoad = snapRoadPoint;
    double minRoadDist = double.infinity;
    for (final node in allNodes) {
      final d = _locationService.calculateDistanceMeters(snapRoadPoint, node);
      if (d < minRoadDist) {
        minRoadDist = d;
        nearestToRoad = node;
      }
    }

    LatLng nearestToDest = allNodes.first;
    double minDestDist = double.infinity;
    for (final node in allNodes) {
      final d = _locationService.calculateDistanceMeters(destLoc, node);
      if (d < minDestDist) {
        minDestDist = d;
        nearestToDest = node;
      }
    }

    if (nearestToRoad != userLoc && !path.contains(nearestToRoad)) {
      path.add(nearestToRoad);
    }

    const centralJunction = LatLng(9.62151, 41.84205);
    if (nearestToRoad != centralJunction && nearestToDest != centralJunction) {
      if (!path.contains(centralJunction)) {
        path.add(centralJunction);
      }
    }

    if (!path.contains(nearestToDest)) {
      path.add(nearestToDest);
    }

    if (!path.contains(destLoc)) {
      path.add(destLoc);
    }

    return path;
  }
}

class _SnapResult {
  final LatLng closestPoint;
  final double distanceMeters;
  const _SnapResult({required this.closestPoint, required this.distanceMeters});
}
