// Genera las imágenes del ícono y la pantalla de inicio a partir del dibujo
// vectorial de brand_mark.dart. Para regenerarlas:
//
//   flutter test tool/branding/generate_branding_test.dart
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create
//
// Las imágenes quedan en assets/branding/ (solo las usan los generadores, no
// se incluyen en la app).
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'brand_mark.dart';

const _out = 'assets/branding';

Future<void> _render(String name, int width, int height, void Function(Canvas canvas) draw) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));
  draw(canvas);
  final image = await recorder.endRecording().toImage(width, height);
  final png = await image.toByteData(format: ImageByteFormat.png);
  File('$_out/$name').writeAsBytesSync(png!.buffer.asUint8List());
}

/// Dibuja el primer plano mostrando la región [from]..[from + span] de la
/// cuadrícula de 108 en un lienzo de [size] px.
void _foreground(Canvas canvas, double size, {double from = 0, double span = 108, bool monochrome = false}) {
  canvas.save();
  canvas.scale(size / span);
  canvas.translate(-from, -from);
  paintBrandForeground(canvas, monochrome: monochrome);
  canvas.restore();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => Directory(_out).createSync(recursive: true));

  // Ícono completo: el dibujo ocupa la zona central de 72 de la cuadrícula,
  // como se ve en un ícono adaptable.
  test('ícono iOS (cuadrado, sin transparencia)', () async {
    await _render('icon_ios.png', 1024, 1024, (canvas) {
      paintBrandBackground(canvas, const Rect.fromLTWH(0, 0, 1024, 1024));
      _foreground(canvas, 1024, from: 18, span: 72);
    });
  });

  test('ícono Android antiguo (cuadrado redondeado)', () async {
    await _render('icon_android.png', 1024, 1024, (canvas) {
      const rect = Rect.fromLTWH(0, 0, 1024, 1024);
      canvas.clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(1024 * 0.22)));
      paintBrandBackground(canvas, rect);
      _foreground(canvas, 1024, from: 18, span: 72);
    });
  });

  test('capas del ícono adaptable de Android', () async {
    await _render('icon_background.png', 1024, 1024, (canvas) {
      paintBrandBackground(canvas, const Rect.fromLTWH(0, 0, 1024, 1024));
    });
    await _render('icon_foreground.png', 1024, 1024, (canvas) => _foreground(canvas, 1024));
    await _render('icon_monochrome.png', 1024, 1024, (canvas) => _foreground(canvas, 1024, monochrome: true));
  });

  test('pantalla de inicio', () async {
    // Logo centrado (4x: se ve de 192 dp).
    await _render('splash_logo.png', 768, 768, (canvas) => _foreground(canvas, 768, from: 24, span: 60));
    // Android 12+: 1152 px con el dibujo dentro de un círculo de 768.
    await _render('splash_android12.png', 1152, 1152, (canvas) => _foreground(canvas, 1152));
    for (final dark in [false, true]) {
      await _render('splash_background${dark ? '_dark' : ''}.png', 1242, 2688, (canvas) {
        paintBrandBackground(canvas, const Rect.fromLTWH(0, 0, 1242, 2688), dark: dark, sparkles: 60);
      });
    }
  });
}
