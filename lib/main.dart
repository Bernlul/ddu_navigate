import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/campus_models.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/qr_scanner_screen.dart';
import 'screens/saved_places_screen.dart';
import 'services/campus_data_service.dart';
import 'theme/app_theme.dart';
import 'widgets/location_permission_dialog.dart';
import 'widgets/responsive_phone_frame.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const DduNavigateApp());
}

class DduNavigateApp extends StatefulWidget {
  const DduNavigateApp({super.key});

  @override
  State<DduNavigateApp> createState() => _DduNavigateAppState();
}

class _DduNavigateAppState extends State<DduNavigateApp> {
  final CampusDataService _dataService = CampusDataService();
  bool _hasSeenOnboarding = false;

  void _completeOnboarding() {
    setState(() {
      _hasSeenOnboarding = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _dataService,
      builder: (context, _) {
        return MaterialApp(
          title: 'DDU Navigate',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _dataService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) => ResponsivePhoneFrame(child: child ?? const SizedBox()),
          home: _hasSeenOnboarding
              ? MainShellScreen(dataService: _dataService)
              : OnboardingScreen(onGetStarted: _completeOnboarding),
        );
      },
    );
  }
}

class MainShellScreen extends StatefulWidget {
  final CampusDataService dataService;

  const MainShellScreen({
    super.key,
    required this.dataService,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        LocationPermissionDialog.checkAndShowIfFirstTime(context);
      }
    });
  }

  void _onNavigateToMap() {
    setState(() {
      _currentIndex = 1; // Map tab
    });
  }

  void _onSelectBuilding(CampusBuilding building) {
    widget.dataService.selectBuilding(building);
    setState(() {
      _currentIndex = 1; // Map tab
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.dataService.isDarkMode;
    final screens = [
      HomeScreen(
        dataService: widget.dataService,
        onNavigateToMap: _onNavigateToMap,
        onSelectBuilding: _onSelectBuilding,
      ),
      MapScreen(
        dataService: widget.dataService,
      ),
      SavedPlacesScreen(
        dataService: widget.dataService,
      ),
      ProfileScreen(
        dataService: widget.dataService,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QrScannerScreen(dataService: widget.dataService),
            ),
          );
        },
        backgroundColor: AppTheme.primaryBlue,
        elevation: 4,
        shape: const CircleBorder(),
        tooltip: 'Scan Campus QR Plaque',
        child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 26),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          elevation: 0,
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
                _buildNavItem(1, Icons.map_rounded, Icons.map_outlined, 'Campus Map'),
                const SizedBox(width: 44), // Space for floating QR scanner button
                _buildNavItem(2, Icons.bookmark_rounded, Icons.bookmark_outline_rounded, 'Saved'),
                _buildNavItem(3, Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isSelected = _currentIndex == index;
    final isDark = widget.dataService.isDarkMode;
    final unselectedColor = isDark ? const Color(0xFF94A3B8) : AppTheme.textMuted;
    final selectedColor = isDark ? const Color(0xFF53B1FD) : AppTheme.primaryBlue;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : inactiveIcon,
                color: isSelected ? selectedColor : unselectedColor,
                size: 22,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? selectedColor : unselectedColor,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
