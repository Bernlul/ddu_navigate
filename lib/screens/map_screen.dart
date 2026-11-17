import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/campus_models.dart';
import '../services/campus_data_service.dart';
import '../services/location_service.dart';
import '../widgets/campus_map_canvas.dart';
import '../widgets/live_campus_map.dart';
import '../widgets/location_permission_dialog.dart';
import '../widgets/school_building_symbol.dart';
import 'destination_details_screen.dart';
import 'navigation_screen.dart';

class MapScreen extends StatefulWidget {
  final Function(CampusBuilding)? onSelectBuildingDetails;
  final Function(CampusBuilding)? onStartNavigation;
  final VoidCallback? onOpenSearch;
  final CampusDataService? dataService;

  const MapScreen({
    super.key,
    this.onSelectBuildingDetails,
    this.onStartNavigation,
    this.onOpenSearch,
    this.dataService,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final GlobalKey<CampusMapCanvasState> _canvasKey = GlobalKey<CampusMapCanvasState>();
  BuildingCategory? _activeCategoryFilter;
  bool _is3D = true;
  bool _useLiveMap = true;
  CampusBuilding? _previewBuilding;

  @override
  void initState() {
    super.initState();
    final data = widget.dataService ?? CampusDataService();
    _previewBuilding = data.selectedBuilding ?? data.findBuildingById('ddu-lib-01');
  }

  void _navigateToBuilding(CampusBuilding building) {
    if (widget.onStartNavigation != null) {
      widget.onStartNavigation!(building);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NavigationScreen(
            destination: building,
            dataService: widget.dataService ?? CampusDataService(),
          ),
        ),
      );
    }
  }

  void _showLegendModal() {
    final data = widget.dataService ?? CampusDataService();
    final isDark = data.isDarkMode;
    final bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;

    showModalBottomSheet(
      context: context,
      backgroundColor: bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF475569) : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Campus Map Legend',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 14),
              _LegendItem(icon: Icons.local_library_rounded, color: AppColors.primary, label: 'Library & Learning Centers', textColor: textColor),
              _LegendItem(icon: Icons.school_rounded, color: const Color(0xFF6366F1), label: 'Academic & Lecture Theatres', textColor: textColor),
              _LegendItem(icon: Icons.restaurant_rounded, color: const Color(0xFFF97316), label: 'Student Cafeterias & Dining', textColor: textColor),
              _LegendItem(icon: Icons.science_rounded, color: AppColors.secondary, label: 'Research Laboratories & ICT', textColor: textColor),
              _LegendItem(icon: Icons.business_rounded, color: const Color(0xFF0284C7), label: 'Administration & Registrar', textColor: textColor),
              _LegendItem(icon: Icons.hotel_rounded, color: const Color(0xFF8B5CF6), label: 'Student Dormitories', textColor: textColor),
              _LegendItem(icon: Icons.medical_services_rounded, color: const Color(0xFFEF4444), label: 'Health Center & First Aid', textColor: textColor),
              _LegendItem(icon: Icons.door_sliding_rounded, color: const Color(0xFF0D9488), label: 'Campus Gates (Wana, Toni, Mermessa)', textColor: textColor),
              _LegendItem(
                color: const Color(0xFF6366F1),
                label: 'Natural Building Symbol: All Campus Buildings',
                textColor: textColor,
                symbol: const SchoolBuildingSymbol(
                  size: 16,
                  color: Color(0xFF6366F1),
                  roofColor: Color(0xFF6366F1),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _onCategoryChipTapped(BuildingCategory? category, CampusDataService dataService) {
    setState(() {
      _activeCategoryFilter = category;
      dataService.setCategoryFilter(category);

      CampusBuilding? target;
      if (category == null || category == BuildingCategory.library) {
        target = dataService.findBuildingById('ddu-lib-01');
      } else if (category == BuildingCategory.gates) {
        target = dataService.wanaGate;
      } else if (category == BuildingCategory.academic) {
        target = dataService.findBuildingById('ddu-tech-block-a') ?? dataService.findBuildingById('ddu-cs-lab3');
      } else if (category == BuildingCategory.cafeteria) {
        target = dataService.findBuildingById('ddu-cafe-01');
      } else if (category == BuildingCategory.laboratories) {
        target = dataService.findBuildingById('ddu-ict-center');
      } else if (category == BuildingCategory.offices) {
        target = dataService.findBuildingById('ddu-senate-admin') ?? dataService.findBuildingById('ddu-admin-01');
      } else if (category == BuildingCategory.dormitories) {
        target = dataService.findBuildingById('ddu-dorm-m12') ?? dataService.findBuildingById('ddu-dorm-f4');
      } else if (category == BuildingCategory.services) {
        target = dataService.findBuildingById('ddu-clinic-01') ?? dataService.findBuildingById('ddu-stadium-grandstand');
      }

      if (target != null) {
        _previewBuilding = target;
        dataService.setSelectedBuilding(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dataService = widget.dataService ?? CampusDataService();

    return ListenableBuilder(
      listenable: Listenable.merge([dataService, LocationService()]),
      builder: (context, _) {
        final isDark = dataService.isDarkMode;
        final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
        final borderColor = isDark ? const Color(0xFF334155) : AppColors.outline;
        final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
        final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;

        final activeBuilding = dataService.selectedBuilding ??
            _previewBuilding ??
            dataService.findBuildingById('ddu-lib-01');

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Full-screen Live GPS Map or 3D Vector Campus Map
              if (_useLiveMap)
                Positioned.fill(
                  child: LiveCampusMap(
                    destinationBuilding: activeBuilding,
                    showNavigationRoute: activeBuilding != null,
                    activeCategory: _activeCategoryFilter,
                    onBuildingTapped: (building) {
                      setState(() {
                        _previewBuilding = building;
                        dataService.setSelectedBuilding(building);
                      });
                    },
                    onStartNavigation: (building) {
                      _navigateToBuilding(building);
                    },
                  ),
                )
              else
                Positioned.fill(
                  child: CampusMapCanvas(
                    key: _canvasKey,
                    showNavigationRoute: activeBuilding != null,
                    destinationBuilding: activeBuilding,
                    is3DMode: _is3D,
                    isDarkMode: isDark,
                    onBuildingTapped: (building) {
                      setState(() {
                        _previewBuilding = building;
                        dataService.setSelectedBuilding(building);
                      });
                    },
                  ),
                ),

              // 2. Floating Top Header & Search Dock
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Location Permission Request Banner (when permission not yet granted)
                      if (!LocationService().hasLocationPermission) ...[
                        GestureDetector(
                          onTap: () => LocationPermissionDialog.show(context),
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF3D2A00).withOpacity(0.95) : const Color(0xFFFFFBEB).withOpacity(0.95),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFF59E0B).withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.gps_fixed_rounded, size: 16, color: Color(0xFFD97706)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Location access disabled • Tap to recognize your campus position',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Grant',
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],

                      // Out of Service Alert Banner (when outside campus)
                      if (LocationService().isOutOfService) ...[
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF7F1D1D).withOpacity(0.9) : const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFEF4444), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFEF4444).withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEF4444),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.location_off_rounded, size: 14, color: Colors.white),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      '⚠️ OUT OF SERVICE • Outside DDU Campus',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFFEF4444),
                                      ),
                                    ),
                                    Text(
                                      'Enter via Wana Gate, Toni Gate, or Mermessa Gate',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Search Dock & View Switcher
                      Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E293B).withOpacity(0.96)
                              : Colors.white.withOpacity(0.96),
                          borderRadius: BorderRadius.circular(9999),
                          border: Border.all(color: borderColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(isDark ? 0.25 : 0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: widget.onOpenSearch,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.search_rounded,
                                      color: isDark ? const Color(0xFF53B1FD) : AppColors.primary,
                                      size: 22),
                                  const SizedBox(width: 8),
                                ],
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: widget.onOpenSearch,
                                child: Text(
                                  activeBuilding != null
                                      ? 'Selected: ${activeBuilding.name}'
                                      : 'Find DDU building, lab, cafe...',
                                  style: TextStyle(
                                    color: textPrimary,
                                    fontSize: 13.5,
                                    fontWeight: activeBuilding != null ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            if (LocationService().isOutOfService) ...[
                              Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFEF4444)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.location_off_rounded, size: 12, color: Color(0xFFEF4444)),
                                    SizedBox(width: 4),
                                    Text(
                                      'Out of Service',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFEF4444)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            // Map Mode Toggle Button (Live GPS vs 3D)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _useLiveMap = !_useLiveMap;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    duration: const Duration(seconds: 2),
                                    content: Text(
                                      _useLiveMap
                                          ? '🛰️ Live Phone GPS Campus Map active'
                                          : '🏛️ 3D Vector Isometric View active',
                                    ),
                                    backgroundColor:
                                        _useLiveMap ? const Color(0xFF0284C7) : const Color(0xFF334155),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: (isDark ? const Color(0xFF53B1FD) : AppColors.primary)
                                      .withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: (isDark ? const Color(0xFF53B1FD) : AppColors.primary)
                                        .withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _useLiveMap
                                          ? Icons.satellite_alt_rounded
                                          : Icons.view_in_ar_rounded,
                                      color: isDark ? const Color(0xFF53B1FD) : AppColors.primary,
                                      size: 15,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _useLiveMap ? 'Live GPS' : '3D Canvas',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            isDark ? const Color(0xFF53B1FD) : AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Category Filter Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: 'All',
                              isActive: _activeCategoryFilter == null,
                              isDark: isDark,
                              onTap: () => _onCategoryChipTapped(null, dataService),
                            ),
                            _FilterChip(
                              label: '🚪 Gates (Wana, Toni, Mermessa)',
                              isActive: _activeCategoryFilter == BuildingCategory.gates,
                              isDark: isDark,
                              onTap: () => _onCategoryChipTapped(BuildingCategory.gates, dataService),
                            ),
                            _FilterChip(
                              label: '📚 Library',
                              isActive: _activeCategoryFilter == BuildingCategory.library,
                              isDark: isDark,
                              onTap: () => _onCategoryChipTapped(BuildingCategory.library, dataService),
                            ),
                            _FilterChip(
                              label: '🎓 Academic',
                              isActive: _activeCategoryFilter == BuildingCategory.academic,
                              isDark: isDark,
                              onTap: () => _onCategoryChipTapped(BuildingCategory.academic, dataService),
                            ),
                            _FilterChip(
                              label: '🍽️ Food & Cafes',
                              isActive: _activeCategoryFilter == BuildingCategory.cafeteria,
                              isDark: isDark,
                              onTap: () => _onCategoryChipTapped(BuildingCategory.cafeteria, dataService),
                            ),
                            _FilterChip(
                              label: '🔬 Laboratories & ICT',
                              isActive: _activeCategoryFilter == BuildingCategory.laboratories,
                              isDark: isDark,
                              onTap: () => _onCategoryChipTapped(BuildingCategory.laboratories, dataService),
                            ),
                            _FilterChip(
                              label: '🏛️ Admin Offices',
                              isActive: _activeCategoryFilter == BuildingCategory.offices,
                              isDark: isDark,
                              onTap: () => _onCategoryChipTapped(BuildingCategory.offices, dataService),
                            ),
                            _FilterChip(
                              label: '🛏️ Dormitories',
                              isActive: _activeCategoryFilter == BuildingCategory.dormitories,
                              isDark: isDark,
                              onTap: () => _onCategoryChipTapped(BuildingCategory.dormitories, dataService),
                            ),
                            _FilterChip(
                              label: '🏥 Health & Clinic',
                              isActive: _activeCategoryFilter == BuildingCategory.services,
                              isDark: isDark,
                              onTap: () => _onCategoryChipTapped(BuildingCategory.services, dataService),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

              // 3. Floating Right HUD Controls
              Positioned(
                right: 16,
                bottom: 215,
                child: Column(
                  children: [
                    // Compass Needle Button
                    _MapControlButton(
                      icon: Icons.navigation_rounded,
                      color: Colors.red.shade700,
                      tooltip: 'North',
                      isDark: isDark,
                      onTap: () {
                        if (!_useLiveMap) {
                          _canvasKey.currentState?.recenterToUser();
                        }
                      },
                    ),
                    const SizedBox(height: 8),

                    // 2D / 3D Toggle
                    _MapControlButton(
                      text: _is3D ? '3D' : '2D',
                      tooltip: 'Perspective Mode',
                      isDark: isDark,
                      onTap: () => setState(() => _is3D = !_is3D),
                    ),
                    const SizedBox(height: 8),

                    // Grouped Zoom Controls
                    Container(
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.25 : 0.08),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          IconButton(
                            icon: Icon(Icons.add, size: 20, color: textPrimary),
                            onPressed: () {
                              if (!_useLiveMap) {
                                _canvasKey.currentState?.zoomIn();
                              }
                            },
                            tooltip: 'Zoom In',
                          ),
                          Container(width: 24, height: 1, color: borderColor),
                          IconButton(
                            icon: Icon(Icons.remove, size: 20, color: textPrimary),
                            onPressed: () {
                              if (!_useLiveMap) {
                                _canvasKey.currentState?.zoomOut();
                              }
                            },
                            tooltip: 'Zoom Out',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // My Location GPS Crosshair FAB
                    Container(
                      decoration: BoxDecoration(
                        color: cardBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.3 : 0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.my_location_rounded,
                          color: isDark ? const Color(0xFF53B1FD) : AppColors.primary,
                          size: 22,
                        ),
                        onPressed: () {
                          if (!_useLiveMap) {
                            _canvasKey.currentState?.recenterToUser();
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('📍 Centered on your current campus position'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        tooltip: 'Recenter to GPS Location',
                      ),
                    ),
                  ],
                ),
              ),

              // 4. Map Scale & Legend Buttons (Bottom left above sheet)
              Positioned(
                left: 16,
                bottom: 215,
                child: Row(
                  children: [
                    // Scale indicator
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: cardBg.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('50m', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textPrimary)),
                          const SizedBox(width: 4),
                          Icon(Icons.straighten, size: 12, color: textSecondary),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Legend button
                    GestureDetector(
                      onTap: _showLegendModal,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: cardBg.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('🏷️ Legend', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textPrimary)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 5. Persistent Bottom Landmark & Navigation Card
              if (activeBuilding != null)
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: borderColor, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.35 : 0.14),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Landmark Header Card
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: activeBuilding.categoryColor.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: activeBuilding.category == BuildingCategory.gates
                                  ? Icon(
                                      Icons.door_sliding_rounded,
                                      color: activeBuilding.categoryColor,
                                      size: 24,
                                    )
                                  : Center(
                                      child: SchoolBuildingSymbol(
                                        size: 24,
                                        color: activeBuilding.categoryColor,
                                        roofColor: activeBuilding.categoryColor,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          activeBuilding.name,
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w700,
                                            color: textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.verified,
                                        size: 16,
                                        color: isDark ? const Color(0xFF53B1FD) : AppColors.primary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Text(
                                        '${activeBuilding.distanceMeters}m away • ${activeBuilding.walkMinutes} min walk',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0284C7),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 5,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: textSecondary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          activeBuilding.availableSeats > 0
                                              ? '${activeBuilding.availableSeats} seats'
                                              : 'Open',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: textSecondary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Active Navigation Route Banner
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: LocationService().isOutOfService
                                ? (isDark ? const Color(0xFF7F1D1D).withOpacity(0.35) : const Color(0xFFFEF2F2))
                                : (isDark ? const Color(0xFF0F172A) : const Color(0xFFEFF6FF)),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: LocationService().isOutOfService
                                  ? const Color(0xFFEF4444).withOpacity(0.5)
                                  : (isDark ? const Color(0xFF1E3A8A) : const Color(0xFFBFDBFE)),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: LocationService().isOutOfService
                                      ? const Color(0xFFEF4444)
                                      : const Color(0xFF0284C7),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  LocationService().isOutOfService
                                      ? '⚠️ Out of Service: Return to campus via Wana, Toni, or Mermessa Gate'
                                      : '🚶 Walking route highlighted on map to ${activeBuilding.code}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: LocationService().isOutOfService
                                        ? const Color(0xFFEF4444)
                                        : (isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8)),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Action Buttons Row
                        Row(
                          children: [
                            // Lead Me on Map / Get Directions (Primary CTA)
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  if (LocationService().isOutOfService) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('⚠️ You are outside DDU Campus (Out of Service). Return via Wana, Toni, or Mermessa Gate.'),
                                        backgroundColor: Color(0xFFEF4444),
                                        duration: Duration(seconds: 3),
                                      ),
                                    );
                                  }
                                  _navigateToBuilding(activeBuilding);
                                },
                                icon: Icon(
                                  LocationService().isOutOfService ? Icons.location_off_rounded : Icons.navigation_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  LocationService().isOutOfService ? 'Out of Service' : 'Lead Me on Map',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: LocationService().isOutOfService
                                      ? const Color(0xFFEF4444)
                                      : AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Details Button
                            OutlinedButton(
                              onPressed: () {
                                if (widget.onSelectBuildingDetails != null) {
                                  widget.onSelectBuildingDetails!(activeBuilding);
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DestinationDetailsScreen(
                                        building: activeBuilding,
                                        dataService: dataService,
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: textPrimary,
                                side: BorderSide(color: borderColor),
                                minimumSize: const Size(84, 46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                              ),
                              child: const Text('Details'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final bool isDark;

  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg = isDark ? const Color(0xFF2563EB) : AppColors.primary;
    final inactiveBg = isDark ? const Color(0xFF1E293B).withOpacity(0.95) : Colors.white.withOpacity(0.92);
    final borderColor = isActive ? activeBg : (isDark ? const Color(0xFF334155) : AppColors.outline);
    final textColor = isActive ? Colors.white : (isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary);

    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isActive ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(9999),
            border: Border.all(
              color: borderColor,
            ),
            boxShadow: [
              if (isActive)
                BoxShadow(
                  color: activeBg.withOpacity(0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  final IconData? icon;
  final String? text;
  final Color? color;
  final String tooltip;
  final VoidCallback onTap;
  final bool isDark;

  const _MapControlButton({
    this.icon,
    this.text,
    this.color,
    required this.tooltip,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? const Color(0xFF334155) : Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 8,
          ),
        ],
      ),
      child: IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        icon: icon != null
            ? Icon(icon, color: color ?? (isDark ? Colors.white : AppColors.textPrimary), size: 20)
            : Text(
                text ?? '',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final IconData? icon;
  final Color color;
  final String label;
  final Color? textColor;
  final Widget? symbol;

  const _LegendItem({
    this.icon,
    required this.color,
    required this.label,
    this.textColor,
    this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: symbol ?? Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: textColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
