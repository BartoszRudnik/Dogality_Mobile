import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Produces a 4:5 social poster without mounting an off-screen widget.
/// Widget screenshots depended on a render tree and could export a blank image.
Future<Uint8List> renderBreedSharePoster({
  required Uint8List photoBytes,
  required String breedName,
  required String eyebrow,
  required String callToAction,
  String? matchLabel,
}) async {
  const width = 1080.0;
  const height = 1350.0;
  const navy = Color(0xFF061C2C);
  const mint = Color(0xFF2CC5BB);
  final codec = await ui.instantiateImageCodec(photoBytes);
  final frame = await codec.getNextFrame();
  final photo = frame.image;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);

  try {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()..color = navy,
    );
    paintImage(
      canvas: canvas,
      rect: const Rect.fromLTWH(0, 0, width, 1110),
      image: photo,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.34, 0.57, 0.82, 1],
          colors: [
            Color(0x88061927),
            Color(0x00061927),
            Color(0x44061927),
            Color(0xF0061927),
            navy,
          ],
        ).createShader(const Rect.fromLTWH(0, 0, width, height)),
    );

    _drawPaw(canvas, const Offset(82, 93), mint);
    _drawText(
      canvas,
      'Dogality',
      const Offset(153, 58),
      maxWidth: 600,
      fontSize: 54,
      weight: FontWeight.w800,
      color: Colors.white,
    );

    _drawPill(
      canvas,
      eyebrow,
      const Rect.fromLTWH(72, 821, 640, 80),
      fill: mint,
      color: navy,
      fontSize: 34,
    );

    _drawText(
      canvas,
      breedName,
      const Offset(72, 922),
      maxWidth: 936,
      maxHeight: 220,
      fontSize: 91,
      minFontSize: 52,
      maxLines: 2,
      weight: FontWeight.w800,
      color: Colors.white,
    );

    if (matchLabel != null) {
      _drawText(
        canvas,
        matchLabel,
        const Offset(76, 1122),
        maxWidth: 926,
        maxHeight: 48,
        fontSize: 37,
        minFontSize: 28,
        weight: FontWeight.w700,
        color: mint,
      );
    }

    final ctaRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(72, 1200, 936, 94),
      const Radius.circular(28),
    );
    canvas.drawRRect(ctaRect, Paint()..color = mint);
    _drawText(
      canvas,
      callToAction,
      const Offset(108, 1221),
      maxWidth: 822,
      maxHeight: 54,
      fontSize: 40,
      minFontSize: 29,
      weight: FontWeight.w700,
      color: navy,
    );

    final picture = recorder.endRecording();
    try {
      final poster = await picture.toImage(width.toInt(), height.toInt());
      try {
        final encoded = await poster.toByteData(format: ui.ImageByteFormat.png);
        if (encoded == null) throw StateError('Poster PNG encoding failed');
        return encoded.buffer.asUint8List();
      } finally {
        poster.dispose();
      }
    } finally {
      picture.dispose();
    }
  } finally {
    photo.dispose();
    codec.dispose();
  }
}

void _drawPaw(Canvas canvas, Offset origin, Color color) {
  final paint = Paint()..color = color;
  canvas.drawOval(
    Rect.fromCenter(
      center: origin + const Offset(26, 41),
      width: 58,
      height: 42,
    ),
    paint,
  );
  for (final toe in <Offset>[
    const Offset(1, 10),
    const Offset(21, -4),
    const Offset(44, 0),
    const Offset(60, 17),
  ]) {
    canvas.drawCircle(origin + toe, 9, paint);
  }
}

void _drawPill(
  Canvas canvas,
  String text,
  Rect bounds, {
  required Color fill,
  required Color color,
  required double fontSize,
}) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(bounds, const Radius.circular(24)),
    Paint()..color = fill,
  );
  _drawText(
    canvas,
    text,
    Offset(bounds.left + 26, bounds.top + 18),
    maxWidth: bounds.width - 52,
    maxHeight: bounds.height - 28,
    fontSize: fontSize,
    minFontSize: 25,
    weight: FontWeight.w800,
    color: color,
  );
}

void _drawText(
  Canvas canvas,
  String text,
  Offset origin, {
  required double maxWidth,
  required double fontSize,
  required FontWeight weight,
  required Color color,
  double minFontSize = 24,
  double maxHeight = double.infinity,
  int maxLines = 1,
}) {
  late TextPainter painter;
  var size = fontSize;
  while (true) {
    painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontFamily: 'SharePosterRoboto',
          fontSize: size,
          fontWeight: weight,
          height: 1.08,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    if ((!painter.didExceedMaxLines && painter.height <= maxHeight) ||
        size <= minFontSize) {
      break;
    }
    painter.dispose();
    size -= 2;
  }
  painter
    ..paint(canvas, origin)
    ..dispose();
}
