import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

typedef BreedPhotoLoader = Future<File> Function(String imageUrl);

/// Copies the cached breed photo to a fresh file for the iOS share sheet.
/// Reusing the same URL can leave Quick Look displaying an old thumbnail.
Future<({File file, String mimeType})> prepareBreedSharePhoto({
  required String imageUrl,
  required Directory destinationDirectory,
  BreedPhotoLoader? loadPhoto,
}) async {
  final loader = loadPhoto ?? DefaultCacheManager().getSingleFile;
  final source = await loader(imageUrl).timeout(const Duration(seconds: 12));
  final bytes = await source.readAsBytes();

  // Do not pass an empty cache file or an HTTP error body to the system
  // share sheet as an image, regardless of the URL's file extension.
  final isJpeg =
      bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF;
  final isPng =
      bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0D &&
      bytes[5] == 0x0A &&
      bytes[6] == 0x1A &&
      bytes[7] == 0x0A;
  if (!isJpeg && !isPng) throw const FormatException('Invalid breed photo');

  final uniqueId = DateTime.now().microsecondsSinceEpoch.toString();
  final extension = isJpeg ? 'jpg' : 'png';
  final destination = File(
    '${destinationDirectory.path}/dogality_breed_$uniqueId.$extension',
  );
  await destination.writeAsBytes(bytes, flush: true);
  return (file: destination, mimeType: isJpeg ? 'image/jpeg' : 'image/png');
}
