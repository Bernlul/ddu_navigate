import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/campus_models.dart';
import '../services/campus_data_service.dart';
import '../widgets/school_building_symbol.dart';
import 'destination_details_screen.dart';
import 'navigation_screen.dart';

class SearchScreen extends StatefulWidget {
  final Function(CampusBuilding)? onSelectBuilding;
  final Function(CampusBuilding)? onStartNavigation;
  final VoidCallback? onBack;
  final CampusDataService? dataService;

  const SearchScreen({
    super.key,
    this.onSelectBuilding,
    this.onStartNavigation,
    this.onBack,
    this.dataService,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late final CampusDataService _dataService = widget.dataService ?? CampusDataService();

  @override
  void initState() {
    super.initState();
    _searchController.text = _dataService.searchQuery;
    _searchController.addListener(() {
      setState(() {
        _dataService.setSearchQuery(_searchController.text);
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _dataService,
      builder: (context, _) {
        final query = _searchController.text.trim();
        final results = _dataService.filteredBuildings;
        final recentSearches = _dataService.recentSearches;
        final popularBuildings = _dataService.allBuildings.take(4).toList();

        final isDark = _dataService.isDarkMode;
        final bgColor = isDark ? const Color(0xFF0F172A) : AppColors.background;
        final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
        final borderColor = isDark ? const Color(0xFF334155) : AppColors.outline;
        final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
        final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;
        final primaryAccent = isDark ? const Color(0xFF53B1FD) : AppColors.primary;

        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: Column(
              children: [
                // Top Search Bar Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_rounded, color: textPrimary),
                        onPressed: () {
                          if (widget.onBack != null) {
                            widget.onBack!();
                          } else {
                            Navigator.pop(context);
                          }
                        },
                      ),
                      Expanded(
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(9999),
                            border: Border.all(color: borderColor),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            focusNode: _focusNode,
                            autofocus: true,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search buildings, classrooms, offices...',
                              hintStyle: TextStyle(
                                color: textSecondary,
                                fontSize: 14,
                              ),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: primaryAccent,
                                size: 22,
                              ),
                              suffixIcon: query.isNotEmpty
                                  ? IconButton(
                                      icon: Icon(Icons.close_rounded, size: 18, color: textSecondary),
                                      onPressed: () {
                                        _searchController.clear();
                                        _dataService.setSearchQuery('');
                                      },
                                    )
                                  : Icon(
                                      Icons.mic_none_rounded,
                                      color: textSecondary,
                                      size: 20,
                                    ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onSubmitted: (term) {
                              _dataService.addRecentSearch(term);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Horizontal Filter Chips
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                  child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterPill(
                      label: 'All',
                      isSelected: _dataService.selectedCategory == null,
                      isDark: isDark,
                      onTap: () {
                        setState(() => _dataService.setCategoryFilter(null));
                      },
                    ),
                    _FilterPill(
                      label: '🚪 Gates',
                      isSelected: _dataService.selectedCategory == BuildingCategory.gates,
                      isDark: isDark,
                      onTap: () {
                        setState(() => _dataService.setCategoryFilter(
                              _dataService.selectedCategory == BuildingCategory.gates
                                  ? null
                                  : BuildingCategory.gates,
                            ));
                      },
                    ),
                    _FilterPill(
                      label: 'Buildings',
                      isSelected: _dataService.selectedCategory == BuildingCategory.academic,
                      isDark: isDark,
                      onTap: () {
                        setState(() => _dataService.setCategoryFilter(
                              _dataService.selectedCategory == BuildingCategory.academic
                                  ? null
                                  : BuildingCategory.academic,
                            ));
                      },
                    ),
                    _FilterPill(
                      label: 'Libraries',
                      isSelected: _dataService.selectedCategory == BuildingCategory.library,
                      isDark: isDark,
                      onTap: () {
                        setState(() => _dataService.setCategoryFilter(
                              _dataService.selectedCategory == BuildingCategory.library
                                  ? null
                                  : BuildingCategory.library,
                            ));
                      },
                    ),
                    _FilterPill(
                      label: 'Dining',
                      isSelected: _dataService.selectedCategory == BuildingCategory.cafeteria,
                      isDark: isDark,
                      onTap: () {
                        setState(() => _dataService.setCategoryFilter(
                              _dataService.selectedCategory == BuildingCategory.cafeteria
                                  ? null
                                  : BuildingCategory.cafeteria,
                            ));
                      },
                    ),
                    _FilterPill(
                      label: 'Laboratories',
                      isSelected: _dataService.selectedCategory == BuildingCategory.laboratories,
                      isDark: isDark,
                      onTap: () {
                        setState(() => _dataService.setCategoryFilter(
                              _dataService.selectedCategory == BuildingCategory.laboratories
                                  ? null
                                  : BuildingCategory.laboratories,
                            ));
                      },
                    ),
                    _FilterPill(
                      label: 'Offices',
                      isSelected: _dataService.selectedCategory == BuildingCategory.offices,
                      isDark: isDark,
                      onTap: () {
                        setState(() => _dataService.setCategoryFilter(
                              _dataService.selectedCategory == BuildingCategory.offices
                                  ? null
                                  : BuildingCategory.offices,
                            ));
                      },
                    ),
                  ],
                ),
              ),
            ),

            Divider(color: borderColor, height: 16),

            // Content Area: Search Results OR Recent Searches & Popular
            Expanded(
              child: query.isNotEmpty || _dataService.selectedCategory != null
                  ? _buildSearchResults(results, isDark)
                  : _buildRecentAndPopular(recentSearches, popularBuildings, isDark),
            ),
          ],
        ),
      ),
    );
  },
);
}

  Widget _buildSearchResults(List<CampusBuilding> results, bool isDark) {
    final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
    final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;

    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.search_off_rounded, size: 40, color: isDark ? const Color(0xFF53B1FD) : AppColors.primary),
              ),
              const SizedBox(height: 16),
              Text(
                'No Campus Location Found',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Try searching for "Library", "Cafeteria", "Lab", or building codes like "TECH-A".',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: results.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final building = results[index];
        return Card(
          color: cardBg,
          child: InkWell(
            onTap: () {
              _dataService.addRecentSearch(building.name);
              if (widget.onSelectBuilding != null) {
                widget.onSelectBuilding!(building);
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DestinationDetailsScreen(
                      building: building,
                      dataService: _dataService,
                    ),
                  ),
                );
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                children: [
                  // Icon
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: building.categoryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: building.category == BuildingCategory.gates
                        ? Icon(Icons.door_sliding_rounded, color: building.categoryColor, size: 22)
                        : SchoolBuildingSymbol(size: 22, color: building.categoryColor),
                  ),
                  const SizedBox(width: 12),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          building.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          building.landmarkTag,
                          style: TextStyle(
                            fontSize: 11,
                            color: textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '${building.distanceMeters}m',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.secondary,
                              ),
                            ),
                            Text(' • ', style: TextStyle(color: textSecondary)),
                            Text(
                              '${building.walkMinutes} min walk',
                              style: TextStyle(fontSize: 12, color: textSecondary),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              building.code,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isDark ? const Color(0xFF53B1FD) : AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Navigate Quick Action
                  IconButton(
                    icon: Icon(Icons.directions_walk_rounded, color: isDark ? const Color(0xFF53B1FD) : AppColors.primary),
                    onPressed: () {
                      _dataService.addRecentSearch(building.name);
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
                    tooltip: 'Start Walking',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentAndPopular(
    List<String> recentSearches,
    List<CampusBuilding> popularBuildings,
    bool isDark,
  ) {
    final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
    final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent Searches Header
          if (recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Searches',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _dataService.clearRecentSearches();
                    });
                  },
                  child: Text(
                    'Clear All',
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // Recent Search Items
            ...recentSearches.map((term) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.history_rounded, size: 20, color: textSecondary),
                  title: Text(
                    term,
                    style: TextStyle(fontSize: 14, color: textPrimary),
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.close, size: 16, color: textSecondary),
                    onPressed: () {
                      setState(() {
                        _dataService.removeRecentSearch(term);
                      });
                    },
                  ),
                  onTap: () {
                    _searchController.text = term;
                  },
                )),
            const SizedBox(height: 16),
          ],

          // Popular on Campus Section
          Row(
            children: [
              const Icon(Icons.local_fire_department_rounded, color: Color(0xFFF97316), size: 18),
              const SizedBox(width: 6),
              Text(
                'Popular on DDU Campus',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: popularBuildings.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final b = popularBuildings[index];
              return Card(
                color: cardBg,
                child: ListTile(
                  onTap: () {
                    if (widget.onSelectBuilding != null) {
                      widget.onSelectBuilding!(b);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DestinationDetailsScreen(
                            building: b,
                            dataService: _dataService,
                          ),
                        ),
                      );
                    }
                  },
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: b.categoryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: b.category == BuildingCategory.gates
                        ? Icon(Icons.door_sliding_rounded, color: b.categoryColor, size: 20)
                        : Center(
                            child: SchoolBuildingSymbol(
                              size: 20,
                              color: b.categoryColor,
                              roofColor: b.categoryColor,
                            ),
                          ),
                  ),
                  title: Text(
                    b.name,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary),
                  ),
                  subtitle: Text(
                    '${b.categoryLabel} • ${b.distanceMeters}m (${b.walkMinutes} min walk)',
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: textSecondary),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.isSelected,
    this.isDark = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final unselectedBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final unselectedBorder = isDark ? const Color(0xFF334155) : AppColors.outline;
    final unselectedText = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
    final selectedBg = isDark ? const Color(0xFF53B1FD) : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : unselectedBg,
            borderRadius: BorderRadius.circular(9999),
            border: Border.all(
              color: isSelected ? selectedBg : unselectedBorder,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? (isDark ? const Color(0xFF0F172A) : Colors.white) : unselectedText,
            ),
          ),
        ),
      ),
    );
  }
}
