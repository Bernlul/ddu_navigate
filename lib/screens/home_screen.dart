import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/campus_models.dart';
import '../services/campus_data_service.dart';
import '../services/location_service.dart';
import '../widgets/campus_map_canvas.dart';
import '../widgets/location_permission_dialog.dart';
import 'destination_details_screen.dart';
import 'offline_map_screen.dart';
import 'qr_scanner_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onNavigateToMap;
  final VoidCallback? onNavigateToSearch;
  final Function(CampusBuilding)? onSelectBuilding;
  final VoidCallback? onOpenQrScanner;
  final VoidCallback? onOpenOfflineMap;
  final CampusDataService? dataService;

  const HomeScreen({
    super.key,
    this.onNavigateToMap,
    this.onNavigateToSearch,
    this.onSelectBuilding,
    this.onOpenQrScanner,
    this.onOpenOfflineMap,
    this.dataService,
  });

  @override
  @override
  Widget build(BuildContext context) {
    final effectiveDataService = dataService ?? CampusDataService();
    final nearbyBuildings = effectiveDataService.allBuildings.take(4).toList();

    void handleOpenSearch() {
      if (onNavigateToSearch != null) {
        onNavigateToSearch!();
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SearchScreen(
              dataService: effectiveDataService,
              onSelectBuilding: (b) {
                if (onSelectBuilding != null) {
                  onSelectBuilding!(b);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DestinationDetailsScreen(
                        building: b,
                        dataService: effectiveDataService,
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        );
      }
    }

    void handleSelectBuilding(CampusBuilding b) {
      if (onSelectBuilding != null) {
        onSelectBuilding!(b);
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DestinationDetailsScreen(
              building: b,
              dataService: effectiveDataService,
            ),
          ),
        );
      }
    }

    void handleOpenQr() {
      if (onOpenQrScanner != null) {
        onOpenQrScanner!();
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QrScannerScreen(dataService: effectiveDataService),
          ),
        );
      }
    }

    void handleOpenOffline() {
      if (onOpenOfflineMap != null) {
        onOpenOfflineMap!();
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OfflineMapScreen(dataService: effectiveDataService),
          ),
        );
      }
    }

    return ListenableBuilder(
      listenable: effectiveDataService,
      builder: (context, _) {
        final isDark = effectiveDataService.isDarkMode;
        final bgColor = isDark ? const Color(0xFF0F172A) : AppColors.background;
        final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
        final borderColor = isDark ? const Color(0xFF334155) : AppColors.outline;
        final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
        final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;

        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Header with Avatar, Greeting & Location Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Location badge
                            ListenableBuilder(
                              listenable: LocationService(),
                              builder: (context, _) {
                                final loc = LocationService();
                                final isOut = loc.isOutOfService;
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isOut
                                        ? const Color(0xFFEF4444).withOpacity(0.15)
                                        : (isDark ? const Color(0xFF1E3A8A).withOpacity(0.5) : AppColors.primaryContainer),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isOut
                                          ? const Color(0xFFEF4444)
                                          : (isDark ? const Color(0xFF2563EB) : AppColors.outline),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isOut ? Icons.location_off_rounded : Icons.location_on,
                                        size: 12,
                                        color: isOut ? const Color(0xFFEF4444) : (isDark ? const Color(0xFF93C5FD) : AppColors.primary),
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          isOut
                                              ? '⚠️ Out of Service • Outside DDU'
                                              : '📍 DDU Campus • Live GPS Active',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: isOut ? const Color(0xFFEF4444) : (isDark ? const Color(0xFF93C5FD) : AppColors.primary),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Hello, Student 👋',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              'Where do you want to go today?',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Actions: QR Scanner & Offline Map Badge
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.filledTonal(
                            onPressed: handleOpenQr,
                            icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                            style: IconButton.styleFrom(
                              backgroundColor: isDark ? const Color(0xFF134E4A) : AppColors.secondaryContainer,
                              foregroundColor: isDark ? const Color(0xFF5EEAD4) : AppColors.onSecondaryContainer,
                            ),
                            tooltip: 'Scan Campus QR Code',
                          ),
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            onPressed: handleOpenOffline,
                            icon: const Icon(Icons.cloud_done_rounded, size: 20),
                            style: IconButton.styleFrom(
                              backgroundColor: isDark ? const Color(0xFF1E3A8A) : AppColors.primaryContainer,
                              foregroundColor: isDark ? const Color(0xFF93C5FD) : AppColors.primary,
                            ),
                            tooltip: 'Offline Map Pack',
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Search Bar
                  GestureDetector(
                    onTap: handleOpenSearch,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(9999), // Pill
                        border: Border.all(color: borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search_rounded, color: isDark ? const Color(0xFF53B1FD) : AppColors.primary, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Search buildings, classrooms, offices...',
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Icon(Icons.mic_none_rounded, color: textSecondary, size: 20),
                          const SizedBox(width: 8),
                          Icon(Icons.tune_rounded, color: textSecondary, size: 18),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Location Permission Request Banner (when permission not yet granted)
                  ListenableBuilder(
                    listenable: LocationService(),
                    builder: (context, _) {
                      final loc = LocationService();
                      if (loc.hasLocationPermission) return const SizedBox.shrink();
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF3B2A08) : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFF59E0B).withOpacity(0.6),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF59E0B).withOpacity(0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF59E0B),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.gps_fixed_rounded, color: Colors.white, size: 16),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Location Access Needed',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: isDark ? Colors.white : const Color(0xFF92400E),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Enable GPS to recognize your exact building on DDU campus',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: isDark ? const Color(0xFFFDE68A) : const Color(0xFFB45309),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () {
                                LocationPermissionDialog.show(context);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF59E0B),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'Enable',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // Out-of-Service full-width alert banner (shown only when outside campus)
                  ListenableBuilder(
                    listenable: LocationService(),
                    builder: (context, _) {
                      if (!LocationService().isOutOfService) return const SizedBox.shrink();
                      return Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF7F1D1D).withOpacity(0.35)
                                  : const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFEF4444).withOpacity(0.6),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEF4444),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.location_off_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '⚠️ Out of Service — Outside DDU Campus',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFFEF4444),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Navigation is disabled. Return via Wana, Toni, or Mermessa Gate.',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark
                                              ? const Color(0xFFFCA5A5)
                                              : const Color(0xFF991B1B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      );
                    },
                  ),

                  // Quick Categories Section
                  Text(
                    'Explore Campus',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _CategoryChip(
                          icon: Icons.door_sliding_rounded,
                          label: 'Gates (Wana/Toni/Mermessa)',
                          color: const Color(0xFF0D9488),
                          isDark: isDark,
                          onTap: () {
                            effectiveDataService.setCategoryFilter(BuildingCategory.gates);
                            handleOpenSearch();
                          },
                        ),
                        _CategoryChip(
                          icon: Icons.school_rounded,
                          label: 'Academic',
                          color: const Color(0xFF6366F1),
                          isDark: isDark,
                          onTap: () {
                            effectiveDataService.setCategoryFilter(BuildingCategory.academic);
                            handleOpenSearch();
                          },
                        ),
                        _CategoryChip(
                          icon: Icons.local_library_rounded,
                          label: 'Library',
                          color: isDark ? const Color(0xFF53B1FD) : AppColors.primary,
                          isDark: isDark,
                          onTap: () {
                            effectiveDataService.setCategoryFilter(BuildingCategory.library);
                            handleOpenSearch();
                          },
                        ),
                        _CategoryChip(
                          icon: Icons.restaurant_rounded,
                          label: 'Cafeteria',
                          color: const Color(0xFFF97316),
                          isDark: isDark,
                          onTap: () {
                            effectiveDataService.setCategoryFilter(BuildingCategory.cafeteria);
                            handleOpenSearch();
                          },
                        ),
                        _CategoryChip(
                          icon: Icons.science_rounded,
                          label: 'Laboratories',
                          color: AppColors.secondary,
                          isDark: isDark,
                          onTap: () {
                            effectiveDataService.setCategoryFilter(BuildingCategory.laboratories);
                            handleOpenSearch();
                          },
                        ),
                        _CategoryChip(
                          icon: Icons.hotel_rounded,
                          label: 'Dormitories',
                          color: const Color(0xFF8B5CF6),
                          isDark: isDark,
                          onTap: () {
                            effectiveDataService.setCategoryFilter(BuildingCategory.dormitories);
                            handleOpenSearch();
                          },
                        ),
                        _CategoryChip(
                          icon: Icons.business_rounded,
                          label: 'Offices',
                          color: const Color(0xFF0284C7),
                          isDark: isDark,
                          onTap: () {
                            effectiveDataService.setCategoryFilter(BuildingCategory.offices);
                            handleOpenSearch();
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Campus Map Preview Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.gps_fixed_rounded,
                                size: 18,
                                color: isDark ? const Color(0xFF53B1FD) : AppColors.primary),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Live Campus GPS Map',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Live GPS status badge — reacts to out-of-service state
                      ListenableBuilder(
                        listenable: LocationService(),
                        builder: (context, _) {
                          final isOut = LocationService().isOutOfService;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isOut
                                  ? const Color(0xFFEF4444).withOpacity(0.12)
                                  : const Color(0xFF10B981).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isOut
                                    ? const Color(0xFFEF4444).withOpacity(0.4)
                                    : const Color(0xFF10B981).withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.fiber_manual_record_rounded,
                                  size: 8,
                                  color: isOut ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isOut ? 'Out of Service' : 'Live GPS',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isOut ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Campus Map Preview Card
                  Container(
                    width: double.infinity,
                    height: 230,
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Stack(
                        children: [
                          // Vector Map Canvas preview
                          Positioned.fill(
                            child: CampusMapCanvas(
                              showNavigationRoute: true,
                              onBuildingTapped: handleSelectBuilding,
                            ),
                          ),

                          // Gradient overlay at bottom
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            height: 80,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    cardColor.withOpacity(0.9),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ),

                          // Compass rose badge on top right
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: cardColor.withOpacity(0.92),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderColor),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.explore_rounded, size: 14, color: isDark ? const Color(0xFF53B1FD) : AppColors.primary),
                                  const SizedBox(width: 4),
                                  Text(
                                    'N',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Floating Navigate / Out-of-Service Action Pill
                          Positioned(
                            bottom: 14,
                            left: 16,
                            right: 16,
                            child: ListenableBuilder(
                              listenable: LocationService(),
                              builder: (context, _) {
                                final isOut = LocationService().isOutOfService;
                                return ElevatedButton(
                                  onPressed: isOut ? null : onNavigateToMap,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isOut
                                        ? const Color(0xFFEF4444)
                                        : (isDark ? const Color(0xFF2563EB) : AppColors.primary),
                                    disabledBackgroundColor: const Color(0xFFEF4444).withOpacity(0.85),
                                    elevation: 4,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isOut ? Icons.location_off_rounded : Icons.map_rounded,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          isOut
                                              ? 'Out of Service — Outside Campus'
                                              : 'Explore Full Campus Map',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      if (!isOut) ...[
                                        const SizedBox(width: 4),
                                        const Icon(Icons.arrow_forward_rounded,
                                            size: 16, color: Colors.white),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Nearby Locations Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Nearby Locations',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: handleOpenSearch,
                        child: Text(
                          'View all',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark ? const Color(0xFF53B1FD) : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Nearby Locations List Cards
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: nearbyBuildings.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final building = nearbyBuildings[index];
                      return _NearbyPlaceCard(
                        building: building,
                        isDark: isDark,
                        onTap: () => handleSelectBuilding(building),
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isDark;

  const _CategoryChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? const Color(0xFF334155) : AppColors.outline),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NearbyPlaceCard extends StatelessWidget {
  final CampusBuilding building;
  final VoidCallback onTap;
  final bool isDark;

  const _NearbyPlaceCard({
    required this.building,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
    final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;

    return Card(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isDark ? const Color(0xFF334155) : AppColors.outline, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Category Icon Container
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: building.categoryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  building.categoryIcon,
                  color: building.categoryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),

              // Title & Walk Distance
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      building.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      children: [
                        Text(
                          '${building.distanceMeters}m',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary,
                          ),
                        ),
                        Text(
                          '•',
                          style: TextStyle(color: textSecondary),
                        ),
                        Text(
                          '${building.walkMinutes} min walk',
                          style: TextStyle(
                            fontSize: 12,
                            color: textSecondary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF064E3B) : AppColors.tertiaryContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Open',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: isDark ? const Color(0xFF6EE7B7) : AppColors.tertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Directions Arrow Button
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E3A8A) : AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: isDark ? const Color(0xFF93C5FD) : AppColors.primary,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
