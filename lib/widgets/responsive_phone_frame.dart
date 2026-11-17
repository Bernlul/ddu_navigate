import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum DevicePreset {
  iphone16Pro('iPhone 16 Pro', 393, 852),
  pixel8('Pixel 8', 412, 892),
  tablet('Tablet Mini', 600, 900),
  fluid('Fill Screen', double.infinity, double.infinity);

  final String label;
  final double width;
  final double height;

  const DevicePreset(this.label, this.width, this.height);
}

/// A wrapper widget that ensures the DDU Navigate app delivers an authentic
/// mobile phone experience when viewed in desktop browsers, while automatically
/// expanding to 100% fluid view on native mobile screens or devtools mobile emulation.
class ResponsivePhoneFrame extends StatefulWidget {
  final Widget child;

  const ResponsivePhoneFrame({
    super.key,
    required this.child,
  });

  @override
  State<ResponsivePhoneFrame> createState() => _ResponsivePhoneFrameState();
}

class _ResponsivePhoneFrameState extends State<ResponsivePhoneFrame> {
  DevicePreset _selectedPreset = DevicePreset.pixel8;

  @override
  Widget build(BuildContext context) {
    // On native mobile (Android/iOS device), render the app directly full-screen
    if (!kIsWeb) {
      return widget.child;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth; 
        final screenHeight = constraints.maxHeight;

        // If the browser window is already mobile-sized (<= 520px) or user chose fluid
        if (screenWidth <= 520 || _selectedPreset == DevicePreset.fluid) {
          return widget.child;
        }

        // Target phone dimensions based on chosen preset
        final targetWidth = _selectedPreset.width;
        final maxHeightAllowed = screenHeight - 80;
        final targetHeight = (_selectedPreset.height > maxHeightAllowed)
            ? maxHeightAllowed
            : _selectedPreset.height;

        final phoneSize = Size(targetWidth, targetHeight);

        return Scaffold(
          backgroundColor: const Color(0xFF0F172A), // Dark slate canvas background
          body: Stack(
            children: [
              // Subtle background ambient pattern & campus watermarks
              Positioned.fill(
                child: CustomPaint(
                  painter: _DesktopBackgroundPainter(),
                ),
              ),

              // Main Desktop Viewport Container
              Column(
                children: [
                  // Top Device Control & Information Bar
                  Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B).withOpacity(0.9),
                      border: const Border(
                        bottom: BorderSide(color: Color(0xFF334155), width: 1),
                      ),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          // App Brand badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2563EB),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.navigation_rounded, color: Colors.white, size: 16),
                                SizedBox(width: 6),
                                Text(
                                  'DDU Navigate',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Mobile Preview',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 24),

                        // Device switcher
                        Container(
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF334155)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: DevicePreset.values.map((preset) {
                              final isSelected = _selectedPreset == preset;
                              return InkWell(
                                onTap: () => setState(() => _selectedPreset = preset),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    preset.label,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(width: 12),
                        // Helper hint
                        const Icon(Icons.info_outline, color: Color(0xFF64748B), size: 18),
                      ],
                    ),
                  ),
                ),

                  // Phone Frame in Center
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Container(
                          width: phoneSize.width,
                          height: phoneSize.height,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(44),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.4),
                                blurRadius: 36,
                                spreadRadius: 4,
                                offset: const Offset(0, 16),
                              ),
                              BoxShadow(
                                color: const Color(0xFF2563EB).withOpacity(0.12),
                                blurRadius: 48,
                                spreadRadius: 0,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            border: Border.all(
                              color: const Color(0xFF334155),
                              width: 8,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(36),
                            child: Stack(
                              children: [
                                // Inner App with simulated mobile MediaQuery
                                Positioned.fill(
                                  child: MediaQuery(
                                    data: MediaQuery.of(context).copyWith(
                                      size: phoneSize,
                                      padding: const EdgeInsets.only(top: 40, bottom: 20),
                                      viewPadding: const EdgeInsets.only(top: 40, bottom: 20),
                                    ),
                                    child: widget.child,
                                  ),
                                ),

                                // Simulated Dynamic Island / Camera Notch at the top
                                Align(
                                  alignment: Alignment.topCenter,
                                  child: IgnorePointer(
                                    child: Container(
                                      margin: const EdgeInsets.only(top: 10),
                                      width: 110,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(right: 12),
                                            width: 9,
                                            height: 9,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF1E293B),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                // Simulated Home Indicator bar at the bottom
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: IgnorePointer(
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 6),
                                      width: 120,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.3),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
      },
    );
  }
}

class _DesktopBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF334155).withOpacity(0.12)
      ..strokeWidth = 1.0;

    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
