import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Resolves the photo before an off-screen share card is captured. Waiting for
/// the screenshot widget to paint is not sufficient for asynchronous images.
Future<ui.Image> loadShareImage(
  ImageProvider provider,
  BuildContext context, {
  Duration timeout = const Duration(seconds: 12),
}) async {
  final imageStream = provider.resolve(createLocalImageConfiguration(context));
  final imageCompleter = Completer<ui.Image>();
  late final ImageStreamListener listener;

  listener = ImageStreamListener(
    (imageInfo, _) {
      try {
        if (!imageCompleter.isCompleted) {
          // The image stream owns its handle. Keep a separate one until the
          // screenshot has finished rendering.
          imageCompleter.complete(imageInfo.image.clone());
        }
      } finally {
        imageInfo.dispose();
      }
    },
    onError: (error, stackTrace) {
      if (!imageCompleter.isCompleted) {
        imageCompleter.completeError(error, stackTrace);
      }
    },
  );

  imageStream.addListener(listener);
  try {
    return await imageCompleter.future.timeout(timeout);
  } finally {
    imageStream.removeListener(listener);
  }
}
