// Renders the launcher icon source images. Not part of the test suite.
//
//   flutter test tool/icon/render_icon_test.dart
//   dart run flutter_launcher_icons
//
// Writes assets/icon/app_icon.png (full icon, opaque) and
// assets/icon/app_icon_foreground.png (Android adaptive foreground,
// transparent, artwork kept inside the safe zone).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app/theme/app_colors.dart';

const double _size = 1024;

void main() {
  testWidgets('render launcher icon', (tester) async {
    await tester.runAsync(() async {
      await _write('assets/icon/app_icon.png', background: true, scale: 1);
      // Adaptive icons are masked to roughly the inner 66%; shrink the art.
      await _write(
        'assets/icon/app_icon_foreground.png',
        background: false,
        scale: 0.62,
      );
    });
  });
}

Future<void> _write(
  String path, {
  required bool background,
  required double scale,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const rect = Rect.fromLTWH(0, 0, _size, _size);

  if (background) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2A4A), AppColors.background],
        ).createShader(rect),
    );
  }

  canvas
    ..save()
    ..translate(_size / 2, _size / 2)
    ..scale(scale)
    ..translate(-_size / 2, -_size / 2);
  _paintArt(canvas);
  canvas.restore();

  final image = await recorder.endRecording().toImage(
    _size.toInt(),
    _size.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes!.buffer.asUint8List());
}

/// Four rising candlesticks with a trend line, centred in a 1024 square.
void _paintArt(Canvas canvas) {
  // (centreX, wickTop, bodyTop, bodyBottom, wickBottom, up?)
  const candles = <(double, double, double, double, double, bool)>[
    (262, 560, 600, 760, 800, true),
    (420, 470, 510, 640, 700, false),
    (578, 360, 420, 590, 640, true),
    (736, 210, 260, 470, 520, true),
  ];
  const bodyWidth = 104.0;

  for (final (x, wickTop, bodyTop, bodyBottom, wickBottom, up) in candles) {
    final color = up ? AppColors.positive : AppColors.negative;
    canvas
      ..drawLine(
        Offset(x, wickTop),
        Offset(x, wickBottom),
        Paint()
          ..color = color
          ..strokeWidth = 22
          ..strokeCap = StrokeCap.round,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            x - bodyWidth / 2,
            bodyTop,
            x + bodyWidth / 2,
            bodyBottom,
          ),
          const Radius.circular(18),
        ),
        Paint()..color = color,
      );
  }

  // Trend line rising through the candles, ending in an arrow head. A dark
  // halo is drawn first so the line stays legible where it crosses candles.
  const tip = Offset(860, 250);
  const from = Offset(578, 720);
  final dir = (tip - from) / (tip - from).distance;
  final normal = Offset(-dir.dy, dir.dx);
  final base = tip - dir * 120;
  final head = Path()
    ..moveTo(tip.dx, tip.dy)
    ..lineTo((base + normal * 70).dx, (base + normal * 70).dy)
    ..lineTo((base - normal * 70).dx, (base - normal * 70).dy)
    ..close();
  final shaft = Path()
    ..moveTo(190, 830)
    ..lineTo(420, 700)
    ..lineTo(from.dx, from.dy)
    ..lineTo((base + dir * 10).dx, (base + dir * 10).dy);

  Paint stroke(Color color, double width) => Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;

  canvas
    ..drawPath(shaft, stroke(AppColors.background, 58))
    ..drawPath(head, stroke(AppColors.background, 28))
    ..drawPath(shaft, stroke(AppColors.textPrimary, 30))
    ..drawPath(
      head,
      Paint()
        ..color = AppColors.textPrimary
        ..strokeJoin = StrokeJoin.round,
    )
    ..drawPath(head, stroke(AppColors.textPrimary, 12));
}
