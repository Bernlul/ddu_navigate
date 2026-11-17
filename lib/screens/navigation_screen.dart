import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/campus_models.dart';
import '../services/campus_data_service.dart';
import '../services/active_navigation_service.dart';
import '../services/location_service.dart';
import '../widgets/campus_map_canvas.dart';
import '../widgets/live_campus_map.dart';

class NavigationScreen extends StatefulWidget {
  final CampusBuilding destination;
  final VoidCallback? onEndNavigation;
  final CampusDataService? dataService;

  const NavigationScreen({
    super.key,
    required this.destination,
    this.onEndNavigation,
    this.dataService,
  });

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final ActiveNavigationService _activeNavService = ActiveNavigationService();
  bool _isMuted = false;
  bool _is3D = true;
  bool _useLiveMap = true;
  int _currentStepIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _activeNavService.startNavigation(widget.destination);
      }
    });
  }

  @override
  void dispose() {
    _activeNavService.stopNavigation();
    super.dispose();
  }

  void _showTurnByTurnStepsModal() {
    final steps = CampusDataService().sampleWalkingSteps;

    final isDark = CampusDataService().isDarkMode;
    final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
    final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;
    final modalBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : AppColors.outline;

    showModalBottomSheet(
      context: context,
      backgroundColor: modalBg,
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
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Turn-by-Turn Route Steps',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  Text(
                    '${steps.length} Steps',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFF53B1FD) : AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: steps.length,
                  separatorBuilder: (context, index) => Divider(
                    color: borderColor,
                    height: 16,
                  ),
                  itemBuilder: (context, index) {
                    final step = steps[index];
                    final isCurrent = index == _currentStepIndex;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _currentStepIndex = index;
                        });
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: isCurrent
                                    ? (isDark ? const Color(0xFF53B1FD) : AppColors.primary)
                                    : (isDark ? const Color(0xFF0F172A) : AppColors.primaryContainer),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                step.maneuverIcon,
                                color: isCurrent ? (isDark ? const Color(0xFF0F172A) : Colors.white) : (isDark ? const Color(0xFF53B1FD) : AppColors.primary),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    step.instruction,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight:
                                          isCurrent ? FontWeight.bold : FontWeight.w600,
                                      color: isCurrent
                                          ? (isDark ? const Color(0xFF53B1FD) : AppColors.primary)
                                          : textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    step.secondaryInstruction,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '• ${step.distanceMeters}m (${step.landmarkReference})',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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

  void _showReportProblemDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Report Campus Map Issue'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Help DDU campus maintain accurate walkways and building paths.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              ListTile(
                dense: true,
                leading: const Icon(Icons.block_rounded, color: AppColors.error),
                title: const Text('Walkway Closed / Construction'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Report submitted. Thank you!')),
                  );
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.door_front_door_outlined, color: AppColors.warning),
                title: const Text('Entrance Relocated / Locked'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Report submitted. Thank you!')),
                  );
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.pin_drop_outlined, color: AppColors.primary),
                title: const Text('Inaccurate GPS Navigation Arrow'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Report submitted. Thank you!')),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  String _getPhaseBadgeText(NavigationPhase? phase) {
    if (LocationService().isOutOfService) {
      return '⚠️ OUT OF SERVICE';
    }
    switch (phase) {
      case NavigationPhase.offRoadApproach:
        return 'OFF-ROAD CONNECTOR';
      case NavigationPhase.turnNow:
        return 'TURN NOW';
      case NavigationPhase.approachingTurn:
        return 'APPROACHING TURN';
      case NavigationPhase.headOut:
        return 'HEAD OUT';
      case NavigationPhase.wrongDirection:
        return '⚠️ WRONG DIRECTION';
      case NavigationPhase.moveBackward:
        return '⚠️ MOVE BACKWARD';
      case NavigationPhase.arrived:
        return 'ARRIVED';
      case null:
        return 'LIVE CAMPUS NAVIGATION';
    }
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    final dataService = CampusDataService();

    return ListenableBuilder(
      listenable: Listenable.merge([_activeNavService, LocationService()]),
      builder: (context, _) {
        final guidance = _activeNavService.currentState;
        final isDark = dataService.isDarkMode;
        final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
        final borderColor = isDark ? const Color(0xFF334155) : AppColors.outline;
        final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
        final textSecondary = isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;
        final primaryAccent = isDark ? const Color(0xFF53B1FD) : AppColors.primary;

        final isOutOfService = LocationService().isOutOfService;
        final themeColor = isOutOfService ? const Color(0xFFEF4444) : (guidance?.themeColor ?? AppColors.primary);
        final instruction = isOutOfService
            ? 'Out of Service • Outside DDU Campus'
            : (guidance?.instruction ?? 'Proceed to ${destination.name}');
        final secondaryInstruction = isOutOfService
            ? 'Return to campus via Wana Gate, Toni Gate, or Mermessa Gate'
            : (guidance?.secondaryInstruction ?? 'Follow the highlighted campus path');
        final bannerIcon = isOutOfService
            ? Icons.location_off_rounded
            : (guidance?.bannerIcon ?? Icons.straight_rounded);
        final isWarning = isOutOfService || (guidance?.isWarning ?? false);
        final isOffRoad = guidance?.isOffRoad ?? false;

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Full-screen Route Map (Live Phone GPS or 3D Vector Canvas)
              Positioned.fill(
                child: _useLiveMap
                    ? LiveCampusMap(
                        destinationBuilding: destination,
                        showNavigationRoute: true,
                        onBuildingTapped: (b) {},
                      )
                    : CampusMapCanvas(
                        showNavigationRoute: true,
                        destinationBuilding: destination,
                        is3DMode: _is3D,
                        isDarkMode: isDark,
                      ),
              ),

              // 2. Top Turn-by-Turn Maneuver HUD Card
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isWarning
                            ? const Color(0xFF7F1D1D) // Dark Red for Warning
                            : (isOffRoad
                                ? const Color(0xFF0F2B48) // Blue-Navy for Off-road
                                : AppColors.textPrimary), // Dark Navy (#101828)
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isWarning ? const Color(0xFFEF4444) : themeColor.withOpacity(0.5),
                          width: isWarning ? 2.0 : 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isWarning
                                ? const Color(0xFFEF4444).withOpacity(0.35)
                                : Colors.black.withOpacity(0.28),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Top Status Badge
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: themeColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _getPhaseBadgeText(guidance?.phase),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              if (guidance != null)
                                Text(
                                  '${guidance.totalRemainingMeters.round()} m • ETA: ${guidance.etaMinutes} min',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white70,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          Row(
                            children: [
                              // Large Bold Maneuver Icon
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: themeColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: themeColor.withOpacity(0.4),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  bannerIcon,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 14),

                              // Maneuver Directives
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      instruction,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: isWarning ? const Color(0xFFFCA5A5) : Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      secondaryInstruction,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white.withOpacity(0.85),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),
                          const Divider(color: Colors.white24, height: 1),
                          const SizedBox(height: 8),

                          // Telemetry Status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: isWarning ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isWarning ? 'Direction Discrepancy' : 'Real-time Turn Guidance Active',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'Facing: ${LocationService().headingDegrees.round()}°',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // 3. Floating Right Quick Actions
            Positioned(
              right: 16,
              top: 195,
              child: Column(
              children: [
                // Voice Mute Toggle
                _FloatingRoundBtn(
                  icon: _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  color: _isMuted ? textSecondary : primaryAccent,
                  isDark: isDark,
                  onTap: () {
                    setState(() => _isMuted = !_isMuted);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_isMuted ? 'Voice guidance muted' : 'Voice guidance active'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),

                // Live GPS / 3D Canvas Perspective Toggle
                _FloatingRoundBtn(
                  icon: _useLiveMap ? Icons.satellite_alt_rounded : Icons.view_in_ar_rounded,
                  color: primaryAccent,
                  isDark: isDark,
                  onTap: () {
                    setState(() => _useLiveMap = !_useLiveMap);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_useLiveMap ? '🛰️ Live GPS Map navigation active' : '🏛️ 3D Canvas view active'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),

                // 3D Perspective Toggle (when using 3D canvas)
                if (!_useLiveMap) ...[
                  _FloatingRoundBtn(
                    text: _is3D ? '3D' : '2D',
                    isDark: isDark,
                    onTap: () => setState(() => _is3D = !_is3D),
                  ),
                  const SizedBox(height: 8),
                ],

                // Report Hazard Button
                _FloatingRoundBtn(
                  icon: Icons.flag_outlined,
                  color: AppColors.error,
                  isDark: isDark,
                  onTap: _showReportProblemDialog,
                ),
              ],
            ),
          ),

          // 4. Bottom Trip Summary Drawer
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: isDark ? Border(top: BorderSide(color: borderColor)) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.35 : 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Trip Telemetry Stats — or Out-of-Service blocked state
                  if (isOutOfService) ...[
                    // Out-of-Service Banner inside bottom drawer
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7F1D1D).withOpacity(0.18),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.location_off_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '⚠️ Outside DDU Campus — Out of Service',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFEF4444),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Return via Wana, Toni, or Mermessa Gate to resume navigation.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Gate shortcuts when out of service
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _GateShortcutChip(label: '🚪 Wana Gate', isDark: isDark),
                          const SizedBox(width: 8),
                          _GateShortcutChip(label: '🚪 Toni Gate', isDark: isDark),
                          const SizedBox(width: 8),
                          _GateShortcutChip(label: '🚪 Mermessa Gate', isDark: isDark),
                        ],
                      ),
                    ),
                  ] else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${destination.walkMinutes}',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: primaryAccent,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'min',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: primaryAccent,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              '${destination.distanceMeters} m',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0F172A) : AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'ETA: 09:44 AM',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: primaryAccent,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Route Progress Bar (65% completed)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: 0.65,
                        minHeight: 6,
                        backgroundColor: borderColor,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Destination label
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: AppColors.tertiary, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Destination: ${destination.name}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Bottom Action Buttons
                  Row(
                    children: [
                      // Steps List Modal Trigger
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _showTurnByTurnStepsModal,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: borderColor),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.format_list_bulleted_rounded, size: 18, color: primaryAccent),
                              const SizedBox(width: 6),
                              Text('All Steps', style: TextStyle(color: textPrimary)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // End Navigation
                      Expanded(
                        child: ElevatedButton(
                          onPressed: widget.onEndNavigation ?? () => Navigator.maybePop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626), // Danger Red
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.close_rounded, size: 18),
                              SizedBox(width: 6),
                              Text('End Route'),
                            ],
                          ),
                        ),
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

class _GateShortcutChip extends StatelessWidget {
  final String label;
  final bool isDark;

  const _GateShortcutChip({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626),
        ),
      ),
    );
  }
}

class _FloatingRoundBtn extends StatelessWidget {
  final IconData? icon;
  final String? text;
  final Color? color;
  final bool isDark;
  final VoidCallback onTap;

  const _FloatingRoundBtn({
    this.icon,
    this.text,
    this.color,
    this.isDark = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: BoxShape.circle,
        border: isDark ? Border.all(color: const Color(0xFF334155)) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.35 : 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onTap,
        icon: icon != null
            ? Icon(icon, color: color ?? (isDark ? Colors.white : AppColors.textPrimary), size: 20)
            : Text(
                text ?? '',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color ?? (isDark ? Colors.white : AppColors.textPrimary),
                ),
              ),
      ),
    );
  }
}
