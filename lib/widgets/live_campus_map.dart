import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../models/campus_models.dart';
import '../services/campus_data_service.dart';
import '../services/location_service.dart';
import '../services/active_navigation_service.dart';
import '../services/ddu_osm_data.dart';
import '../theme/app_theme.dart';
import 'location_permission_dialog.dart';
import 'school_building_symbol.dart';

enum MapLayerStyle { streets, satellite, dark }

class LiveCampusMap extends StatefulWidget {
  final CampusBuilding? destinationBuilding;
  final Function(CampusBuilding)? onBuildingTapped;
  final bool showNavigationRoute;
  final BuildingCategory? activeCategory;
  final Function(CampusBuilding)? onStartNavigation;

  const LiveCampusMap({
    super.key,
    this.destinationBuilding,
    this.onBuildingTapped,
    this.showNavigationRoute = false,
    this.activeCategory,
    this.onStartNavigation,
  });

  @override
  State<LiveCampusMap> createState() => _LiveCampusMapState();
}

class _LiveCampusMapState extends State<LiveCampusMap>
    with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();
  final CampusDataService _dataService = CampusDataService();
  final ActiveNavigationService _activeNavService = ActiveNavigationService();

  late AnimationController _pulseController;
  MapLayerStyle _layerStyle = MapLayerStyle.streets;
  bool _isFollowingGps = false;
  CampusBuilding? _selectedBuilding;

  // Official OpenStreetMap DDU Campus Boundary Polygon (Way 405068669)
  static final List<LatLng> _dduPerimeter = DduOsmData.campusBoundary;

  @override
  void initState() {
    super.initState();
    _selectedBuilding = widget.destinationBuilding ?? _dataService.selectedBuilding;
    _isFollowingGps = widget.destinationBuilding == null;

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _locationService.addListener(_onLocationChanged);
    _activeNavService.addListener(_onNavChanged);

    if (widget.showNavigationRoute && _selectedBuilding != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _activeNavService.startNavigation(_selectedBuilding!);
        }
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_locationService.hasLocationPermission) {
          LocationPermissionDialog.checkAndShowIfFirstTime(context);
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant LiveCampusMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.destinationBuilding != oldWidget.destinationBuilding &&
        widget.destinationBuilding != null) {
      setState(() {
        _selectedBuilding = widget.destinationBuilding;
      });
      if (widget.showNavigationRoute) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _activeNavService.startNavigation(widget.destinationBuilding!);
          }
        });
      }
      _fitBoundsBetween(_locationService.currentLocation, widget.destinationBuilding!.coordinates);
    }
  }

  void _onLocationChanged() {
    if (mounted) {
      if (_isFollowingGps) {
        _panToLocation(_locationService.currentLocation, zoom: 17.2);
      }
      setState(() {});
    }
  }

  void _onNavChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _panToLocation(LatLng target, {double zoom = 17.0}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          _mapController.move(target, zoom);
        } catch (_) {}
      }
    });
  }

  void _fitBoundsBetween(LatLng p1, LatLng p2) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          final dist = _locationService.calculateDistanceMeters(p1, p2);
          if (dist > 1200) {
            // Off campus: focus camera directly on destination building
            _mapController.move(p2, 17.2);
            return;
          }
          final bounds = LatLngBounds.fromPoints([p1, p2]);
          _mapController.fitCamera(
            CameraFit.bounds(
              bounds: bounds,
              padding: const EdgeInsets.only(top: 140, bottom: 200, left: 60, right: 60),
              maxZoom: 17.8,
            ),
          );
        } catch (_) {
          try {
            _mapController.move(p2, 17.2);
          } catch (_) {}
        }
      }
    });
  }

  Future<void> _centerOnUserGps() async {
    if (!_locationService.hasLocationPermission) {
      final granted = await LocationPermissionDialog.show(context);
      if (!granted) return;
    }
    setState(() {
      _isFollowingGps = true;
    });
    await _locationService.refreshExactLocation();
    _panToLocation(_locationService.currentLocation, zoom: 17.5);
  }

  void _fitCampusOverview() {
    setState(() {
      _isFollowingGps = false;
    });
    try {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(_dduPerimeter),
          padding: const EdgeInsets.all(40),
        ),
      );
    } catch (_) {
      _panToLocation(LocationService.dduCampusCenter, zoom: 16.5);
    }
  }

  @override
  void dispose() {
    _locationService.removeListener(_onLocationChanged);
    _activeNavService.removeListener(_onNavChanged);
    _pulseController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  String _getTileUrl(bool isDark) {
    switch (_layerStyle) {
      case MapLayerStyle.satellite:
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case MapLayerStyle.dark:
        return 'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png';
      case MapLayerStyle.streets:
        return isDark
            ? 'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png'
            : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  List<CampusBuilding> get _displayedBuildings {
    final all = _dataService.allBuildings;
    if (widget.activeCategory == null) return all;
    return all.where((b) => b.category == widget.activeCategory).toList();
  }

  List<Polygon> _generateBuildingFootprints(bool isDark) {
    final list = <Polygon>[];
    for (final b in _displayedBuildings) {
      final isSelected = _selectedBuilding?.id == b.id;
      final osmFootprint = DduOsmData.buildingFootprints[b.id];

      List<LatLng> footprint;
      if (osmFootprint != null && osmFootprint.length >= 3) {
        footprint = osmFootprint;
      } else {
        final lat = b.latitude;
        final lng = b.longitude;
        // Natural proportional footprint size preserving generous space between buildings
        const dLat = 0.00008;
        const dLng = 0.00011;
        footprint = [
          LatLng(lat - dLat, lng - dLng),
          LatLng(lat - dLat, lng + dLng),
          LatLng(lat + dLat, lng + dLng),
          LatLng(lat + dLat, lng - dLng),
        ];
      }

      list.add(
        Polygon(
          points: footprint,
          color: isSelected
              ? (isDark ? const Color(0xFF0284C7).withOpacity(0.55) : AppColors.primary.withOpacity(0.35))
              : (isDark
                  ? const Color(0xFF334155).withOpacity(0.20)
                  : const Color(0xFFE2D9C8).withOpacity(0.30)),
          borderColor: isSelected
              ? (isDark ? Colors.white : AppColors.primary)
              : b.categoryColor.withOpacity(0.70),
          borderStrokeWidth: isSelected ? 2.5 : 1.2,
        ),
      );
    }
    return list;
  }

  /// Calculates dynamically points connecting phone GPS to the destination along walkways
  List<LatLng> _generateNavigationPolyline(LatLng userLoc, LatLng destLoc) {
    final allNodes = <LatLng>[
      LocationService.dduWanaGate, // Wana Gate
      LocationService.dduToniGate, // Toni Gate
      LocationService.dduMermessaGate, // Mermessa Gate
      const LatLng(9.61980, 41.84090),
      const LatLng(9.62025, 41.84128), // Senate Hall
      const LatLng(9.62068, 41.84218), // Executive Admin
      const LatLng(9.62102, 41.84152), // Tech Faculty
      const LatLng(9.62151, 41.84205), // Central Quad
      const LatLng(9.62143, 41.84258), // Main Library
      const LatLng(9.62250, 41.83968), // Block 30
      const LatLng(9.62186, 41.84164), // Pre-Engineering
      const LatLng(9.62114, 41.84266), // CNCS
      const LatLng(9.62130, 41.84313), // CBE
      const LatLng(9.62115, 41.84363), // Cafeteria 1
      const LatLng(9.62085, 41.84364), // Student Union
      const LatLng(9.61690, 41.84140), // Stadium
    ];

    LatLng nearestToUser = allNodes.first;
    double minUserDist = double.infinity;
    for (final node in allNodes) {
      final d = _locationService.calculateDistanceMeters(userLoc, node);
      if (d < minUserDist) {
        minUserDist = d;
        nearestToUser = node;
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

    final path = <LatLng>[userLoc];
    if (userLoc != nearestToUser) path.add(nearestToUser);
    if (nearestToUser != nearestToDest) {
      const centralJunction = LatLng(9.62151, 41.84205);
      if (nearestToUser != centralJunction && nearestToDest != centralJunction) {
        path.add(centralJunction);
      }
      path.add(nearestToDest);
    }
    if (nearestToDest != destLoc) path.add(destLoc);

    return path;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _dataService.isDarkMode || _layerStyle == MapLayerStyle.dark;
    final userPos = _locationService.currentLocation;
    final activeBuilding = _selectedBuilding;
    final activeNavPoints = _activeNavService.currentState?.activeRoutePolyline ??
        (activeBuilding != null ? _generateNavigationPolyline(userPos, activeBuilding.coordinates) : <LatLng>[]);
    final routeThemeColor = _activeNavService.currentState?.themeColor ?? const Color(0xFF0284C7);

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Live Interactive Flutter Map with Offline Vector Base
        Container(
          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: activeBuilding?.coordinates ?? _locationService.currentLocation,
              initialZoom: 17.2,
              minZoom: 14.0,
              maxZoom: 19.0,
              onMapReady: () {
                if (activeBuilding != null && widget.showNavigationRoute) {
                  _fitBoundsBetween(userPos, activeBuilding.coordinates);
                } else {
                  _panToLocation(_locationService.currentLocation, zoom: 17.5);
                }
              },
              onPositionChanged: (camera, hasGesture) {
                if (hasGesture && _isFollowingGps) {
                  setState(() {
                    _isFollowingGps = false;
                  });
                }
              },
            ),
            children: [
              // Map Tile Layer (OSM / Satellite / Dark) with graceful fallback
              TileLayer(
                urlTemplate: _getTileUrl(isDark),
                userAgentPackageName: 'com.ddu.navigate',
                maxZoom: 19,
                errorTileCallback: (tile, error, stackTrace) {
                  // Silently rely on vector campus base below
                },
              ),

              // Campus Boundary & Grounds Layer (Clean transparent tint so OSM tiles, streets & buildings are 100% visible)
              PolygonLayer(
                polygons: [
                  // DDU Campus Boundary Outline
                  Polygon(
                    points: _dduPerimeter,
                    color: isDark
                        ? const Color(0xFF10B981).withOpacity(0.04)
                        : const Color(0xFF059669).withOpacity(0.03),
                    borderColor: isDark ? const Color(0xFF10B981).withOpacity(0.75) : const Color(0xFF059669).withOpacity(0.75),
                    borderStrokeWidth: 2.2,
                  ),
                  // Real Building Footprints
                  ..._generateBuildingFootprints(isDark),
                ],
              ),

              // Active Navigation Route Layer (Follows real paths)
              PolylineLayer(
                polylines: [
                  // Off-Road Connector line if user is off-road
                  if (activeBuilding != null &&
                      _activeNavService.currentState?.isOffRoad == true &&
                      _activeNavService.currentState?.offRoadSnapPoint != null) ...[
                    Polyline(
                      points: [userPos, _activeNavService.currentState!.offRoadSnapPoint!],
                      color: const Color(0xFF38BDF8).withOpacity(0.40),
                      strokeWidth: 9.0,
                    ),
                    Polyline(
                      points: [userPos, _activeNavService.currentState!.offRoadSnapPoint!],
                      color: const Color(0xFF0284C7),
                      strokeWidth: 4.5,
                    ),
                  ],
                  // Walking Navigation Route Polyline leading to target building
                  if (activeBuilding != null) ...[
                    // 1. Glowing outer halo
                    Polyline(
                      points: activeNavPoints,
                      color: routeThemeColor.withOpacity(0.35),
                      strokeWidth: 10.0,
                    ),
                    // 2. High-contrast core route path
                    Polyline(
                      points: activeNavPoints,
                      color: routeThemeColor,
                      strokeWidth: 5.0,
                    ),
                  ],
                ],
              ),

              // Building Markers Layer + Active Destination Flag + Phone GPS
              MarkerLayer(
                markers: [
                  for (final building in _displayedBuildings)
                    Marker(
                      point: building.coordinates,
                      width: _selectedBuilding?.id == building.id ? 140 : 32,
                      height: _selectedBuilding?.id == building.id ? 58 : 32,
                      alignment: _selectedBuilding?.id == building.id
                          ? Alignment.topCenter
                          : Alignment.center,
                      child: _buildBuildingMarker(building, isDark),
                    ),

                  // Destination Lead Flag (e.g. Library)
                  if (activeBuilding != null)
                    Marker(
                      point: activeBuilding.coordinates,
                      width: 180,
                      height: 85,
                      alignment: Alignment.bottomCenter,
                      child: _buildDestinationBeacon(activeBuilding, isDark),
                    ),

                  // Off-Road Pathway Entry Beacon
                  if (activeBuilding != null &&
                      _activeNavService.currentState?.isOffRoad == true &&
                      _activeNavService.currentState?.offRoadSnapPoint != null)
                    Marker(
                      point: _activeNavService.currentState!.offRoadSnapPoint!,
                      width: 130,
                      height: 48,
                      alignment: Alignment.center,
                      child: _buildWalkwayAccessBeacon(isDark),
                    ),

                  // Live Phone GPS Marker with Floating Directional AR Arrow
                  Marker(
                    point: userPos,
                    width: 140,
                    height: 110,
                    alignment: Alignment.center,
                    child: _buildLiveGpsMarker(),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 2. Floating GPS Telemetry Pill (Comfortably positioned below header)
        Positioned(
          top: 76,
          left: 16,
          right: 16,
          child: Center(
            child: _buildGpsStatusPill(isDark),
          ),
        ),

        // 2b. Out of Service Banner (When user is outside DDU campus)
        if (_locationService.isOutOfService)
          Positioned(
            top: 130,
            left: 16,
            right: 76,
            child: _buildOutOfServiceBanner(isDark),
          ),

        // 3. Floating Quick Control Docks (Right Side)
        Positioned(
          right: 16,
          top: 140,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Follow / Locate GPS Button
              _buildMapActionButton(
                icon: _isFollowingGps
                    ? Icons.my_location_rounded
                    : Icons.location_searching_rounded,
                tooltip: 'My Live GPS Location',
                color: _isFollowingGps ? AppColors.primary : null,
                iconColor: _isFollowingGps ? Colors.white : null,
                onTap: _centerOnUserGps,
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              // DDU Campus Overview Button
              _buildMapActionButton(
                icon: Icons.zoom_out_map_rounded,
                tooltip: 'DDU Campus Overview',
                onTap: _fitCampusOverview,
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              // Map Layer Style Switcher
              _buildMapActionButton(
                icon: _layerStyle == MapLayerStyle.satellite
                    ? Icons.satellite_alt_rounded
                    : (_layerStyle == MapLayerStyle.dark
                        ? Icons.dark_mode_rounded
                        : Icons.layers_rounded),
                tooltip: 'Map Layer (Streets / Satellite / Dark)',
                onTap: _cycleMapLayerStyle,
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              // Simulation / Test Walk Button
              _buildMapActionButton(
                icon: _locationService.isSimulated
                    ? Icons.directions_walk_rounded
                    : Icons.smart_toy_outlined,
                tooltip: _locationService.isSimulated
                    ? 'Simulated Walk Active (Tap to toggle)'
                    : 'Simulate Campus Walk',
                color: _locationService.isSimulated ? const Color(0xFF10B981) : null,
                iconColor: _locationService.isSimulated ? Colors.white : null,
                onTap: () {
                  _locationService.toggleSimulationMode();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 2),
                      content: Text(
                        _locationService.isSimulated
                            ? 'Simulating walk on DDU campus paths'
                            : 'Switched to live phone GPS hardware',
                      ),
                      backgroundColor: _locationService.isSimulated
                          ? const Color(0xFF10B981)
                          : AppColors.primary,
                    ),
                  );
                },
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              // Test Out of Service vs Inside Campus Toggle
              _buildMapActionButton(
                icon: _locationService.isOutOfService
                    ? Icons.location_off_rounded
                    : Icons.domain_verification_rounded,
                tooltip: _locationService.isOutOfService
                    ? 'Out of Service (Outside Campus) - Tap to Enter Wana Gate'
                    : 'Inside Campus - Tap to test Out of Service',
                color: _locationService.isOutOfService
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF10B981).withOpacity(0.18),
                iconColor: _locationService.isOutOfService
                    ? Colors.white
                    : const Color(0xFF059669),
                onTap: () {
                  if (_locationService.isOutOfService) {
                    _locationService.setManualCampusLocation(LocationService.dduWanaGate);
                    _panToLocation(LocationService.dduWanaGate, zoom: 17.5);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        duration: Duration(seconds: 2),
                        content: Text('✅ Entered DDU campus at Wana Gate - Live Service Active'),
                        backgroundColor: Color(0xFF10B981),
                      ),
                    );
                  } else {
                    _locationService.toggleOutsideCampusSimulation();
                    _panToLocation(_locationService.currentLocation, zoom: 15.0);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        duration: Duration(seconds: 2),
                        content: Text('⚠️ Moved Outside DDU Campus - App is now OUT OF SERVICE'),
                        backgroundColor: Color(0xFFEF4444),
                      ),
                    );
                  }
                },
                isDark: isDark,
              ),
            ],
          ),
        ),

        // 4. Live Bottom Building Preview Card (Positioned comfortably above bottom navigation bar)
        if (_selectedBuilding != null && !widget.showNavigationRoute)
          Positioned(
            left: 16,
            right: 16,
            bottom: 92,
            child: _buildBuildingBottomCard(_selectedBuilding!, isDark),
          ),
      ],
    );
  }

  Widget _buildDestinationBeacon(CampusBuilding building, bool isDark) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        final bounce = math.sin(_pulseController.value * math.pi * 2) * 4;
        return Transform.translate(
          offset: Offset(0, -32 + bounce),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0284C7).withOpacity(0.5),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.flag_rounded, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        building.code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_drop_down, color: Color(0xFF0284C7), size: 20),
            ],
          ),
        );
      },
    );
  }

  void _cycleMapLayerStyle() {
    setState(() {
      switch (_layerStyle) {
        case MapLayerStyle.streets:
          _layerStyle = MapLayerStyle.satellite;
          break;
        case MapLayerStyle.satellite:
          _layerStyle = MapLayerStyle.dark;
          break;
        case MapLayerStyle.dark:
          _layerStyle = MapLayerStyle.streets;
          break;
      }
    });
  }

  Widget _buildLiveGpsMarker() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = 1.0 + (_pulseController.value * 0.45);
        final opacity = (1.0 - _pulseController.value).clamp(0.0, 1.0);
        final guidance = _activeNavService.currentState;
        final isNavigating = widget.showNavigationRoute && guidance != null;
        final isOutOfService = _locationService.isOutOfService;
        final themeColor = isOutOfService
            ? const Color(0xFFEF4444)
            : (guidance?.themeColor ?? AppColors.primary);

        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // 1. Floating Real-Time Direction Arrow or Out of Service Tag
            if (isOutOfService)
              Positioned(
                top: -16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFEF4444).withOpacity(0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: const Text(
                    'Out of Service',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            else if (isNavigating)
              Positioned(
                top: -12,
                child: _buildDirectionArrowHUD(guidance, _pulseController.value),
              ),

            // 2. Pulse Beacon Ring
            Transform.scale(
              scale: scale,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: themeColor.withOpacity(0.35 * opacity),
                ),
              ),
            ),

            // 3. Heading Cone Direction
            Transform.rotate(
              angle: (_locationService.headingDegrees * (math.pi / 180.0)),
              child: CustomPaint(
                size: const Size(38, 38),
                painter: _HeadingConePainter(color: themeColor.withOpacity(0.4)),
              ),
            ),

            // 4. Central Blue/Status GPS Core
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: themeColor,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDirectionArrowHUD(NavigationGuidanceState guidance, double pulseVal) {
    final themeColor = guidance.themeColor;
    final bounce = math.sin(pulseVal * math.pi * 2) * 3;

    String pillText;
    IconData arrowIcon;
    switch (guidance.phase) {
      case NavigationPhase.offRoadApproach:
        pillText = 'To Path ${guidance.distanceToNextManeuver.round()}m';
        arrowIcon = Icons.arrow_upward_rounded;
        break;
      case NavigationPhase.turnNow:
        pillText = guidance.maneuver == ManeuverType.turnLeft ? 'Turn Left Now' : 'Turn Right Now';
        arrowIcon = guidance.maneuver == ManeuverType.turnLeft ? Icons.turn_left_rounded : Icons.turn_right_rounded;
        break;
      case NavigationPhase.approachingTurn:
        pillText = guidance.maneuver == ManeuverType.turnLeft
            ? 'In ${guidance.distanceToNextManeuver.round()}m Left'
            : 'In ${guidance.distanceToNextManeuver.round()}m Right';
        arrowIcon = guidance.maneuver == ManeuverType.turnLeft ? Icons.turn_slight_left_rounded : Icons.turn_slight_right_rounded;
        break;
      case NavigationPhase.headOut:
        pillText = 'Head Out';
        arrowIcon = Icons.keyboard_double_arrow_up_rounded;
        break;
      case NavigationPhase.wrongDirection:
        pillText = 'Wrong Direction';
        arrowIcon = Icons.warning_amber_rounded;
        break;
      case NavigationPhase.moveBackward:
        pillText = 'Turn Around';
        arrowIcon = Icons.u_turn_left_rounded;
        break;
      case NavigationPhase.arrived:
        pillText = 'Arrived';
        arrowIcon = Icons.flag_rounded;
        break;
    }

    return Transform.translate(
      offset: Offset(0, -22 + bounce),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: themeColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: themeColor.withOpacity(0.55),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(arrowIcon, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(
              pillText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalkwayAccessBeacon(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF0284C7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0284C7).withOpacity(0.5),
            blurRadius: 8,
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.directions_walk_rounded, color: Colors.white, size: 14),
          SizedBox(width: 4),
          Text(
            'Path Entry',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuildingMarker(CampusBuilding building, bool isDark) {
    final isSelected = _selectedBuilding?.id == building.id;

    if (!isSelected) {
      // Natural, compact building marker badge: gives generous space between buildings like in OSM!
      return GestureDetector(
        onTap: () {
          setState(() {
            _selectedBuilding = building;
          });
          widget.onBuildingTapped?.call(building);
        },
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: building.categoryColor,
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 4,
                offset: const Offset(0, 1.5),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: building.category == BuildingCategory.gates
              ? const Icon(
                  Icons.door_sliding_rounded,
                  size: 16,
                  color: Color(0xFF0D9488),
                )
              : SchoolBuildingSymbol(
                  size: 17,
                  color: building.categoryColor,
                  roofColor: building.categoryColor,
                ),
        ),
      );
    }

    // Active Selected Building: prominent floating card with code and pin tip
    return GestureDetector(
      onTap: () {
        widget.onBuildingTapped?.call(building);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 2.0),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (building.category == BuildingCategory.gates)
                  const Icon(
                    Icons.door_sliding_rounded,
                    size: 16,
                    color: Colors.white,
                  )
                else
                  const SchoolBuildingSymbol(
                    size: 16,
                    color: Colors.white,
                    roofColor: Colors.white,
                  ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    building.code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Pin Tip Arrow
          CustomPaint(
            size: const Size(10, 6),
            painter: _MarkerTipPainter(color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildGpsStatusPill(bool isDark) {
    final hasPerm = _locationService.hasLocationPermission;
    final isOutOfService = _locationService.isOutOfService;
    final isSimulated = _locationService.isSimulated;
    final isLive = _locationService.status == GpsStatus.liveTracking;

    final color = !hasPerm
        ? const Color(0xFFF59E0B)
        : isOutOfService
            ? const Color(0xFFEF4444)
            : (isLive
                ? const Color(0xFF10B981)
                : (isSimulated ? const Color(0xFF3B82F6) : const Color(0xFFF59E0B)));

    final statusText = !hasPerm
        ? 'Location access needed • Tap to recognize GPS'
        : _locationService.statusMessage;

    return InkWell(
      onTap: () {
        if (!hasPerm) {
          LocationPermissionDialog.show(context);
        } else {
          _locationService.requestPermissionsOrOpenSettings();
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: (!hasPerm
                  ? (isDark ? const Color(0xFF3D2A00) : const Color(0xFFFEFCE8))
                  : isOutOfService
                      ? (isDark ? const Color(0xFF3F0B0B) : const Color(0xFFFEF2F2))
                      : (isDark ? const Color(0xFF1E293B) : Colors.white))
              .withOpacity(0.95),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: !hasPerm
                ? const Color(0xFFF59E0B)
                : isOutOfService
                    ? const Color(0xFFEF4444)
                    : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            width: (!hasPerm || isOutOfService) ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: !hasPerm
                  ? const Color(0xFFF59E0B).withOpacity(0.2)
                  : isOutOfService
                      ? const Color(0xFFEF4444).withOpacity(0.2)
                      : Colors.black.withOpacity(0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 12,
                fontWeight: (!hasPerm || isOutOfService) ? FontWeight.bold : FontWeight.w600,
                color: !hasPerm
                    ? const Color(0xFFD97706)
                    : isOutOfService
                        ? const Color(0xFFEF4444)
                        : (isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary),
              ),
            ),
            if (!hasPerm) ...[
              const SizedBox(width: 6),
              const Icon(Icons.gps_fixed_rounded, size: 14, color: Color(0xFFD97706)),
            ] else if (isOutOfService) ...[
              const SizedBox(width: 6),
              const Icon(Icons.location_off_rounded, size: 14, color: Color(0xFFEF4444)),
            ] else if (isSimulated) ...[
              const SizedBox(width: 6),
              const Icon(Icons.touch_app_rounded, size: 14, color: Color(0xFF3B82F6)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOutOfServiceBanner(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D0A0A).withOpacity(0.96) : Colors.white.withOpacity(0.97),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEF4444),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEF4444).withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_off_rounded,
                  color: Color(0xFFEF4444),
                  size: 17,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'OUT OF SERVICE',
                style: TextStyle(
                  color: Color(0xFFEF4444),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'OUTSIDE DDU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'You are outside Dire Dawa University campus boundary. Live map navigation is out of service until you enter a campus gate.',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.3,
              color: isDark ? const Color(0xFFFECACA) : const Color(0xFF7F1D1D),
            ),
          ),
          const SizedBox(height: 10),
          // Action Gate Pills: Wana, Toni, Mermessa
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    final wana = _dataService.wanaGate;
                    setState(() {
                      _selectedBuilding = wana;
                    });
                    _panToLocation(wana.coordinates, zoom: 17.5);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.35)),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '🚪 Wana Gate',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: InkWell(
                  onTap: () {
                    final toni = _dataService.toniGate;
                    setState(() {
                      _selectedBuilding = toni;
                    });
                    _panToLocation(toni.coordinates, zoom: 17.5);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.35)),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '🚪 Toni Gate',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: InkWell(
                  onTap: () {
                    final merm = _dataService.mermessaGate;
                    setState(() {
                      _selectedBuilding = merm;
                    });
                    _panToLocation(merm.coordinates, zoom: 17.5);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.35)),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '🚪 Mermessa',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    Color? color,
    Color? iconColor,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color ?? (isDark ? const Color(0xFF1E293B) : Colors.white),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.35 : 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: iconColor ??
              (isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary),
          size: 22,
        ),
        tooltip: tooltip,
        onPressed: onTap,
      ),
    );
  }

  Widget _buildBuildingBottomCard(CampusBuilding building, bool isDark) {
    final distanceMeters = _locationService
        .calculateDistanceMeters(_locationService.currentLocation, building.coordinates)
        .round();
    final walkMins = _locationService.calculateWalkingMinutes(
        _locationService.currentLocation, building.coordinates);

    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
    final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Category Pill + Code + Distance Badge
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: building.categoryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(building.categoryIcon, size: 14, color: building.categoryColor),
                    const SizedBox(width: 5),
                    Text(
                      building.categoryLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: building.categoryColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                building.code,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: textSecondary,
                ),
              ),
              const Spacer(),
              // Real-time GPS distance badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.directions_walk_rounded, size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      '$distanceMeters m • $walkMins min',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Building Title & Multilingual Name
          Text(
            building.name,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            building.amharicName,
            style: TextStyle(
              fontSize: 13,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 8),

          // Hours and status
          Row(
            children: [
              Icon(Icons.access_time_rounded, size: 14, color: textSecondary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  building.openingHours,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Action Buttons: Details + Start Walk Navigation
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => widget.onBuildingTapped?.call(building),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    side: BorderSide(
                      color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Building Details',
                    style: TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    widget.onStartNavigation?.call(building);
                  },
                  icon: const Icon(Icons.directions_walk_rounded, size: 18, color: Colors.white),
                  label: const Text(
                    'Lead Me on Map',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeadingConePainter extends CustomPainter {
  final Color color;
  _HeadingConePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width / 2, size.height / 2)
      ..lineTo(size.width * 0.2, 0)
      ..quadraticBezierTo(size.width / 2, -4, size.width * 0.8, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MarkerTipPainter extends CustomPainter {
  final Color color;
  _MarkerTipPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
