import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/campus_data_service.dart';
import '../widgets/location_permission_dialog.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onGetStarted;

  const OnboardingScreen({super.key, required this.onGetStarted});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final int _currentPage = 0;

  Future<void> _handleGetStarted() async {
    // Show location permission dialog upfront when completing onboarding
    await LocationPermissionDialog.show(context);
    widget.onGetStarted();
  }

  @override
  Widget build(BuildContext context) {
    final dataService = CampusDataService();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Top Bar with Language Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // University Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.school, size: 14, color: AppColors.primary),
                        SizedBox(width: 5),
                        Text(
                          'Dire Dawa University',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Language dropdown pill
                  PopupMenuButton<AppLanguage>(
                    initialValue: dataService.currentLanguage,
                    onSelected: (lang) {
                      dataService.setLanguage(lang);
                      setState(() {});
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.language, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            dataService.currentLanguage == AppLanguage.english
                                ? 'EN'
                                : dataService.currentLanguage == AppLanguage.amharic
                                    ? 'አማ'
                                    : 'ORO',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down, size: 14, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: AppLanguage.english,
                        child: Text('English (EN)'),
                      ),
                      PopupMenuItem(
                        value: AppLanguage.amharic,
                        child: Text('አማርኛ (Amharic)'),
                      ),
                      PopupMenuItem(
                        value: AppLanguage.afaanOromo,
                        child: Text('Afaan Oromoo (Oromo)'),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Brand Logo & Title
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, Color(0xFF003D99)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(Icons.account_balance_rounded, size: 24, color: Colors.white70),
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              color: AppColors.secondary,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(Icons.location_on, size: 10, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DDU Navigate',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Smart Campus Navigation',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Hero Illustration Container
              Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.outline),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      // Illustrated Campus Scene
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _OnboardingHeroPainter(),
                        ),
                      ),
                      // Floating Waypoint Tag
                      Positioned(
                        top: 16,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.92),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.directions_walk, size: 14, color: AppColors.primary),
                              SizedBox(width: 4),
                              Text(
                                'Main Library • 2 min walk',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Headline & Subtitle
              const Text(
                'Find Your Way Around Campus',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Discover buildings, find classrooms, laboratories, and navigate Dire Dawa University with confidence.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Feature Badges
              const Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  _FeaturePill(icon: Icons.alt_route_rounded, label: 'Turn-by-Turn'),
                  _FeaturePill(icon: Icons.domain_rounded, label: '3D Campus Map'),
                  _FeaturePill(icon: Icons.wifi_off_rounded, label: '100% Offline'),
                ],
              ),

              const SizedBox(height: 20),

              // Page Indicator Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final isActive = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isActive ? 24 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : AppColors.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              ElevatedButton(
                onPressed: _handleGetStarted,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Get Started'),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _handleGetStarted,
                child: const Text(
                  'Explore Without Signing In',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingHeroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sky
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFF0FDF4),
    );

    // Sun
    canvas.drawCircle(
      Offset(w * 0.85, h * 0.25),
      28,
      Paint()..color = const Color(0xFFFEF08A),
    );

    // University Hall 3D Facade
    final buildingPaint = Paint()..color = const Color(0xFFE2E8F0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.25, h * 0.28, w * 0.50, h * 0.40),
        const Radius.circular(12),
      ),
      buildingPaint,
    );

    // Columns
    final colPaint = Paint()..color = const Color(0xFF94A3B8);
    for (int i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(w * 0.30 + (i * w * 0.09), h * 0.35, w * 0.035, h * 0.33),
        colPaint,
      );
    }

    // Pediment Roof Triangle
    final roofPath = Path()
      ..moveTo(w * 0.22, h * 0.28)
      ..lineTo(w * 0.50, h * 0.12)
      ..lineTo(w * 0.78, h * 0.28)
      ..close();
    canvas.drawPath(roofPath, Paint()..color = AppColors.primary);

    // Campus Green Grass Hill
    final grassPath = Path()
      ..moveTo(0, h * 0.65)
      ..quadraticBezierTo(w * 0.50, h * 0.55, w, h * 0.65)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(grassPath, Paint()..color = const Color(0xFFBBF7D0));

    // Curved Walkway
    final path = Path()
      ..moveTo(w * 0.10, h)
      ..quadraticBezierTo(w * 0.40, h * 0.80, w * 0.50, h * 0.68);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round,
    );

    // Blue Navigation Dash Line
    final navPath = Path()
      ..moveTo(w * 0.10, h)
      ..quadraticBezierTo(w * 0.40, h * 0.80, w * 0.50, h * 0.68);
    canvas.drawPath(
      navPath,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    // User Blue Location Pin
    canvas.drawCircle(Offset(w * 0.15, h * 0.94), 9, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(w * 0.15, h * 0.94), 7, Paint()..color = AppColors.primary);

    // Destination Pin
    canvas.drawCircle(Offset(w * 0.50, h * 0.66), 11, Paint()..color = AppColors.tertiary);
    canvas.drawCircle(Offset(w * 0.50, h * 0.66), 8, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(w * 0.50, h * 0.66), 5, Paint()..color = AppColors.tertiary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
