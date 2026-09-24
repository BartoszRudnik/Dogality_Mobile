import 'dart:async';
import 'dart:ui' as ui;

import 'package:dogality/core/services/share_image_loader.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';
import 'package:dogality/features/sharing/presentation/widgets/social_share_card.dart';
import 'package:dogality/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('share image loader resolves the photo before rendering', (
    tester,
  ) async {
    final photo = await _solidPhoto();
    addTearDown(photo.dispose);
    final imageCompleter = _ManualImageStreamCompleter();

    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final loadedFuture = loadShareImage(
      _ManualImageProvider(imageCompleter),
      context,
    );
    var completed = false;
    unawaited(loadedFuture.then((_) => completed = true));
    await tester.pump();
    expect(completed, isFalse);

    imageCompleter.emit(photo);
    await tester.pump();
    final loaded = await loadedFuture;
    expect(completed, isTrue);
    expect(loaded.width, 8);
    expect(loaded.height, 8);
    expect(identical(loaded, photo), isFalse);
    loaded.dispose();
  });

  testWidgets('share image loader fails rather than capturing a placeholder', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );

    final failed = expectLater(
      loadShareImage(
        _ManualImageProvider(_ManualImageStreamCompleter()),
        context,
        timeout: const Duration(milliseconds: 10),
      ),
      throwsA(isA<TimeoutException>()),
    );
    await tester.pump(const Duration(milliseconds: 11));
    await failed;
  });

  for (final language in ['en', 'es', 'fr', 'de', 'pl']) {
    testWidgets('share card fits $language and uses the resolved photo', (
      tester,
    ) async {
      final photo = await _solidPhoto();
      addTearDown(photo.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: Scaffold(
                body: Center(
                  child: SocialShareCard(
                    breed: _breed,
                    matchPercentage: 92,
                    photo: photo,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.widget<RawImage>(find.byType(RawImage)).image, same(photo));
      expect(tester.takeException(), isNull);
    });
  }
}

class _ManualImageProvider extends ImageProvider<_ManualImageProvider> {
  _ManualImageProvider(this.completer);

  final _ManualImageStreamCompleter completer;

  @override
  Future<_ManualImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _ManualImageProvider key,
    ImageDecoderCallback decode,
  ) => completer;
}

class _ManualImageStreamCompleter extends ImageStreamCompleter {
  void emit(ui.Image image) => setImage(ImageInfo(image: image.clone()));
}

Future<ui.Image> _solidPhoto() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    const Rect.fromLTWH(0, 0, 8, 8),
    Paint()..color = const Color(0xFFFF0000),
  );
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(8, 8);
  } finally {
    picture.dispose();
  }
}

const _breed = Breed(
  id: 'test-breed',
  name: 'Afghanischer Windhund',
  apiBreedKey: 'test',
  specs: BreedSpecs(
    energyLevel: 3,
    size: 3,
    trainability: 3,
    barkingLevel: 3,
    groomingNeeds: 3,
    coldTolerance: 3,
    heatTolerance: 3,
    kidsFriendly: 3,
    independenceLevel: 3,
    protectiveness: 3,
  ),
  description: '',
  tags: [],
  imageUrlEndpoint: 'https://example.com/dog.png',
);
