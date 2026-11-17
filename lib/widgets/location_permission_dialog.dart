import 'package:flutter/material.dart';
import '../services/campus_data_service.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';

class LocationPermissionDialog extends StatefulWidget {
  final VoidCallback? onGranted;

  const LocationPermissionDialog({super.key, this.onGranted});

  static Future<bool> show(BuildContext context, {VoidCallback? onGranted}) async {
    LocationService().markPermissionPrompted();
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => LocationPermissionDialog(onGranted: onGranted),
    );
    return result ?? false;
  }

  static Future<void> checkAndShowIfFirstTime(BuildContext context) async {
    final loc = LocationService();
    if (!loc.hasLocationPermission && !loc.hasPromptedPermission) {
      loc.markPermissionPrompted();
      await Future.delayed(const Duration(milliseconds: 600));
      if (context.mounted) {
        await show(context);
      }
    }
  }

  @override
  State<LocationPermissionDialog> createState() => _LocationPermissionDialogState();
}

class _LocationPermissionDialogState extends State<LocationPermissionDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _isRequesting = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _handleAllow() async {
    setState(() {
      _isRequesting = true;
    });

    final granted = await LocationService().requestLocationPermission();

    if (mounted) {
      setState(() {
        _isRequesting = false;
      });
      Navigator.of(context).pop(granted);

      if (granted) {
        widget.onGranted?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Campus GPS Active • Location Recognized',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: Color(0xFF10B981),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CampusDataService().isDarkMode;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
    final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;

    return Dialog(
      backgroundColor: cardBg,
      elevation: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated GPS Radar Beacon
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer Ripple
                    Container(
                      width: 76 + (_pulseController.value * 20),
                      height: 76 + (_pulseController.value * 20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0284C7)
                            .withOpacity((1.0 - _pulseController.value) * 0.25),
                      ),
                    ),
                    // Core Icon Circle
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0284C7), Color(0xFF0EA5E9)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0284C7).withOpacity(0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.my_location_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 22),

            // Title
            Text(
              'Enable Campus Location',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: textPrimary,
                letterSpacing: -0.3,
              ),
            ),

            const SizedBox(height: 10),

            // Description
            Text(
              'To show where you are on the Dire Dawa University campus, recognize nearby buildings, and provide live walking guidance, please allow location access.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: textSecondary,
              ),
            ),

            const SizedBox(height: 18),

            // Feature Highlights
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                children: [
                  _FeatureRow(
                    icon: Icons.pin_drop_rounded,
                    color: const Color(0xFF0284C7),
                    text: 'Know exactly where you are in the campus',
                    textColor: textPrimary,
                  ),
                  const SizedBox(height: 10),
                  _FeatureRow(
                    icon: Icons.door_sliding_rounded,
                    color: const Color(0xFF059669),
                    text: 'Fast access to Wana, Toni & Mermessa gates',
                    textColor: textPrimary,
                  ),
                  const SizedBox(height: 10),
                  _FeatureRow(
                    icon: Icons.warning_amber_rounded,
                    color: const Color(0xFFF59E0B),
                    text: 'Alerts you if you are outside campus boundaries',
                    textColor: textPrimary,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isRequesting ? null : _handleAllow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isRequesting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.gps_fixed_rounded, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Allow Location Access',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 8),

            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text(
                'Explore Manually',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final Color textColor;

  const _FeatureRow({
    required this.icon,
    required this.color,
    required this.text,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withOpacity(0.14),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: color, size: 15),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}
