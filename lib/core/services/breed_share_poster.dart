import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void>? _posterFonts;

Future<void> _ensurePosterFonts() => _posterFonts ??= _loadPosterFonts();

Future<void> _loadPosterFonts() async {
  try {
    await (FontLoader('SharePosterRoboto')
          ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Roboto-Bold.ttf')))
        .load();
  } on Object {
    _posterFonts = null;
    rethrow;
  }
}

/// Produces a 4:5 social poster without mounting an off-screen widget.
/// Widget screenshots depended on a render tree and could export a blank image.
Future<Uint8List> renderBreedSharePoster({
  required Uint8List photoBytes,
  required String breedName,
  required String eyebrow,
  required String headline,
  required String callToAction,
  String? matchLabel,
}) async {
  const width = 1080.0;
  const height = 1350.0;
  const navy = Color(0xFF061C2C);
  const gold = Color(0xFFFFDD58);
  const contentLeft = 116.0;
  const contentWidth = 848.0;
  await _ensurePosterFonts();
  final codec = await ui.instantiateImageCodec(
    photoBytes,
    targetWidth: width.toInt(),
    allowUpscaling: false,
  );
  ui.Image? photo;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);

  try {
    photo = (await codec.getNextFrame()).image;
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()..color = navy,
    );
    paintImage(
      canvas: canvas,
      rect: const Rect.fromLTWH(48, 0, width - 96, 1150),
      image: photo,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
    );
    canvas
      ..drawRect(
        const Rect.fromLTWH(0, 0, width, height),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0, 0.22, 0.6, 0.84, 1],
            colors: [
              Color(0x22061C2C),
              Color(0x33061C2C),
              Color(0x99061C2C),
              navy,
              navy,
            ],
          ).createShader(const Rect.fromLTWH(0, 0, width, height)),
      )
      ..drawRect(
        const Rect.fromLTWH(0, 0, width, height),
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0x66061C2C), Color(0x00061C2C)],
          ).createShader(const Rect.fromLTWH(0, 0, width, height)),
      );

    _drawPill(
      canvas,
      eyebrow,
      const Rect.fromLTWH(contentLeft, 298, contentWidth, 84),
      fill: Colors.white,
      color: navy,
      fontSize: 32,
    );

    _drawText(
      canvas,
      headline,
      const Offset(contentLeft, 436),
      maxWidth: contentWidth,
      maxHeight: 220,
      fontSize: 76,
      minFontSize: 54,
      maxLines: 3,
      weight: FontWeight.w400,
      color: Colors.white,
    );

    _drawText(
      canvas,
      breedName,
      const Offset(contentLeft, 690),
      maxWidth: contentWidth,
      maxHeight: 282,
      fontSize: 132,
      minFontSize: 58,
      maxLines: 3,
      weight: FontWeight.w700,
      color: Colors.white,
    );

    if (matchLabel != null) {
      _drawText(
        canvas,
        matchLabel,
        const Offset(contentLeft, 1000),
        maxWidth: contentWidth,
        maxHeight: 62,
        fontSize: 48,
        minFontSize: 30,
        weight: FontWeight.w700,
        color: gold,
      );
    }

    canvas.drawLine(
      const Offset(contentLeft, 1136),
      const Offset(contentLeft + contentWidth, 1136),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 2,
    );
    _drawPaw(canvas, const Offset(contentLeft, 1200), Colors.white);
    _drawText(
      canvas,
      'Dogality',
      const Offset(198, 1188),
      maxWidth: 766,
      fontSize: 48,
      weight: FontWeight.w700,
      color: Colors.white,
    );
    _drawText(
      canvas,
      callToAction,
      const Offset(198, 1250),
      maxWidth: 766,
      maxHeight: 44,
      fontSize: 30,
      weight: FontWeight.w400,
      color: Colors.white.withValues(alpha: 0.72),
    );

    final picture = recorder.endRecording();
    try {
      final poster = await picture.toImage(width.toInt(), height.toInt());
      try {
        final encoded = await poster.toByteData(format: ui.ImageByteFormat.png);
        if (encoded == null) throw StateError('Poster PNG encoding failed');
        return encoded.buffer.asUint8List(
          encoded.offsetInBytes,
          encoded.lengthInBytes,
        );
      } finally {
        poster.dispose();
      }
    } finally {
      picture.dispose();
    }
  } finally {
    if (recorder.isRecording) recorder.endRecording().dispose();
    photo?.dispose();
    codec.dispose();
  }
}

void _drawPaw(Canvas canvas, Offset origin, Color color) {
  final paint = Paint()..color = color;
  canvas
    ..save()
    ..translate(origin.dx, origin.dy);
  final pad = Path()
    ..moveTo(20, 24)
    ..cubicTo(14, 35, 3, 39, 3, 50)
    ..cubicTo(3, 64, 20, 59, 30, 57)
    ..cubicTo(40, 59, 57, 64, 57, 50)
    ..cubicTo(57, 39, 46, 35, 40, 24)
    ..cubicTo(35, 16, 25, 16, 20, 24)
    ..close();
  canvas.drawPath(pad, paint);
  for (final toe in <Offset>[
    const Offset(5, 16),
    const Offset(21, 2),
    const Offset(39, 2),
    const Offset(55, 16),
  ]) {
    canvas.drawOval(Rect.fromCenter(center: toe, width: 14, height: 17), paint);
  }
  canvas.restore();
}

void _drawPill(
  Canvas canvas,
  String text,
  Rect bounds, {
  required Color fill,
  required Color color,
  required double fontSize,
}) {
  final painter = _fitText(
    text.toUpperCase(),
    maxWidth: bounds.width - 64,
    maxHeight: bounds.height - 28,
    fontSize: fontSize,
    minFontSize: 25,
    weight: FontWeight.w700,
    color: color,
    letterSpacing: 2,
  );
  try {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          bounds.left,
          bounds.top,
          painter.width + 64,
          bounds.height,
        ),
        const Radius.circular(22),
      ),
      Paint()..color = fill,
    );
    painter.paint(
      canvas,
      Offset(
        bounds.left + 32,
        bounds.top + (bounds.height - painter.height) / 2,
      ),
    );
  } finally {
    painter.dispose();
  }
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
  final painter = _fitText(
    text,
    maxWidth: maxWidth,
    fontSize: fontSize,
    weight: weight,
    color: color,
    minFontSize: minFontSize,
    maxHeight: maxHeight,
    maxLines: maxLines,
  );
  try {
    painter.paint(canvas, origin);
  } finally {
    painter.dispose();
  }
}

TextPainter _fitText(
  String text, {
  required double maxWidth,
  required double fontSize,
  required FontWeight weight,
  required Color color,
  double minFontSize = 24,
  double maxHeight = double.infinity,
  int maxLines = 1,
  double letterSpacing = 0,
}) {
  var size = fontSize;
  while (true) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontFamily: 'SharePosterRoboto',
          fontSize: size,
          fontWeight: weight,
          height: 1.04,
          letterSpacing: letterSpacing,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
    )..layout(maxWidth: maxWidth);
    if (!painter.didExceedMaxLines && painter.height <= maxHeight) {
      return painter;
    }
    painter.dispose();
    if (size <= minFontSize) {
      throw FormatException('Share poster text does not fit: $text');
    }
    size -= 2;
  }
}
