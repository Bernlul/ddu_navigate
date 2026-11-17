import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../models/campus_models.dart';
import '../services/campus_data_service.dart';
import '../services/ddu_osm_data.dart';
import '../services/location_service.dart';
import 'school_building_symbol.dart';

class CampusMapCanvas extends StatefulWidget {
  final bool showNavigationRoute;
  final CampusBuilding? destinationBuilding;
  final Function(CampusBuilding)? onBuildingTapped;
  final double zoomLevel;
  final bool is3DMode;
  final bool? isDarkMode;

  const CampusMapCanvas({
    super.key,
    this.showNavigationRoute = true,
    this.destinationBuilding,
    this.onBuildingTapped,
    this.zoomLevel = 1.0,
    this.is3DMode = true,
    this.isDarkMode,
  });

  @override
  State<CampusMapCanvas> createState() => CampusMapCanvasState();
}

class CampusMapCanvasState extends State<CampusMapCanvas>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final TransformationController _transformController = TransformationController();
  final LocationService _locationService = LocationService();

  // DDU Campus Canvas World Dimensions
  static const double worldWidth = 900.0;
  static const double worldHeight = 1100.0;

  // Real geographic bounds for DDU OpenStreetMap
  static const double minLat = 9.6150;
  static const double maxLat = 9.6265;
  static const double minLon = 41.8365;
  static const double maxLon = 41.8470;

  static Offset geoToCanvas(LatLng pt, double w, double h) {
    final x = ((pt.longitude - minLon) / (maxLon - minLon)).clamp(0.0, 1.0) * w;
    final y = (1.0 - ((pt.latitude - minLat) / (maxLat - minLat))).clamp(0.0, 1.0) * h;
    return Offset(x, y);
  }

  // Real User GPS Location projected to campus canvas
  Offset get userRelativePos {
    final loc = _locationService.currentLocation;
    final x = ((loc.longitude - minLon) / (maxLon - minLon)).clamp(0.0, 1.0);
    final y = (1.0 - ((loc.latitude - minLat) / (maxLat - minLat))).clamp(0.0, 1.0);
    return Offset(x, y);
  }

  bool _hasInitialFramed = false;
  Size _lastViewportSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _locationService.addListener(_onLocationChanged);
  }

  void _onLocationChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _locationService.removeListener(_onLocationChanged);
    _pulseController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CampusMapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.destinationBuilding?.id != oldWidget.destinationBuilding?.id &&
        widget.destinationBuilding != null &&
        _lastViewportSize != Size.zero) {
      focusOnBuilding(widget.destinationBuilding!, _lastViewportSize);
    }
  }

  void _frameCampusOverview(Size viewport) {
    if (viewport.width <= 0 || viewport.height <= 0) return;
    _lastViewportSize = viewport;

    final targetPos = widget.destinationBuilding?.mapPosition ?? const Offset(0.55, 0.32);
    // Center point between user and target destination
    final targetWorldX = targetPos.dx * worldWidth;
    final targetWorldY = targetPos.dy * worldHeight;
    final userWorldX = userRelativePos.dx * worldWidth;
    final userWorldY = userRelativePos.dy * worldHeight;

    final midX = (targetWorldX + userWorldX) / 2;
    final midY = (targetWorldY + userWorldY) / 2;

    // Compute scale to show campus context gracefully
    final scale = (viewport.width / (worldWidth * 0.72)).clamp(0.75, 1.25);
    final tx = (viewport.width / 2) - midX * scale;
    final ty = (viewport.height / 2) - midY * scale - 20;

    _transformController.value = Matrix4.identity()
      ..translate(tx, ty)
      ..scale(scale);
    _hasInitialFramed = true;
  }

  void focusOnBuilding(CampusBuilding building, Size viewport) {
    if (viewport.width <= 0 || viewport.height <= 0) return;
    final bx = building.mapPosition.dx * worldWidth;
    final by = building.mapPosition.dy * worldHeight;
    final userX = userRelativePos.dx * worldWidth;
    final userY = userRelativePos.dy * worldHeight;

    final midX = (bx + userX) / 2;
    final midY = (by + userY) / 2;

    final scale = (viewport.width / (worldWidth * 0.70)).clamp(0.85, 1.35);
    final tx = (viewport.width / 2) - midX * scale;
    final ty = (viewport.height / 2) - midY * scale - 25;

    _transformController.value = Matrix4.identity()
      ..translate(tx, ty)
      ..scale(scale);
  }

  void recenterToUser() {
    if (_lastViewportSize != Size.zero) {
      final userX = userRelativePos.dx * worldWidth;
      final userY = userRelativePos.dy * worldHeight;
      const scale = 1.1;
      final tx = (_lastViewportSize.width / 2) - userX * scale;
      final ty = (_lastViewportSize.height / 2) - userY * scale;
      _transformController.value = Matrix4.identity()
        ..translate(tx, ty)
        ..scale(scale);
    }
  }

  void zoomIn() {
    final currentMatrix = _transformController.value;
    final currentScale = currentMatrix.getMaxScaleOnAxis();
    if (currentScale < 2.5) {
      _transformController.value = currentMatrix.clone()..scale(1.25);
    }
  }

  void zoomOut() {
    final currentMatrix = _transformController.value;
    final currentScale = currentMatrix.getMaxScaleOnAxis();
    if (currentScale > 0.6) {
      _transformController.value = currentMatrix.clone()..scale(0.8);
    }
  }

  @override
  Widget build(BuildContext context) {
    final buildings = CampusDataService().allBuildings;
    final isDark = widget.isDarkMode ?? CampusDataService().isDarkMode;
    final destination = widget.destinationBuilding ??
        CampusDataService().findBuildingById('ddu-lib-01');

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        if (!_hasInitialFramed || _lastViewportSize != viewport) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _frameCampusOverview(viewport);
            }
          });
        }

        return Container(
          color: isDark ? const Color(0xFF0B132B) : const Color(0xFFE2E8F0),
          child: ClipRect(
            child: InteractiveViewer(
              transformationController: _transformController,
              boundaryMargin: const EdgeInsets.all(60),
              minScale: 0.55,
              maxScale: 2.8,
              constrained: false,
              child: SizedBox(
                width: worldWidth,
                height: worldHeight,
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return GestureDetector(
                      onTapUp: (details) {
                        final tapPos = details.localPosition;
                        for (final building in buildings) {
                          final bPos = Offset(
                            building.mapPosition.dx * worldWidth,
                            building.mapPosition.dy * worldHeight,
                          );
                          if ((tapPos - bPos).distance < 48) {
                            widget.onBuildingTapped?.call(building);
                            focusOnBuilding(building, viewport);
                            break;
                          }
                        }
                      },
                      child: CustomPaint(
                        size: const Size(worldWidth, worldHeight),
                        painter: _CampusMapPainter(
                          pulseValue: _pulseController.value,
                          showRoute: widget.showNavigationRoute,
                          destination: destination,
                          buildings: buildings,
                          userPos: userRelativePos,
                          is3D: widget.is3DMode,
                          isDarkMode: isDark,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CampusMapPainter extends CustomPainter {
  final double pulseValue;
  final bool showRoute;
  final CampusBuilding? destination;
  final List<CampusBuilding> buildings;
  final Offset userPos;
  final bool is3D;
  final bool isDarkMode;

  _CampusMapPainter({
    required this.pulseValue,
    required this.showRoute,
    required this.destination,
    required this.buildings,
    required this.userPos,
    required this.is3D,
    this.isDarkMode = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Campus Perimeter Grounds (Exact OpenStreetMap Way 405068669)
    _drawOsmCampusBoundary(canvas, w, h);

    // 2. Real Building Footprints from OpenStreetMap
    _drawOsmBuildingFootprints(canvas, w, h);

    // 3. Official Gate Connectors & Main Pathways
    _drawOsmMainPaths(canvas, w, h);

    // 4. Navigation Route Polyline (Leading from User directly to Destination)
    if (showRoute) {
      _drawNavigationRoute(canvas, w, h);
    }

    // 5. Architectural Building Blocks (Natural School Building Symbol & Gate Symbol)
    for (final b in buildings) {
      final bx = b.mapPosition.dx * w;
      final by = b.mapPosition.dy * h;
      final isDest = destination?.id == b.id;

      _drawBuilding(
        canvas: canvas,
        center: Offset(bx, by),
        building: b,
        isTarget: isDest,
        is3D: is3D,
      );
    }

    // 6. User Location Beacon & Heading Indicator
    _drawUserLocation(canvas, w, h);
  }

  void _drawOsmCampusBoundary(Canvas canvas, double w, double h) {
    if (DduOsmData.campusBoundary.isEmpty) return;

    final boundaryPath = Path();
    for (int i = 0; i < DduOsmData.campusBoundary.length; i++) {
      final pt = CampusMapCanvasState.geoToCanvas(DduOsmData.campusBoundary[i], w, h);
      if (i == 0) {
        boundaryPath.moveTo(pt.dx, pt.dy);
      } else {
        boundaryPath.lineTo(pt.dx, pt.dy);
      }
    }
    boundaryPath.close();

    // Natural Lawn Fill
    final groundsPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF064E3B).withOpacity(0.35) : const Color(0xFFDCFCE7).withOpacity(0.70)
      ..style = PaintingStyle.fill;
    canvas.drawPath(boundaryPath, groundsPaint);

    // Campus Boundary Fence Line
    final fencePaint = Paint()
      ..color = isDarkMode ? const Color(0xFF047857) : const Color(0xFF059669)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawPath(boundaryPath, fencePaint);
  }

  void _drawOsmBuildingFootprints(Canvas canvas, double w, double h) {
    for (final entry in DduOsmData.buildingFootprints.entries) {
      final pts = entry.value;
      if (pts.length < 3) continue;

      final fpPath = Path();
      for (int i = 0; i < pts.length; i++) {
        final pt = CampusMapCanvasState.geoToCanvas(pts[i], w, h);
        if (i == 0) {
          fpPath.moveTo(pt.dx, pt.dy);
        } else {
          fpPath.lineTo(pt.dx, pt.dy);
        }
      }
      fpPath.close();

      final isTarget = destination?.id == entry.key;
      final fpFill = Paint()
        ..color = isTarget
            ? (isDarkMode ? const Color(0xFF0284C7).withOpacity(0.35) : const Color(0xFF0284C7).withOpacity(0.20))
            : (isDarkMode ? const Color(0xFF334155).withOpacity(0.30) : const Color(0xFFE2D9C8).withOpacity(0.40))
        ..style = PaintingStyle.fill;
      canvas.drawPath(fpPath, fpFill);

      final fpStroke = Paint()
        ..color = isTarget
            ? const Color(0xFF0284C7)
            : (isDarkMode ? const Color(0xFF475569) : const Color(0xFFCBD5E1))
        ..style = PaintingStyle.stroke
        ..strokeWidth = isTarget ? 2.0 : 1.0;
      canvas.drawPath(fpPath, fpStroke);
    }
  }

  void _drawOsmMainPaths(Canvas canvas, double w, double h) {
    final pathPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF334155).withOpacity(0.7) : const Color(0xFFCBD5E1).withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Genuine connectors from official gates to the campus spine
    final wanaPt = CampusMapCanvasState.geoToCanvas(LocationService.dduWanaGate, w, h);
    final toniPt = CampusMapCanvasState.geoToCanvas(LocationService.dduToniGate, w, h);
    final mermessaPt = CampusMapCanvasState.geoToCanvas(LocationService.dduMermessaGate, w, h);
    final centerPt = CampusMapCanvasState.geoToCanvas(LocationService.dduCampusCenter, w, h);
    final libPt = CampusMapCanvasState.geoToCanvas(const LatLng(9.62143, 41.84258), w, h);

    final paths = Path()
      // Wana Gate to Central Campus & Library
      ..moveTo(wanaPt.dx, wanaPt.dy)
      ..lineTo(centerPt.dx - 40, centerPt.dy + 20)
      ..lineTo(centerPt.dx, centerPt.dy)
      ..lineTo(libPt.dx, libPt.dy)
      // Toni Gate to Academic Core
      ..moveTo(toniPt.dx, toniPt.dy)
      ..lineTo(centerPt.dx - 30, centerPt.dy - 30)
      ..lineTo(centerPt.dx, centerPt.dy)
      // Mermessa Gate to Central Campus
      ..moveTo(mermessaPt.dx, mermessaPt.dy)
      ..lineTo(centerPt.dx - 20, centerPt.dy + 60)
      ..lineTo(centerPt.dx, centerPt.dy);

    canvas.drawPath(paths, pathPaint);
  }

  void _drawNavigationRoute(Canvas canvas, double w, double h) {
    final destX = (destination?.mapPosition.dx ?? 0.55) * w;
    final destY = (destination?.mapPosition.dy ?? 0.32) * h;
    final userX = userPos.dx * w;
    final userY = userPos.dy * h;

    final routePath = Path()
      ..moveTo(userX, userY)
      ..lineTo(destX, destY);

    // 1. Radiant Glowing Halo (Cyan/Blue)
    final haloPaint = Paint()
      ..color = const Color(0xFF38BDF8).withOpacity(0.40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(routePath, haloPaint);

    // 2. High-Contrast Royal Blue Core Route
    final coreRoutePaint = Paint()
      ..color = const Color(0xFF0284C7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(routePath, coreRoutePaint);

    // 3. Center Directional Walking Strip (White)
    final centerDashPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(routePath, centerDashPaint);
  }

  void _drawBuilding({
    required Canvas canvas,
    required Offset center,
    required CampusBuilding building,
    required bool isTarget,
    required bool is3D,
  }) {
    // Proportional dimensions giving generous space between buildings like in OSM
    final width = isTarget ? 46.0 : 36.0;
    final height = isTarget ? 30.0 : 22.0;
    final depth = is3D ? (isTarget ? 4.5 : 2.8) : 0.0;
    final rradius = Radius.circular(isTarget ? 6.0 : 5.0);

    final rect = Rect.fromCenter(center: center, width: width, height: height);

    // 1. Ambient Drop Shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.shift(Offset(1.5, depth + 2.5)),
        rradius,
      ),
      Paint()..color = const Color(0x1F0F172A),
    );

    // 2. 3D Side Elevation Extrusion
    if (is3D) {
      final sidePaint = Paint()
        ..color = isTarget
            ? const Color(0xFF0284C7)
            : (isDarkMode ? const Color(0xFF1E293B) : const Color(0xFF94A3B8));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.shift(Offset(0, depth)),
          rradius,
        ),
        sidePaint,
      );
    }

    // 3. Top Roof Surface Slab
    final roofPaint = Paint()
      ..color = isTarget
          ? const Color(0xFF1D4ED8)
          : (isDarkMode ? const Color(0xFF1E293B) : Colors.white);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, rradius),
      roofPaint,
    );

    // 4. Highlighting Border
    final borderPaint = Paint()
      ..color = isTarget
          ? const Color(0xFF10B981) // Vibrant Emerald Destination Border
          : building.categoryColor.withOpacity(isDarkMode ? 0.8 : 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isTarget ? 2.5 : 1.2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, rradius),
      borderPaint,
    );

    // 5. Natural Building Design Symbol or Gate Symbol
    if (building.category == BuildingCategory.gates) {
      final iconColor = isTarget ? Colors.white : building.categoryColor;
      final iconPainter = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(Icons.door_sliding_rounded.codePoint),
          style: TextStyle(
            fontSize: isTarget ? 15 : 12,
            fontFamily: Icons.door_sliding_rounded.fontFamily,
            package: Icons.door_sliding_rounded.fontPackage,
            color: iconColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      iconPainter.paint(
        canvas,
        center - Offset(iconPainter.width / 2, iconPainter.height / 2 + 4),
      );
    } else {
      final symbolSize = isTarget ? 15.0 : 12.0;
      final symbolRect = Rect.fromCenter(
        center: center - const Offset(0, 4),
        width: symbolSize,
        height: symbolSize,
      );
      SchoolBuildingSymbol.paintOnCanvas(
        canvas,
        symbolRect,
        color: isTarget ? Colors.white : building.categoryColor,
        roofColor: isTarget ? const Color(0xFF67E8F9) : building.categoryColor,
        isTarget: isTarget,
      );
    }

    // 6. Building Code Label (e.g. LIB-01, TECH-A)
    final labelColor = isTarget
        ? Colors.white
        : (isDarkMode ? const Color(0xFFF8FAFC) : const Color(0xFF1E293B));
    final labelPainter = TextPainter(
      text: TextSpan(
        text: building.code,
        style: TextStyle(
          fontSize: isTarget ? 8.5 : 7.0,
          fontWeight: FontWeight.bold,
          color: labelColor,
          letterSpacing: 0.1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    labelPainter.paint(
      canvas,
      center - Offset(labelPainter.width / 2, -3),
    );

    // 7. Destination Floating Beacon Flag
    if (isTarget) {
      final pinY = center.dy - height / 2 - 20;
      final pinCenter = Offset(center.dx, pinY);

      // Radar pulse ring on pin
      final bounce = math.sin(pulseValue * math.pi * 2) * 3;
      final beaconCenter = pinCenter.translate(0, bounce);

      // Floating Flag Badge
      final flagWidth = 110.0;
      final flagHeight = 24.0;
      final flagRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: beaconCenter.translate(0, -12),
          width: flagWidth,
          height: flagHeight,
        ),
        const Radius.circular(12),
      );

      // Shadow
      canvas.drawRRect(
        flagRect.shift(const Offset(0, 3)),
        Paint()..color = const Color(0x35000000),
      );
      // Background (Emerald)
      canvas.drawRRect(
        flagRect,
        Paint()..color = const Color(0xFF059669),
      );
      // Border (White)
      canvas.drawRRect(
        flagRect,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      // Destination Text
      final flagText = TextPainter(
        text: TextSpan(
          text: '🎯 ${building.code}',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      flagText.paint(
        canvas,
        beaconCenter.translate(-flagText.width / 2, -21),
      );

      // Arrow pin tip pointing down to roof
      final pinTip = Path()
        ..moveTo(beaconCenter.dx - 6, beaconCenter.dy)
        ..lineTo(beaconCenter.dx + 6, beaconCenter.dy)
        ..lineTo(beaconCenter.dx, beaconCenter.dy + 8)
        ..close();
      canvas.drawPath(pinTip, Paint()..color = const Color(0xFF059669));
    }
  }

  void _drawUserLocation(Canvas canvas, double w, double h) {
    final userPixel = Offset(userPos.dx * w, userPos.dy * h);
    final isOut = LocationService().isOutOfService;
    final themeColor = isOut ? const Color(0xFFEF4444) : const Color(0xFF0284C7);

    // 1. Radar Pulse Waves
    final maxRadius = 38.0;
    final currentRadius = 14.0 + (maxRadius - 14.0) * pulseValue;
    final pulseOpacity = (1.0 - pulseValue).clamp(0.0, 1.0);

    canvas.drawCircle(
      userPixel,
      currentRadius,
      Paint()
        ..color = themeColor.withOpacity(pulseOpacity * 0.40)
        ..style = PaintingStyle.fill,
    );

    // 2. Directional Heading Cone
    final headingPath = Path();
    const headingAngle = -math.pi / 3.4;
    const coneSpread = math.pi / 3.5;
    const coneLength = 54.0;

    headingPath.moveTo(userPixel.dx, userPixel.dy);
    headingPath.arcTo(
      Rect.fromCircle(center: userPixel, radius: coneLength),
      headingAngle - coneSpread / 2,
      coneSpread,
      false,
    );
    headingPath.close();

    canvas.drawPath(
      headingPath,
      Paint()
        ..shader = RadialGradient(
          colors: [
            themeColor.withOpacity(0.45),
            themeColor.withOpacity(0.0),
          ],
        ).createShader(Rect.fromCircle(center: userPixel, radius: coneLength)),
    );

    // 3. User Core Dot (White border + Status center)
    canvas.drawCircle(
      userPixel,
      10,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      userPixel,
      7,
      Paint()..color = themeColor,
    );

    // 4. Status Pill Badge (Reacts to In-Campus vs Out of Service)
    final badgeWidth = isOut ? 104.0 : 86.0;
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: userPixel.translate(0, 22),
        width: badgeWidth,
        height: 18,
      ),
      const Radius.circular(9),
    );
    canvas.drawRRect(badgeRect, Paint()..color = themeColor);
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final statusText = isOut ? '⚠️ Out of Service' : '📍 You are here';
    final youText = TextPainter(
      text: TextSpan(
        text: statusText,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    youText.paint(
      canvas,
      userPixel.translate(-youText.width / 2, 14),
    );
  }

  @override
  bool shouldRepaint(covariant _CampusMapPainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue ||
        oldDelegate.showRoute != showRoute ||
        oldDelegate.destination?.id != destination?.id ||
        oldDelegate.is3D != is3D ||
        oldDelegate.isDarkMode != isDarkMode;
  }
}
