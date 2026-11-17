import 'package:flutter/material.dart';

/// A Natural Campus Building Design symbol.
/// Renders a natural, contemporary university building surrounded by campus greenery:
/// - Warm, natural gabled roof with overhang eaves
/// - Clean educational facade with soft rounded corners
/// - Natural central bell cupola / skylight dormer
/// - Multi-pane classroom windows with natural daylight
/// - Welcoming central entrance portal
/// - Natural campus lawn plinth & organic green tree / foliage accent
class SchoolBuildingSymbol extends StatelessWidget {
  final double size;
  final Color? color;
  final Color? roofColor;
  final Color? pillarColor;
  final bool showBadge;
  final Color? badgeColor;

  const SchoolBuildingSymbol({
    super.key,
    this.size = 24.0,
    this.color,
    this.roofColor,
    this.pillarColor,
    this.showBadge = false,
    this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).primaryColor;
    final widgetSize = Size(size, size);

    Widget symbol = CustomPaint(
      size: widgetSize,
      painter: SchoolBuildingPainter(
        color: effectiveColor,
        roofColor: roofColor ?? effectiveColor,
        pillarColor: pillarColor ?? effectiveColor.withOpacity(0.9),
      ),
    );

    if (showBadge) {
      return Container(
        width: size * 1.45,
        height: size * 1.45,
        decoration: BoxDecoration(
          color: badgeColor ?? Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: symbol,
      );
    }

    return symbol;
  }

  /// Direct canvas painter helper to draw a natural building symbol on any Canvas
  static void paintOnCanvas(
    Canvas canvas,
    Rect rect, {
    required Color color,
    Color? roofColor,
    Color? pillarColor,
    bool isTarget = false,
  }) {
    final painter = SchoolBuildingPainter(
      color: color,
      roofColor: roofColor ?? color,
      pillarColor: pillarColor ?? color.withOpacity(0.85),
      isTarget: isTarget,
    );
    canvas.save();
    canvas.translate(rect.left, rect.top);
    painter.paint(canvas, rect.size);
    canvas.restore();
  }
}

class SchoolBuildingPainter extends CustomPainter {
  final Color color;
  final Color roofColor;
  final Color pillarColor;
  final bool isTarget;

  SchoolBuildingPainter({
    required this.color,
    required this.roofColor,
    required this.pillarColor,
    this.isTarget = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Natural Ground / Lawn Base
    final groundPaint = Paint()
      ..color = isTarget
          ? Colors.white.withOpacity(0.85)
          : const Color(0xFF10B981) // Fresh natural green ground
      ..style = PaintingStyle.fill;

    final groundRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.06, h * 0.88, w * 0.88, h * 0.08),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(groundRect, groundPaint);

    // 2. Main Building Body / Facade
    final bodyPaint = Paint()
      ..color = isTarget ? Colors.white.withOpacity(0.92) : color.withOpacity(0.88)
      ..style = PaintingStyle.fill;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.38, w * 0.64, h * 0.50),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(bodyRect, bodyPaint);

    // Subtle facade outline
    final strokePaint = Paint()
      ..color = isTarget ? Colors.white : color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(bodyRect, strokePaint);

    // 3. Central Natural Roof Dormer / Belfry
    final dormerPaint = Paint()
      ..color = isTarget ? Colors.white : roofColor
      ..style = PaintingStyle.fill;

    final dormerRect = Rect.fromLTWH(w * 0.44, h * 0.08, w * 0.12, h * 0.14);
    canvas.drawRect(dormerRect, dormerPaint);

    // Dormer peak
    final dormerPeak = Path()
      ..moveTo(w * 0.41, h * 0.08)
      ..lineTo(w * 0.50, h * 0.02)
      ..lineTo(w * 0.59, h * 0.08)
      ..close();
    canvas.drawPath(dormerPeak, dormerPaint);

    // Dormer clock / circular window
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.14),
      w * 0.035,
      Paint()
        ..color = isTarget ? const Color(0xFF0284C7) : Colors.white.withOpacity(0.9)
        ..style = PaintingStyle.fill,
    );

    // 4. Natural Pitched / Gabled Roof
    final roofPath = Path()
      ..moveTo(w * 0.10, h * 0.40) // Left eave
      ..lineTo(w * 0.50, h * 0.15) // Apex
      ..lineTo(w * 0.90, h * 0.40) // Right eave
      ..close();

    final roofPaint = Paint()
      ..color = isTarget ? Colors.white : roofColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(roofPath, roofPaint);

    // Roof eave trim line
    final roofTrimPaint = Paint()
      ..color = isTarget ? const Color(0xFF67E8F9) : Colors.white.withOpacity(0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(roofPath, roofTrimPaint);

    // 5. Natural Classroom Windows (Divided-pane natural look)
    final winFill = Paint()
      ..color = isTarget ? const Color(0xFF0284C7) : Colors.white.withOpacity(0.92)
      ..style = PaintingStyle.fill;

    final winLine = Paint()
      ..color = isTarget ? Colors.white.withOpacity(0.8) : color.withOpacity(0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Left Window
    final leftWin = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.46, w * 0.14, h * 0.16),
      const Radius.circular(1.5),
    );
    canvas.drawRRect(leftWin, winFill);
    canvas.drawLine(Offset(w * 0.31, h * 0.46), Offset(w * 0.31, h * 0.62), winLine);
    canvas.drawLine(Offset(w * 0.24, h * 0.54), Offset(w * 0.38, h * 0.54), winLine);

    // Right Window
    final rightWin = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.62, h * 0.46, w * 0.14, h * 0.16),
      const Radius.circular(1.5),
    );
    canvas.drawRRect(rightWin, winFill);
    canvas.drawLine(Offset(w * 0.69, h * 0.46), Offset(w * 0.69, h * 0.62), winLine);
    canvas.drawLine(Offset(w * 0.62, h * 0.54), Offset(w * 0.76, h * 0.54), winLine);

    // 6. Natural Welcoming Entrance Door
    final doorWidth = w * 0.18;
    final doorHeight = h * 0.28;
    final doorLeft = (w - doorWidth) / 2;
    final doorTop = h * 0.60;

    final doorRect = Rect.fromLTWH(doorLeft, doorTop, doorWidth, doorHeight);
    final doorPath = Path()
      ..moveTo(doorRect.left, doorRect.bottom)
      ..lineTo(doorRect.left, doorRect.top + doorWidth * 0.4)
      ..quadraticBezierTo(
        w * 0.50,
        doorRect.top - 2,
        doorRect.right,
        doorRect.top + doorWidth * 0.4,
      )
      ..lineTo(doorRect.right, doorRect.bottom)
      ..close();

    final doorPaint = Paint()
      ..color = isTarget ? const Color(0xFF0F172A) : const Color(0xFF78350F) // Warm natural wood
      ..style = PaintingStyle.fill;
    canvas.drawPath(doorPath, doorPaint);

    // Door glass transom / brass handle
    canvas.drawCircle(
      Offset(w * 0.53, doorTop + doorHeight * 0.55),
      w * 0.02,
      Paint()..color = const Color(0xFFFBBF24), // Brass handle
    );

    // 7. Natural Greenery / Campus Foliage Tree Accent (Left & Right corners)
    final foliageGreen = Paint()
      ..color = const Color(0xFF10B981) // Vibrant emerald foliage
      ..style = PaintingStyle.fill;

    // Small leafy bush on left side
    canvas.drawCircle(Offset(w * 0.12, h * 0.85), w * 0.055, foliageGreen);
    canvas.drawCircle(
      Offset(w * 0.10, h * 0.82),
      w * 0.045,
      Paint()..color = const Color(0xFF34D399),
    );

    // Small leafy bush on right side
    canvas.drawCircle(Offset(w * 0.88, h * 0.85), w * 0.055, foliageGreen);
    canvas.drawCircle(
      Offset(w * 0.90, h * 0.82),
      w * 0.045,
      Paint()..color = const Color(0xFF34D399),
    );
  }

  @override
  bool shouldRepaint(covariant SchoolBuildingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.roofColor != roofColor ||
        oldDelegate.pillarColor != pillarColor ||
        oldDelegate.isTarget != isTarget;
  }
}
