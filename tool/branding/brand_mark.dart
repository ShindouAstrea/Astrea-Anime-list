// Dibujo vectorial del ícono de Astrea AnimeList: una lista con una estrella,
// una lupa y destellos sobre un degradado azul. Ver generate_branding_test.dart.
import 'dart:math' as math;
import 'dart:ui';

abstract final class BrandColors {
  static const skyBlue = Color(0xFF3D86FF);
  static const blue = Color(0xFF1F5FD6);
  static const indigo = Color(0xFF3B3FCF);
  static const violet = Color(0xFF6A3BD6);
  static const navy = Color(0xFF0D2B6B);
  static const gold = Color(0xFFFFC233);
  static const lens = Color(0xFFDDF4FF);
  static const muted = Color(0xFFB9C8EC);

  static const darkTop = Color(0xFF0E1F4D);
  static const darkBottom = Color(0xFF261B5C);
}

/// Fondo en degradado azul → índigo → violeta, con un brillo arriba a la
/// izquierda y, si se pide, destellos pequeños repartidos.
void paintBrandBackground(Canvas canvas, Rect rect, {bool dark = false, int sparkles = 0}) {
  final colors = dark
      ? const [BrandColors.darkTop, Color(0xFF15296B), BrandColors.darkBottom]
      : const [BrandColors.skyBlue, BrandColors.blue, BrandColors.indigo, BrandColors.violet];
  final stops = dark ? const [0.0, 0.5, 1.0] : const [0.0, 0.35, 0.75, 1.0];
  canvas.drawRect(rect, Paint()..shader = Gradient.linear(rect.topLeft, rect.bottomRight, colors, stops));

  final glowCenter = rect.topLeft + Offset(rect.width * 0.25, rect.height * 0.2);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = Gradient.radial(glowCenter, rect.shortestSide * 0.7, [
        const Color(0xFFFFFFFF).withValues(alpha: dark ? 0.08 : 0.22),
        const Color(0x00FFFFFF),
      ]),
  );

  final random = math.Random(7);
  for (var i = 0; i < sparkles; i++) {
    final center = Offset(
      rect.left + random.nextDouble() * rect.width,
      rect.top + random.nextDouble() * rect.height,
    );
    final radius = rect.shortestSide * (0.004 + random.nextDouble() * 0.012);
    final alpha = 0.18 + random.nextDouble() * 0.4;
    canvas.drawPath(sparklePath(center, radius), Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: alpha));
  }
}

/// El dibujo principal en la cuadrícula de 108 × 108 de los íconos adaptables
/// de Android: todo cabe en el círculo seguro de radio 33 centrado en (54, 54).
///
/// Con [monochrome], todo en blanco y los detalles como huecos (íconos
/// temáticos de Android 13+, que solo usan la transparencia).
void paintBrandForeground(Canvas canvas, {bool monochrome = false}) {
  const white = Color(0xFFFFFFFF);
  // Pinturas nuevas en cada uso: stroke() las modifica.
  Paint fill(Color color) => Paint()..color = monochrome ? white : color;
  Paint hole() => Paint()..blendMode = BlendMode.clear;
  Paint stroke(Color color, double width, {bool clear = false}) => (clear ? hole() : fill(color))
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  canvas.saveLayer(null, Paint());

  // Tarjeta de lista.
  canvas.drawRRect(RRect.fromLTRBR(28, 34, 64, 78, const Radius.circular(6)), fill(white));

  // Filas: la primera, destacada con una estrella.
  for (final (index, y) in [45.0, 56.0, 67.0].indexed) {
    final highlighted = index == 0;
    final color = highlighted ? BrandColors.blue : BrandColors.muted;
    canvas.drawLine(Offset(40, y), Offset(57, y), stroke(color, 4, clear: monochrome));
    if (highlighted) {
      canvas.drawPath(sparklePath(Offset(34.5, y), 4), monochrome ? hole() : fill(BrandColors.gold));
    } else {
      canvas.drawCircle(Offset(34.5, y), 2.4, monochrome ? hole() : fill(color));
    }
  }

  // Lupa, con borde blanco (en monocromo, un hueco) para que se lea sobre la
  // tarjeta y sobre el fondo.
  const lensCenter = Offset(62, 64);
  const handleStart = Offset(69.4, 71.4);
  const handleEnd = Offset(74.5, 76.5);
  canvas.drawLine(handleStart, handleEnd, stroke(white, 10, clear: monochrome));
  canvas.drawCircle(lensCenter, 10, stroke(white, 9, clear: monochrome));
  canvas.drawCircle(lensCenter, 10, monochrome ? hole() : fill(BrandColors.lens));
  canvas.drawCircle(lensCenter, 10, stroke(BrandColors.navy, 4.5));
  canvas.drawLine(handleStart, handleEnd, stroke(BrandColors.navy, 6));
  if (!monochrome) {
    // Reflejo en el vidrio.
    canvas.drawArc(
      Rect.fromCircle(center: lensCenter, radius: 5.5),
      math.pi * 1.05,
      math.pi * 0.45,
      false,
      stroke(white, 2),
    );
  }

  // Destellos ("Astrea": la estrella). En monocromo, con un hueco alrededor
  // para que no se funda con la tarjeta.
  if (monochrome) canvas.drawPath(sparklePath(const Offset(68, 35.5), 8.5), stroke(BrandColors.gold, 3, clear: true));
  canvas.drawPath(sparklePath(const Offset(68, 35.5), 8.5), fill(BrandColors.gold));
  canvas.drawPath(sparklePath(const Offset(78, 48), 3.5), fill(BrandColors.gold));

  canvas.restore();
}

/// Destello de cuatro puntas con lados curvos.
Path sparklePath(Offset c, double r) {
  final k = r * 0.16;
  return Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
    ..close();
}
