import 'dart:io';

import 'package:dogality/core/services/breed_share_photo.dart';
import 'package:dogality/core/services/breed_share_poster.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;

void main() {
  late Directory testDirectory;
  late Directory shareDirectory;

  setUp(() async {
    testDirectory = await Directory.systemTemp.createTemp('dogality-share-');
    shareDirectory = await Directory(
      '${testDirectory.path}/exports',
    ).create();
  });

  tearDown(() async {
    await testDirectory.delete(recursive: true);
  });

  test('exports the actual cached JPEG under a unique share path', () async {
    final original = image.Image(width: 8, height: 8);
    image.fill(original, color: image.ColorRgb8(255, 0, 0));
    final jpeg = image.encodeJpg(original, quality: 95);
    final source = await File(
      '${testDirectory.path}/cached-photo',
    ).writeAsBytes(jpeg);
    final requestedUrls = <String>[];

    Future<File> load(String url) async {
      requestedUrls.add(url);
      return source;
    }

    final first = await prepareBreedSharePhoto(
      imageUrl: 'https://example.com/dog.jpg',
      destinationDirectory: shareDirectory,
      loadPhoto: load,
    );
    final second = await prepareBreedSharePhoto(
      imageUrl: 'https://example.com/dog.jpg',
      destinationDirectory: shareDirectory,
      loadPhoto: load,
    );

    expect(requestedUrls, [
      'https://example.com/dog.jpg',
      'https://example.com/dog.jpg',
    ]);
    expect(first.file.path, isNot(second.file.path));
    expect(first.file.path, endsWith('.jpg'));
    expect(first.mimeType, 'image/jpeg');
    expect(await first.file.readAsBytes(), jpeg);
    final sharedImage = image.decodeJpg(await first.file.readAsBytes());
    expect(sharedImage, isNotNull);
    final pixel = sharedImage!.getPixel(4, 4);
    expect(pixel.r, greaterThan(pixel.g + 180));
  });

  test('keeps PNG photos as PNG', () async {
    final original = image.Image(width: 4, height: 4);
    image.fill(original, color: image.ColorRgb8(0, 0, 255));
    final png = image.encodePng(original);
    final source = await File(
      '${testDirectory.path}/cached-photo',
    ).writeAsBytes(png);

    final shared = await prepareBreedSharePhoto(
      imageUrl: 'https://example.com/dog.png',
      destinationDirectory: shareDirectory,
      loadPhoto: (_) async => source,
    );

    expect(shared.file.path, endsWith('.png'));
    expect(shared.mimeType, 'image/png');
    expect(await shared.file.readAsBytes(), png);
  });

  test('rejects a non-image cache response', () async {
    final source = await File(
      '${testDirectory.path}/cached-photo',
    ).writeAsString('404 Not Found');

    await expectLater(
      prepareBreedSharePhoto(
        imageUrl: 'https://example.com/dog.jpg',
        destinationDirectory: shareDirectory,
        loadPhoto: (_) async => source,
      ),
      throwsA(isA<FormatException>()),
    );
    expect(shareDirectory.listSync(), isEmpty);
  });

  testWidgets('renders a social poster with photo, branding and CTA', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await (FontLoader('SharePosterRoboto')
            ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
            ..addFont(rootBundle.load('assets/fonts/Roboto-Bold.ttf')))
          .load();
      final source = image.Image(width: 120, height: 120);
      image.fill(source, color: image.ColorRgb8(240, 60, 30));
      final photoBytes = image.encodePng(source);
      final posterBytes = await renderBreedSharePoster(
        photoBytes: Uint8List.fromList(photoBytes),
        breedName: 'Norwich Terrier',
        eyebrow: "IT'S A MATCH",
        callToAction: 'Find your SoulMutt',
        matchLabel: '95% match',
      );
      final poster = image.decodePng(posterBytes);

      expect(poster, isNotNull);
      expect(poster!.width, 1080);
      expect(poster.height, 1350);
      final photoPixel = poster.getPixel(500, 350);
      expect(photoPixel.r, greaterThan(photoPixel.g * 2));
      final ctaPixel = poster.getPixel(500, 1210);
      expect(ctaPixel.g, greaterThan(ctaPixel.r));

      final alternate = await renderBreedSharePoster(
        photoBytes: Uint8List.fromList(photoBytes),
        breedName: 'West Highland White Terrier',
        eyebrow: 'BREED SPOTLIGHT',
        callToAction: 'Find your SoulMutt',
      );
      expect(alternate, isNot(equals(posterBytes)));
    });
  });
}
