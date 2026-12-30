import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/paint_color.dart';

/// Paints a simple illustrated interior with the chosen wall colour applied.
class RoomPainter extends CustomPainter {
  RoomPainter({
    required this.room,
    required this.wallColor,
    required this.lighting,
    required this.showTrim,
    this.compact = false,
  });

  final RoomKind room;
  final PaintColor wallColor;
  final Lighting lighting;
  final bool showTrim;
  final bool compact;

  static const _cream = Color(0xFFF8F5EF);
  static const _trim = Color(0xFFEFEAE1);
  static const _shadow = Color(0x2B1E1A16);
  static const _ink = Color(0xFF4A4641);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final top = h * 0.10;
    final floorY = h * 0.68;

    final wall = _litWall(wallColor.color);

    // Ceiling
    _fill(canvas, Rect.fromLTWH(0, 0, w, top), _lit(_cream));

    // Back wall with a soft vertical gradient for depth
    final wallPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _lighten(wall, 0.05),
          wall,
          _darken(wall, 0.06),
        ],
      ).createShader(Rect.fromLTWH(0, top, w, floorY - top));
    canvas.drawRect(Rect.fromLTWH(0, top, w, floorY - top), wallPaint);

    // Window light wash on the wall
    final glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.78, -0.15),
        radius: 0.85,
        colors: [
          lighting == Lighting.night
              ? const Color(0x1A8FB4D8)
              : const Color(0x36FFF4DE),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, top, w, floorY - top));
    canvas.drawRect(Rect.fromLTWH(0, top, w, floorY - top), glow);

    if (showTrim && !compact) _drawMoulding(canvas, w, h, floorY);

    // Crown moulding + baseboard
    _fill(canvas, Rect.fromLTWH(0, top - h * 0.015, w, h * 0.018), _trim);
    _fill(canvas, Rect.fromLTWH(0, floorY - h * 0.024, w, h * 0.028), _trim);
    _fill(canvas, Rect.fromLTWH(0, floorY - h * 0.004, w, h * 0.006),
        _darken(_trim, 0.12));

    // Floor
    _drawFloor(canvas, w, h, floorY);

    // Wall decor & window
    if (!compact) _drawArtwork(canvas, w, h);
    _drawWindow(canvas, w, h);

    // Room-specific furniture
    switch (room.id) {
      case 'bedroom':
        _drawBedroom(canvas, w, h, floorY);
        break;
      case 'kitchen':
        _drawKitchen(canvas, w, h, floorY);
        break;
      case 'office':
        _drawOffice(canvas, w, h, floorY);
        break;
      case 'kids':
        _drawKids(canvas, w, h, floorY);
        break;
      case 'hallway':
        _drawHallway(canvas, w, h, floorY);
        break;
      default:
        _drawLiving(canvas, w, h, floorY);
    }

    // Ambient light tint
    if (lighting == Lighting.evening) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0x1FDF9A4A),
      );
      _drawLampGlow(canvas, w, h);
    } else if (lighting == Lighting.night) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0x521A2746),
      );
      _drawLampGlow(canvas, w, h);
    }
  }

  Color _litWall(Color base) => switch (lighting) {
        Lighting.day => base,
        Lighting.evening => Color.lerp(base, const Color(0xFFE8A765), 0.16)!,
        Lighting.night => Color.lerp(base, const Color(0xFF20304E), 0.32)!,
      };

  Color _lit(Color base) => switch (lighting) {
        Lighting.day => base,
        Lighting.evening => Color.lerp(base, const Color(0xFFF2C48C), 0.12)!,
        Lighting.night => Color.lerp(base, const Color(0xFF3A4A6B), 0.30)!,
      };

  void _drawMoulding(Canvas canvas, double w, double h, double floorY) {
    final line = Paint()
      ..color = _lit(_trim)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, w * 0.004);
    final inset = w * 0.055;
    final panelTop = h * 0.14;
    final panelBottom = floorY - h * 0.055;
    final panelH = (panelBottom - panelTop) / 2 - h * 0.025;
    for (var row = 0; row < 2; row++) {
      final y = panelTop + row * (panelH + h * 0.05);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(inset, y, w * 0.47, panelH),
          Radius.circular(w * 0.008),
        ),
        line,
      );
    }
  }

  void _drawFloor(Canvas canvas, double w, double h, double floorY) {
    final floor = _lit(room.floorColor);
    _fill(canvas, Rect.fromLTWH(0, floorY, w, h - floorY), floor);

    final plank = Paint()
      ..color = _darken(floor, 0.14)
      ..strokeWidth = math.max(0.7, w * 0.0018);
    final spacing = math.max(8.0, (h - floorY) / 5);
    for (var y = floorY + spacing; y < h; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(w, y), plank);
    }
    // Subtle perspective seams
    for (var i = 1; i < 5; i++) {
      final x = w * i / 5;
      canvas.drawLine(
        Offset(x, floorY + spacing),
        Offset(x + (x - w / 2) * 0.15, h),
        plank,
      );
    }
    // Floor-to-wall shadow
    _fill(canvas, Rect.fromLTWH(0, floorY, w, h * 0.015), const Color(0x1A000000));
  }

  void _drawWindow(Canvas canvas, double w, double h) {
    final left = w * 0.65;
    final top = h * 0.19;
    final right = w * 0.91;
    final bottom = h * 0.51;
    final frame = _lit(_cream);

    _fill(canvas, Rect.fromLTWH(left - w * 0.012, top - h * 0.012,
        right - left + w * 0.024, bottom - top + h * 0.024), frame);

    final skyColors = switch (lighting) {
      Lighting.day => [const Color(0xFFB7D9F0), const Color(0xFFE9F4FB)],
      Lighting.evening => [const Color(0xFFE8A06F), const Color(0xFFF6D2A4)],
      Lighting.night => [const Color(0xFF1C2D4E), const Color(0xFF3A5175)],
    };
    final glass = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: skyColors,
      ).createShader(Rect.fromLTWH(left, top, right - left, bottom - top));
    canvas.drawRect(Rect.fromLTWH(left, top, right - left, bottom - top), glass);

    if (lighting == Lighting.night && !compact) {
      canvas.drawCircle(
        Offset(right - w * 0.055, top + h * 0.055),
        w * 0.018,
        Paint()..color = const Color(0xFFF7EAC5),
      );
    }

    // Mullions
    _fill(canvas,
        Rect.fromLTWH((left + right) / 2 - w * 0.005, top, w * 0.01, bottom - top),
        frame);
    _fill(canvas,
        Rect.fromLTWH(left, (top + bottom) / 2 - h * 0.006, right - left, h * 0.012),
        frame);

    // Sill
    _fill(canvas,
        Rect.fromLTWH(left - w * 0.025, bottom,
            right - left + w * 0.05, h * 0.018),
        frame);
    _fill(canvas,
        Rect.fromLTWH(left - w * 0.025, bottom + h * 0.015,
            right - left + w * 0.05, h * 0.006),
        _darken(frame, 0.15));
  }

  void _drawArtwork(Canvas canvas, double w, double h) {
    final left = w * 0.13;
    final top = h * 0.22;
    final width = w * 0.23;
    final height = h * 0.22;
    final frame = _lit(const Color(0xFF9A7B5E));

    _fill(canvas,
        Rect.fromLTWH(left - w * 0.008, top - h * 0.012,
            width + w * 0.016, height + h * 0.024),
        frame);
    _fill(canvas, Rect.fromLTWH(left, top, width, height), _lit(_cream));

    final art = Paint()..color = room.accentColor;
    canvas.drawCircle(
      Offset(left + width * 0.38, top + height * 0.44),
      math.min(width, height) * 0.22,
      art,
    );
    final art2 = Paint()..color = _darken(room.accentColor, 0.28);
    canvas.drawRect(
      Rect.fromLTWH(
        left + width * 0.48,
        top + height * 0.42,
        width * 0.34,
        height * 0.40,
      ),
      art2,
    );
  }

  void _drawLiving(Canvas canvas, double w, double h, double floorY) {
    // Rug
    _roundRect(canvas, Rect.fromLTWH(w * 0.05, floorY + h * 0.06,
        w * 0.67, h * 0.20), _lit(const Color(0xFFE7DDD0)), w * 0.02);

    // Sofa shadow
    _roundRect(canvas, Rect.fromLTWH(w * 0.09, h * 0.83,
        w * 0.52, h * 0.035), _shadow, w * 0.01);

    // Sofa body
    final sofa = _lit(room.furnitureColor);
    _roundRect(canvas, Rect.fromLTWH(w * 0.08, h * 0.62,
        w * 0.54, h * 0.21), _darken(sofa, 0.06), w * 0.025);
    // Backrest
    _roundRect(canvas, Rect.fromLTWH(w * 0.10, h * 0.55,
        w * 0.50, h * 0.13), sofa, w * 0.03);
    // Seat cushions
    _roundRect(canvas, Rect.fromLTWH(w * 0.11, h * 0.68,
        w * 0.23, h * 0.10), _lighten(sofa, 0.06), w * 0.015);
    _roundRect(canvas, Rect.fromLTWH(w * 0.35, h * 0.68,
        w * 0.23, h * 0.10), _lighten(sofa, 0.06), w * 0.015);
    // Accent cushions
    _roundRect(canvas, Rect.fromLTWH(w * 0.13, h * 0.59,
        w * 0.09, h * 0.10), room.accentColor, w * 0.012);
    _roundRect(canvas, Rect.fromLTWH(w * 0.44, h * 0.59,
        w * 0.09, h * 0.10), _darken(room.accentColor, 0.18), w * 0.012);
    // Feet
    _fill(canvas, Rect.fromLTWH(w * 0.12, h * 0.825, w * 0.02, h * 0.025),
        _lit(const Color(0xFF6E5642)));
    _fill(canvas, Rect.fromLTWH(w * 0.56, h * 0.825, w * 0.02, h * 0.025),
        _lit(const Color(0xFF6E5642)));

    // Floor lamp
    _fill(canvas, Rect.fromLTWH(w * 0.64, h * 0.55, w * 0.008, h * 0.30),
        _lit(_ink));
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.605, h * 0.55)
        ..lineTo(w * 0.685, h * 0.55)
        ..lineTo(w * 0.668, h * 0.47)
        ..lineTo(w * 0.622, h * 0.47)
        ..close(),
      Paint()..color = _lit(const Color(0xFFF0D7AE)),
    );
  }

  void _drawBedroom(Canvas canvas, double w, double h, double floorY) {
    // Rug
    _roundRect(canvas, Rect.fromLTWH(w * 0.04, floorY + h * 0.08,
        w * 0.78, h * 0.18), _lit(const Color(0xFFE5DCD0)), w * 0.02);

    // Headboard
    _roundRect(canvas, Rect.fromLTWH(w * 0.11, h * 0.48,
        w * 0.50, h * 0.20), _lit(const Color(0xFF9A7B63)), w * 0.025);

    // Bed base & duvet
    _roundRect(canvas, Rect.fromLTWH(w * 0.10, h * 0.63,
        w * 0.53, h * 0.22), _darken(_lit(room.furnitureColor), 0.07), w * 0.015);
    _roundRect(canvas, Rect.fromLTWH(w * 0.11, h * 0.65,
        w * 0.51, h * 0.17), _lit(room.furnitureColor), w * 0.015);
    // Throw
    _fill(canvas, Rect.fromLTWH(w * 0.11, h * 0.76, w * 0.51, h * 0.055),
        room.accentColor);
    // Pillows
    _roundRect(canvas, Rect.fromLTWH(w * 0.14, h * 0.55,
        w * 0.20, h * 0.09), _lit(_cream), w * 0.018);
    _roundRect(canvas, Rect.fromLTWH(w * 0.37, h * 0.55,
        w * 0.20, h * 0.09), _lit(_cream), w * 0.018);
    // Nightstand + lamp
    _fill(canvas, Rect.fromLTWH(w * 0.66, h * 0.68, w * 0.13, h * 0.14),
        _lit(const Color(0xFF8C6D54)));
    _fill(canvas, Rect.fromLTWH(w * 0.70, h * 0.58, w * 0.05, h * 0.10),
        _lit(const Color(0xFFF0D7AE)));
  }

  void _drawKitchen(Canvas canvas, double w, double h, double floorY) {
    // Upper shelf
    _fill(canvas, Rect.fromLTWH(w * 0.08, h * 0.30, w * 0.44, h * 0.018),
        _lit(const Color(0xFF8C6D54)));
    for (var i = 0; i < 4; i++) {
      _fill(canvas,
          Rect.fromLTWH(w * (0.12 + i * 0.09), h * 0.23, w * 0.045, h * 0.07),
          _lit(i.isEven ? room.accentColor : const Color(0xFFE6DAC6)));
    }
    // Countertop & cabinets
    _fill(canvas, Rect.fromLTWH(w * 0.04, h * 0.60, w * 0.62, h * 0.025),
        _lit(const Color(0xFFEFEAE1)));
    _fill(canvas, Rect.fromLTWH(w * 0.05, h * 0.625, w * 0.60, h * 0.21),
        _lit(room.furnitureColor));
    for (var i = 0; i < 3; i++) {
      final x = w * (0.06 + i * 0.195);
      _fill(canvas, Rect.fromLTWH(x, h * 0.64, w * 0.175, h * 0.18),
          _lighten(_lit(room.furnitureColor), 0.04));
      _fill(canvas, Rect.fromLTWH(x + w * 0.14, h * 0.70, w * 0.012, h * 0.025),
          _lit(const Color(0xFF8C6D54)));
    }
    // Pendant lamp
    _fill(canvas, Rect.fromLTWH(w * 0.37, h * 0.10, w * 0.005, h * 0.15),
        _lit(_ink));
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.32, h * 0.30)
        ..lineTo(w * 0.425, h * 0.30)
        ..lineTo(w * 0.40, h * 0.25)
        ..lineTo(w * 0.345, h * 0.25)
        ..close(),
      Paint()..color = room.accentColor,
    );
  }

  void _drawOffice(Canvas canvas, double w, double h, double floorY) {
    // Wall shelf
    _fill(canvas, Rect.fromLTWH(w * 0.10, h * 0.30, w * 0.34, h * 0.016),
        _lit(room.furnitureColor));
    for (var i = 0; i < 5; i++) {
      _fill(canvas,
          Rect.fromLTWH(w * (0.12 + i * 0.055), h * 0.23,
              w * 0.04, h * 0.07),
          _lit(i % 2 == 0 ? room.accentColor : const Color(0xFF8AA79A)));
    }
    // Desk top & legs
    _fill(canvas, Rect.fromLTWH(w * 0.08, h * 0.63, w * 0.56, h * 0.025),
        _lit(room.furnitureColor));
    _fill(canvas, Rect.fromLTWH(w * 0.10, h * 0.655, w * 0.025, h * 0.18),
        _lit(room.furnitureColor));
    _fill(canvas, Rect.fromLTWH(w * 0.59, h * 0.655, w * 0.025, h * 0.18),
        _lit(room.furnitureColor));
    // Monitor
    _roundRect(canvas, Rect.fromLTWH(w * 0.26, h * 0.45,
        w * 0.22, h * 0.16), _lit(_ink), w * 0.01);
    _fill(canvas, Rect.fromLTWH(w * 0.27, h * 0.46, w * 0.20, h * 0.13),
        _lit(const Color(0xFFDCE7E6)));
    _fill(canvas, Rect.fromLTWH(w * 0.355, h * 0.61, w * 0.03, h * 0.02),
        _lit(_ink));
    // Chair
    _roundRect(canvas, Rect.fromLTWH(w * 0.32, h * 0.70,
        w * 0.14, h * 0.14), room.accentColor, w * 0.02);
  }

  void _drawKids(Canvas canvas, double w, double h, double floorY) {
    // Bunting across the wall
    final string = Paint()
      ..color = _lit(const Color(0xFF8C6D54))
      ..strokeWidth = math.max(1.0, w * 0.0025);
    canvas.drawLine(Offset(w * 0.05, h * 0.20), Offset(w * 0.60, h * 0.27),
        string);
    final flagColors = [
      room.accentColor,
      const Color(0xFFE4C4B7),
      const Color(0xFF8AA79A),
      const Color(0xFFCAD9E0),
    ];
    for (var i = 0; i < 5; i++) {
      final x = w * (0.08 + i * 0.105);
      final y = h * (0.21 + i * 0.014);
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..lineTo(x + w * 0.07, y + h * 0.008)
          ..lineTo(x + w * 0.035, y + h * 0.075)
          ..close(),
        Paint()..color = _lit(flagColors[i % flagColors.length]),
      );
    }
    // Low bed
    _roundRect(canvas, Rect.fromLTWH(w * 0.09, h * 0.64,
        w * 0.48, h * 0.18), _lit(room.furnitureColor), w * 0.02);
    _roundRect(canvas, Rect.fromLTWH(w * 0.11, h * 0.60,
        w * 0.16, h * 0.08), room.accentColor, w * 0.015);
    _fill(canvas, Rect.fromLTWH(w * 0.11, h * 0.74, w * 0.44, h * 0.06),
        const Color(0xFFB9C7B5));
    // Toy blocks
    _fill(canvas, Rect.fromLTWH(w * 0.64, h * 0.76, w * 0.055, h * 0.07),
        room.accentColor);
    _fill(canvas, Rect.fromLTWH(w * 0.71, h * 0.78, w * 0.055, h * 0.05),
        const Color(0xFF8AA79A));
  }

  void _drawHallway(Canvas canvas, double w, double h, double floorY) {
    // Runner rug
    _roundRect(canvas, Rect.fromLTWH(w * 0.34, floorY + h * 0.03,
        w * 0.32, h * 0.28), _lit(const Color(0xFFE4C4B7)), w * 0.015);
    // Mirror
    _roundRect(canvas, Rect.fromLTWH(w * 0.13, h * 0.23,
        w * 0.24, h * 0.27), _lit(const Color(0xFF8C6D54)), w * 0.12);
    _roundRect(canvas, Rect.fromLTWH(w * 0.15, h * 0.25,
        w * 0.20, h * 0.23), _lit(const Color(0xFFDCE7E6)), w * 0.10);
    // Console table
    _fill(canvas, Rect.fromLTWH(w * 0.10, h * 0.63, w * 0.42, h * 0.022),
        _lit(room.furnitureColor));
    _fill(canvas, Rect.fromLTWH(w * 0.13, h * 0.652, w * 0.02, h * 0.16),
        _lit(room.furnitureColor));
    _fill(canvas, Rect.fromLTWH(w * 0.47, h * 0.652, w * 0.02, h * 0.16),
        _lit(room.furnitureColor));
    // Vase
    _roundRect(canvas, Rect.fromLTWH(w * 0.27, h * 0.56,
        w * 0.055, h * 0.07), room.accentColor, w * 0.012);
  }

  void _drawLampGlow(Canvas canvas, double w, double h) {
    final center = room.id == 'bedroom'
        ? Offset(w * 0.725, h * 0.62)
        : room.id == 'living'
            ? Offset(w * 0.645, h * 0.51)
            : Offset(w * 0.5, h * 0.6);
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0x55FFD88A),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: w * 0.38));
    canvas.drawCircle(center, w * 0.38, glow);
  }

  void _fill(Canvas canvas, Rect rect, Color color) {
    canvas.drawRect(rect, Paint()..color = color);
  }

  void _roundRect(Canvas canvas, Rect rect, Color color, double radius) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()..color = color,
    );
  }

  Color _lighten(Color color, double amount) =>
      Color.lerp(color, Colors.white, amount)!;

  Color _darken(Color color, double amount) =>
      Color.lerp(color, Colors.black, amount)!;

  @override
  bool shouldRepaint(covariant RoomPainter old) =>
      old.room != room ||
      old.wallColor != wallColor ||
      old.lighting != lighting ||
      old.showTrim != showTrim ||
      old.compact != compact;
}

/// Rounded card showing the room preview.
class RoomPreview extends StatelessWidget {
  const RoomPreview({
    super.key,
    required this.room,
    required this.color,
    required this.lighting,
    required this.showTrim,
    this.height = 240,
    this.compact = false,
  });

  final RoomKind room;
  final PaintColor color;
  final Lighting lighting;
  final bool showTrim;
  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: CustomPaint(
          painter: RoomPainter(
            room: room,
            wallColor: color,
            lighting: lighting,
            showTrim: showTrim,
            compact: compact,
          ),
        ),
      ),
    );
  }
}
