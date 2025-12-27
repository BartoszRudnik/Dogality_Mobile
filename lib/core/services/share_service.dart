import 'dart:io';

import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/sharing/presentation/widgets/social_share_card.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class ShareService {
  final ScreenshotController _screenshotController = ScreenshotController();

  Future<void> shareBreedResult({
    required BuildContext context,
    required Breed breed,
    required int matchPercentage,
  }) async {
    try {
      final deepLink = 'https://dogality.app/breed/${breed.id}';

      final imageBytes = await _screenshotController.captureFromWidget(
        SocialShareCard(breed: breed, matchPercentage: matchPercentage),
        delay: const Duration(
          milliseconds: 500,
        ),
        pixelRatio: 3,
        context: context,
      );

      final directory = await getTemporaryDirectory();
      final imagePath = await File(
        '${directory.path}/dogality_share.png',
      ).create();
      await imagePath.writeAsBytes(imageBytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(imagePath.path)],
          text:
              'I found my perfect dog match on Dogality! Discover yours: $deepLink 🐶 #SoulMutt #Dogality',
        ),
      );
    } on Exception catch (e) {
      debugPrint('Error sharing: $e');
    }
  }
}
