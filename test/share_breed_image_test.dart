import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:dogality/core/services/breed_share_photo.dart';
import 'package:dogality/core/services/breed_share_poster.dart';
import 'package:dogality/l10n/generated/app_localizations.dart';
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

  testWidgets(
    'renders a premium editorial poster with real photo and branding',
    (
      tester,
    ) async {
      await tester.runAsync(() async {
        final source = image.Image(width: 120, height: 120);
        image.fill(source, color: image.ColorRgb8(240, 60, 30));
        final photoBytes = image.encodePng(source);
        final posterBytes = await renderBreedSharePoster(
          photoBytes: Uint8List.fromList(photoBytes),
          breedName: 'Norwich Terrier',
          eyebrow: "IT'S A MATCH",
          headline: 'I found my\nSoulMutt.',
          callToAction: 'Find your SoulMutt',
          matchLabel: '95% match',
        );
        final poster = image.decodePng(posterBytes);

        expect(poster, isNotNull);
        expect(poster!.width, 1080);
        expect(poster.height, 1350);
        final photoPixel = poster.getPixel(500, 350);
        expect(photoPixel.r, greaterThan(photoPixel.g * 2));
        final badgePixel = poster.getPixel(125, 330);
        expect(badgePixel.r, 255);
        expect(badgePixel.g, 255);
        expect(badgePixel.b, 255);
        expect(_goldPixels(poster), greaterThan(500));
        final borderPixel = poster.getPixel(20, 400);
        expect(borderPixel.r, lessThan(20));
        expect(borderPixel.b, greaterThan(borderPixel.r));

        final alternate = await renderBreedSharePoster(
          photoBytes: Uint8List.fromList(photoBytes),
          breedName: 'West Highland White Terrier',
          eyebrow: 'BREED SPOTLIGHT',
          headline: 'Find your\nSoulMutt.',
          callToAction: 'Find your SoulMutt',
        );
        expect(alternate, isNot(equals(posterBytes)));
        // Discovery without quiz data must not imply a compatibility score.
        expect(_goldPixels(image.decodePng(alternate)!), 0);
      });
    },
  );

  for (final locale in ['en', 'es', 'fr', 'de', 'pl']) {
    testWidgets('localized poster fits long breed names: $locale', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final copy = await AppLocalizations.delegate.load(Locale(locale));
        final base =
            jsonDecode(
                  await File('assets/json/breeds_data.json').readAsString(),
                )
                as List<dynamic>;
        final names =
            (locale == 'en'
                  ? base
                        .map(
                          (breed) =>
                              (breed as Map<String, dynamic>)['name'] as String,
                        )
                        .toList()
                  : (jsonDecode(
                              await File(
                                'assets/i18n/breeds/$locale.json',
                              ).readAsString(),
                            )
                            as Map<String, dynamic>)
                        .values
                        .map(
                          (breed) =>
                              (breed as Map<String, dynamic>)['name'] as String,
                        )
                        .toList())
              ..sort((a, b) => b.length.compareTo(a.length));
        final source = image.Image(width: 180, height: 240);
        image.fill(source, color: image.ColorRgb8(225, 80, 35));
        final photo = Uint8List.fromList(image.encodePng(source));
        final poster = await renderBreedSharePoster(
          photoBytes: photo,
          breedName: names.first,
          eyebrow: copy.shareItsAMatch,
          headline: copy.shareFoundSoulMutt,
          callToAction: copy.sharePosterFindYourMatch,
          matchLabel: copy.shareCompatibility(100),
        );
        expect(image.decodePng(poster)!.height, 1350);
        final discovery = await renderBreedSharePoster(
          photoBytes: photo,
          breedName: names.first,
          eyebrow: copy.sharePosterBreedSpotlight,
          headline: copy.sharePosterFindYourMatch,
          callToAction: copy.sharePosterFindYourMatch,
        );
        expect(_goldPixels(image.decodePng(discovery)!), 0);

        // Optional local visual QA; normal/CI tests stay offline and create
        // no artifacts in the repository.
        final previewDirectory =
            Platform.environment['DOGALITY_POSTER_PREVIEW_DIR'];
        final previewPhoto =
            Platform.environment['DOGALITY_POSTER_PREVIEW_PHOTO'];
        if (previewDirectory != null && previewPhoto != null) {
          await Directory(previewDirectory).create(recursive: true);
          for (final hasMatch in [true, false]) {
            final preview = await renderBreedSharePoster(
              photoBytes: await File(previewPhoto).readAsBytes(),
              breedName: hasMatch ? 'Norwich Terrier' : names.first,
              eyebrow: hasMatch
                  ? copy.shareItsAMatch
                  : copy.sharePosterBreedSpotlight,
              headline: hasMatch
                  ? copy.shareFoundSoulMutt
                  : copy.sharePosterFindYourMatch,
              callToAction: copy.sharePosterFindYourMatch,
              matchLabel: hasMatch ? copy.shareCompatibility(81) : null,
            );
            await File(
              '$previewDirectory/$locale-${hasMatch ? 'match' : 'breed'}.png',
            ).writeAsBytes(preview);
          }
        }
      });
    });
  }
}

int _goldPixels(image.Image poster) {
  var count = 0;
  for (var y = 990; y < 1070; y++) {
    for (var x = 116; x < 964; x++) {
      final pixel = poster.getPixel(x, y);
      if (pixel.r > 200 && pixel.g > 180 && pixel.b < 170) count++;
    }
  }
  return count;
}
