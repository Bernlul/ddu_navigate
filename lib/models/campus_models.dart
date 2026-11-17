import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

enum BuildingCategory {
  academic,
  library,
  cafeteria,
  laboratories,
  dormitories,
  offices,
  services,
  gates,
}

class FloorInfo {
  final int floorNumber;
  final String floorName;
  final String description;
  final List<String> rooms;

  const FloorInfo({
    required this.floorNumber,
    required this.floorName,
    required this.description,
    required this.rooms,
  });
}

class CampusBuilding {
  final String id;
  final String name;
  final String amharicName;
  final String oromoName;
  final BuildingCategory category;
  final String code;
  final int floorCount;
  final Offset mapPosition; // Relative position on the vector canvas (0.0 to 1.0)
  final double latitude; // Real geographic latitude
  final double longitude; // Real geographic longitude
  final int distanceMeters;
  final int walkMinutes;
  final String openingHours;
  final String crowdStatus;
  final int availableSeats;
  final List<String> facilities;
  final String description;
  final List<FloorInfo> floors;
  final String landmarkTag;
  final bool isVerified;

  const CampusBuilding({
    required this.id,
    required this.name,
    required this.amharicName,
    required this.oromoName,
    required this.category,
    required this.code,
    required this.floorCount,
    required this.mapPosition,
    this.latitude = 9.62120,
    this.longitude = 41.84230,
    required this.distanceMeters,
    required this.walkMinutes,
    required this.openingHours,
    required this.crowdStatus,
    required this.availableSeats,
    required this.facilities,
    required this.description,
    required this.floors,
    required this.landmarkTag,
    this.isVerified = true,
  });

  LatLng get coordinates => LatLng(latitude, longitude);

  IconData get categoryIcon {
    switch (category) {
      case BuildingCategory.library:
        return Icons.local_library_rounded;
      case BuildingCategory.academic:
        return Icons.school_rounded;
      case BuildingCategory.cafeteria:
        return Icons.restaurant_rounded;
      case BuildingCategory.laboratories:
        return Icons.science_rounded;
      case BuildingCategory.dormitories:
        return Icons.hotel_rounded;
      case BuildingCategory.offices:
        return Icons.business_rounded;
      case BuildingCategory.services:
        return Icons.medical_services_rounded;
      case BuildingCategory.gates:
        return Icons.door_sliding_rounded;
    }
  }

  String get categoryLabel {
    switch (category) {
      case BuildingCategory.library:
        return 'Library';
      case BuildingCategory.academic:
        return 'Academic';
      case BuildingCategory.cafeteria:
        return 'Cafeteria';
      case BuildingCategory.laboratories:
        return 'Laboratories';
      case BuildingCategory.dormitories:
        return 'Dormitory';
      case BuildingCategory.offices:
        return 'Administrative';
      case BuildingCategory.services:
        return 'Campus Service';
      case BuildingCategory.gates:
        return 'Campus Gate';
    }
  }

  Color get categoryColor {
    switch (category) {
      case BuildingCategory.library:
        return const Color(0xFF175CD3); // Deep Blue
      case BuildingCategory.academic:
        return const Color(0xFF6366F1); // Indigo
      case BuildingCategory.cafeteria:
        return const Color(0xFFF97316); // Warm Amber
      case BuildingCategory.laboratories:
        return const Color(0xFF12B8A6); // Teal
      case BuildingCategory.dormitories:
        return const Color(0xFF8B5CF6); // Purple
      case BuildingCategory.offices:
        return const Color(0xFF0284C7); // Sky Blue
      case BuildingCategory.services:
        return const Color(0xFFEF4444); // Red
      case BuildingCategory.gates:
        return const Color(0xFF0D9488); // Teal/Emerald Gate
    }
  }
  // Convenience getters
  int get walkingTimeMinutes => walkMinutes;
  IconData get icon => categoryIcon;
}

enum ManeuverType {
  straight,
  turnRight,
  turnLeft,
  slightRight,
  slightLeft,
  uTurn,
  headOut,
  offRoadConnect,
  wrongDirection,
  arrive,
}

class NavigationStep {
  final ManeuverType maneuver;
  final String instruction;
  final String secondaryInstruction;
  final int distanceMeters;
  final String landmarkReference;

  const NavigationStep({
    required this.maneuver,
    required this.instruction,
    required this.secondaryInstruction,
    required this.distanceMeters,
    required this.landmarkReference,
  });

  IconData get maneuverIcon {
    switch (maneuver) {
      case ManeuverType.straight:
        return Icons.straight_rounded;
      case ManeuverType.headOut:
        return Icons.arrow_upward_rounded;
      case ManeuverType.turnRight:
        return Icons.turn_right_rounded;
      case ManeuverType.turnLeft:
        return Icons.turn_left_rounded;
      case ManeuverType.slightRight:
        return Icons.turn_slight_right_rounded;
      case ManeuverType.slightLeft:
        return Icons.turn_slight_left_rounded;
      case ManeuverType.uTurn:
        return Icons.u_turn_left_rounded;
      case ManeuverType.offRoadConnect:
        return Icons.alt_route_rounded;
      case ManeuverType.wrongDirection:
        return Icons.warning_amber_rounded;
      case ManeuverType.arrive:
        return Icons.flag_rounded;
    }
  }
}

class SavedPlace {
  final String buildingId;
  final String customNote;
  final DateTime savedAt;

  const SavedPlace({
    required this.buildingId,
    required this.customNote,
    required this.savedAt,
  });

  String get id => buildingId;
  String? get note => customNote;
}

