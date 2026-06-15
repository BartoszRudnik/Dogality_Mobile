import 'dart:io';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/sharing/presentation/widgets/social_share_card.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class ShareService {
  ShareService({required AnalyticsService analyticsService}) : _analyticsService = analyticsService;

  final AnalyticsService _analyticsService;
  final ScreenshotController _screenshotController = ScreenshotController();

  String buildFamilyQuizInviteLink(String sessionCode) {
    final normalizedCode = sessionCode.trim().toUpperCase();
    return 'https://dogality-2c71d.web.app/family-quiz?code=$normalizedCode';
  }

  String buildFamilyQuizInviteMessage(String sessionCode) {
    final normalizedCode = sessionCode.trim().toUpperCase();
    final inviteLink = buildFamilyQuizInviteLink(normalizedCode);

    return 'Join our Dogality Family Quiz to find our best family dog match. '
        'Use code $normalizedCode or open: $inviteLink';
  }

  Future<void> shareFamilyQuizInvite({
    required String sessionCode,
  }) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: buildFamilyQuizInviteMessage(sessionCode),
        ),
      );

      await _analyticsService.logFamilyQuizInviteShared(
        sessionCode: sessionCode,
      );
    } on Exception catch (_) {}
  }

  Future<void> shareBreedResult({
    required BuildContext context,
    required Breed breed,
    required int matchPercentage,
  }) async {
    try {
      final deepLink = 'https://dogality-2c71d.web.app/breed/${breed.id}';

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
          text: 'I found my perfect dog match on Dogality! Discover yours: $deepLink 🐶 #SoulMutt #Dogality',
        ),
      );
    } on Exception catch (_) {}
  }
}
