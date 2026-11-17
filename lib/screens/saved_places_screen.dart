import 'package:flutter/material.dart';
import '../models/campus_models.dart';
import '../services/campus_data_service.dart';
import '../theme/app_theme.dart';
import 'destination_details_screen.dart';
import 'navigation_screen.dart';

class SavedPlacesScreen extends StatefulWidget {
  final CampusDataService dataService;

  const SavedPlacesScreen({
    super.key,
    required this.dataService,
  });

  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  String _selectedCategory = 'All';

  final List<String> _filters = [
    'All',
    'Academic',
    'Study Spots',
    'Cafeterias',
    'Services',
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.dataService,
      builder: (context, _) {
        final savedPlaces = widget.dataService.savedPlaces;
        final filteredPlaces = _selectedCategory == 'All'
            ? savedPlaces
            : savedPlaces.where((sp) {
                final building = widget.dataService.getBuildingById(sp.buildingId);
                if (building == null) return false;
                switch (_selectedCategory) {
                  case 'Academic':
                    return building.category == BuildingCategory.academic;
                  case 'Study Spots':
                    return building.category == BuildingCategory.library;
                  case 'Cafeterias':
                    return building.category == BuildingCategory.cafeteria;
                  case 'Services':
                    return building.category == BuildingCategory.offices ||
                        building.category == BuildingCategory.services;
                  default:
                    return true;
                }
              }).toList();

        final isDark = widget.dataService.isDarkMode;
        final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
        final outlineColor = isDark ? const Color(0xFF334155) : AppTheme.borderSlate;
        final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppTheme.textPrimary;
        final textMuted = isDark ? const Color(0xFF94A3B8) : AppTheme.textMuted;

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF0F172A) : AppTheme.backgroundSlate,
          appBar: AppBar(
            title: Text(
              'Saved Places',
              style: TextStyle(
                color: textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: false,
            actions: [
              IconButton(
                icon: Icon(Icons.bookmark_add_outlined, color: textPrimary),
                tooltip: 'Add Place',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Select a building from Search or Map to bookmark it.'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: _filters.map((filter) {
                    final isSelected = _selectedCategory == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: isSelected,
                        label: Text(filter),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : textPrimary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          fontSize: 13,
                        ),
                        selectedColor: isDark ? const Color(0xFF2563EB) : AppTheme.primaryBlue,
                        backgroundColor: cardBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? (isDark ? const Color(0xFF53B1FD) : AppTheme.primaryBlue)
                                : outlineColor,
                          ),
                        ),
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = filter;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${filteredPlaces.length} Saved Locations',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Swipe left to remove',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? const Color(0xFF64748B) : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Saved places list
              Expanded(
                child: filteredPlaces.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredPlaces.length,
                        separatorBuilder: (_, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final savedPlace = filteredPlaces[index];
                          final building = widget.dataService.getBuildingById(savedPlace.buildingId);
                          if (building == null) return const SizedBox.shrink();

                          return Dismissible(
                            key: Key(savedPlace.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              decoration: BoxDecoration(
                                color: Colors.red.shade500,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Icon(Icons.delete_outline, color: Colors.white, size: 24),
                                  SizedBox(width: 8),
                                  Text(
                                    'Delete',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onDismissed: (_) {
                              widget.dataService.toggleBookmark(building.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Removed ${building.name} from saved'),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () {
                                      widget.dataService.toggleBookmark(building.id, note: savedPlace.note);
                                    },
                                  ),
                                ),
                              );
                            },
                            child: _buildPlaceCard(context, savedPlace, building),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlaceCard(BuildContext context, SavedPlace savedPlace, CampusBuilding building) {
    final isDark = widget.dataService.isDarkMode;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final outlineColor = isDark ? const Color(0xFF334155) : AppTheme.borderSlate;
    final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppTheme.textPrimary;
    final textMuted = isDark ? const Color(0xFF94A3B8) : AppTheme.textMuted;
    final primaryAccent = isDark ? const Color(0xFF53B1FD) : AppTheme.primaryBlue;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: outlineColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DestinationDetailsScreen(
                  building: building,
                  dataService: widget.dataService,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: primaryAccent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(building.icon, color: primaryAccent, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  building.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppTheme.tealSecondary.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${building.walkingTimeMinutes} min walk',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.tealSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            building.code,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: primaryAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (savedPlace.note != null && savedPlace.note!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : AppTheme.backgroundSlate,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: outlineColor),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.sticky_note_2_outlined, size: 16, color: textMuted),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            savedPlace.note!,
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Divider(height: 1, color: outlineColor),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${building.distanceMeters}m away • ${building.floorCount} floors',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NavigationScreen(
                              destination: building,
                              dataService: widget.dataService,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.directions_walk, size: 16),
                      label: const Text(
                        'Directions',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bookmark_border_rounded,
              size: 36,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No saved places yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Bookmark your classroom buildings, library, labs, and dorms for instant access and one-tap directions.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textMuted,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
