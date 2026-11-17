import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/campus_models.dart';
import '../services/campus_data_service.dart';
import 'navigation_screen.dart';

class DestinationDetailsScreen extends StatefulWidget {
  final CampusBuilding building;
  final Function(CampusBuilding)? onStartNavigation;
  final VoidCallback? onBack;
  final CampusDataService? dataService;

  const DestinationDetailsScreen({
    super.key,
    required this.building,
    this.onStartNavigation,
    this.onBack,
    this.dataService,
  });

  @override
  State<DestinationDetailsScreen> createState() =>
      _DestinationDetailsScreenState();
}

class _DestinationDetailsScreenState extends State<DestinationDetailsScreen> {
  int _expandedFloorIndex = 0;

  @override
  Widget build(BuildContext context) {
    final building = widget.building;
    final dataService = widget.dataService ?? CampusDataService();

    return ListenableBuilder(
      listenable: dataService,
      builder: (context, _) {
        final isSaved = dataService.isBuildingSaved(building.id);
        final isDark = dataService.isDarkMode;
        final bgColor = isDark ? const Color(0xFF0F172A) : AppColors.background;
        final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
        final borderColor = isDark ? const Color(0xFF334155) : AppColors.outline;
        final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
        final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;
        final primaryAccent = isDark ? const Color(0xFF53B1FD) : AppColors.primary;
        final buttonCircleBg = isDark ? const Color(0xFF1E293B) : Colors.white.withOpacity(0.9);
        final buttonCircleIcon = isDark ? Colors.white : AppColors.textPrimary;

        return Scaffold(
          backgroundColor: bgColor,
          body: Stack(
            children: [
              // Scrollable Body Content
              CustomScrollView(
                slivers: [
                  // Hero App Bar with Architectural Rendering
                  SliverAppBar(
                    expandedHeight: 220,
                    pinned: true,
                    backgroundColor: isDark ? const Color(0xFF0F172A) : AppColors.primary,
                    leading: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: buttonCircleBg,
                        shape: BoxShape.circle,
                        border: isDark ? Border.all(color: borderColor) : null,
                      ),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back_rounded, size: 20, color: buttonCircleIcon),
                        onPressed: widget.onBack ?? () => Navigator.maybePop(context),
                      ),
                    ),
                    actions: [
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: buttonCircleBg,
                          shape: BoxShape.circle,
                          border: isDark ? Border.all(color: borderColor) : null,
                        ),
                        child: IconButton(
                          icon: Icon(
                            isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            color: isSaved ? primaryAccent : buttonCircleIcon,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              dataService.toggleSaveBuilding(building.id);
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isSaved
                                      ? 'Removed from Saved Places'
                                      : 'Saved to your Campus Places!',
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        margin: const EdgeInsets.fromLTRB(0, 8, 16, 8),
                        decoration: BoxDecoration(
                          color: buttonCircleBg,
                          shape: BoxShape.circle,
                          border: isDark ? Border.all(color: borderColor) : null,
                        ),
                        child: IconButton(
                          icon: Icon(Icons.share_rounded, size: 18, color: buttonCircleIcon),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Building location link copied to clipboard'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Stack(
                        fit: StackFit.expand,
                    children: [
                      // Architectural Illustration Canvas
                      CustomPaint(
                        painter: _BuildingHeroPainter(
                          category: building.category,
                          isDarkMode: isDark,
                        ),
                      ),
                      // Gradient Shadow
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 60,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                      // Landmark tag badge
                      Positioned(
                        bottom: 12,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white.withOpacity(0.92),
                            borderRadius: BorderRadius.circular(20),
                            border: isDark ? Border.all(color: borderColor) : null,
                          ),
                          child: Text(
                            '🏛️ ${building.landmarkTag}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content Details Sheet
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Building Name & Badges
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              building.name,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          Icon(Icons.verified, color: primaryAccent, size: 20),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        building.amharicName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Status & Telemetry Row
                      Row(
                        children: [
                          // Open Status Pill
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.tertiaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.circle, size: 8, color: AppColors.tertiary),
                                SizedBox(width: 5),
                                Text(
                                  'Open Now',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.tertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Walking Telemetry Pill
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.directions_walk_rounded, size: 14, color: AppColors.onSecondaryContainer),
                                const SizedBox(width: 4),
                                Text(
                                  '${building.distanceMeters}m • ${building.walkMinutes} min walk',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.onSecondaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Primary Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                if (widget.onStartNavigation != null) {
                                  widget.onStartNavigation!(building);
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => NavigationScreen(destination: building),
                                    ),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.directions_walk_rounded, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Get Directions',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                dataService.toggleSaveBuilding(building.id);
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(60, 50),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              side: BorderSide(color: borderColor),
                            ),
                            child: Icon(
                              isSaved ? Icons.bookmark_added_rounded : Icons.bookmark_add_outlined,
                              color: isSaved ? primaryAccent : textPrimary,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // Short Description
                      Text(
                        'About This Location',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        building.description,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: textSecondary,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Opening Hours Card
                      Card(
                        color: cardBg,
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.schedule_rounded, size: 18, color: primaryAccent),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Opening Hours',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: textPrimary,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    'Term Time',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              Divider(color: borderColor, height: 16),
                              Text(
                                building.openingHours,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                  color: textPrimary,
                                ),
                              ),
                              if (building.crowdStatus.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  'Current: ${building.crowdStatus}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Facilities & Amenities Grid
                      Text(
                        'Facilities & Amenities',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: building.facilities.map((facility) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_circle_outline_rounded,
                                    size: 15, color: AppColors.secondary),
                                const SizedBox(width: 6),
                                Text(
                                  facility,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 22),

                      // Floor Directory (if available)
                      if (building.floors.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Floor Directory & Rooms',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                            Text(
                              '${building.floorCount} Levels',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: building.floors.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final floor = building.floors[index];
                            final isExpanded = _expandedFloorIndex == index;
                            return Card(
                              color: cardBg,
                              child: ExpansionTile(
                                initiallyExpanded: isExpanded,
                                shape: const Border(),
                                onExpansionChanged: (val) {
                                  setState(() {
                                    _expandedFloorIndex = val ? index : -1;
                                  });
                                },
                                leading: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF0F172A) : AppColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'F${floor.floorNumber}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: primaryAccent,
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  floor.floorName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  floor.description,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: textSecondary,
                                  ),
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Divider(color: borderColor, height: 8),
                                        const SizedBox(height: 4),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: floor.rooms.map((room) {
                                            return Chip(
                                              padding: EdgeInsets.zero,
                                              backgroundColor: isDark ? const Color(0xFF0F172A) : null,
                                              label: Text(room, style: TextStyle(fontSize: 10, color: textPrimary)),
                                              visualDensity: VisualDensity.compact,
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Floating Bottom Navigation Route Dock
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.near_me_rounded, color: primaryAccent, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Start Route to ${building.name}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Estimated arrival in ${building.walkMinutes} minutes',
                          style: TextStyle(fontSize: 11, color: textSecondary),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (widget.onStartNavigation != null) {
                        widget.onStartNavigation!(building);
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NavigationScreen(destination: building),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryAccent,
                      foregroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                      minimumSize: const Size(80, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: const Text('Start', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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

class _BuildingHeroPainter extends CustomPainter {
  final BuildingCategory category;
  final bool isDarkMode;

  _BuildingHeroPainter({required this.category, this.isDarkMode = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sky Background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFE0F2FE),
    );

    // Warm Sun or Celestial Moon
    if (isDarkMode) {
      canvas.drawCircle(Offset(w * 0.85, h * 0.3), 26, Paint()..color = const Color(0xFFE2E8F0));
      canvas.drawCircle(Offset(w * 0.80, h * 0.28), 24, Paint()..color = const Color(0xFF0F172A)); // crescent shadow
    } else {
      canvas.drawCircle(Offset(w * 0.85, h * 0.3), 32, Paint()..color = const Color(0xFFFEF08A));
    }

    // Distant Acacia / Campus Trees
    final treePaint = Paint()..color = isDarkMode ? const Color(0xFF064E3B) : const Color(0xFF86EFAC);
    canvas.drawCircle(Offset(w * 0.15, h * 0.65), 24, treePaint);
    canvas.drawCircle(Offset(w * 0.88, h * 0.62), 28, treePaint);

    // Main Architectural Structure
    final bldgPaint = Paint()..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.35, w * 0.60, h * 0.65),
        const Radius.circular(16),
      ),
      bldgPaint,
    );

    // Modern Glass Window Blocks
    final glassPaint = Paint()..color = isDarkMode ? const Color(0xFFFDE047).withOpacity(0.85) : const Color(0xFFBAE6FD);
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 4; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              w * 0.25 + (col * w * 0.13),
              h * 0.42 + (row * h * 0.16),
              w * 0.09,
              h * 0.10,
            ),
            const Radius.circular(4),
          ),
          glassPaint,
        );
      }
    }

    // Entrance Canopy
    final canopy = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.40, h * 0.80, w * 0.20, h * 0.20),
      const Radius.circular(8),
    );
    canvas.drawRRect(canopy, Paint()..color = isDarkMode ? const Color(0xFF53B1FD) : AppColors.primary);
  }

  @override
  bool shouldRepaint(covariant _BuildingHeroPainter oldDelegate) => oldDelegate.isDarkMode != isDarkMode;
}
