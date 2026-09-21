import 'dart:io';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/sharing/presentation/widgets/social_share_card.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class ShareService {
  ShareService({required AnalyticsService analyticsService})
    : _analyticsService = analyticsService;

  final AnalyticsService _analyticsService;
  final ScreenshotController _screenshotController = ScreenshotController();

  String buildFamilyQuizInviteLink(String sessionCode) {
    final normalizedCode = sessionCode.trim().toUpperCase();
    return 'https://dogality-2c71d.web.app/family-quiz?code=$normalizedCode';
  }

  String buildFamilyQuizInviteMessage(
    BuildContext context,
    String sessionCode,
  ) {
    final normalizedCode = sessionCode.trim().toUpperCase();
    final inviteLink = buildFamilyQuizInviteLink(normalizedCode);

    return context.l10n.shareFamilyQuizInvite(normalizedCode, inviteLink);
  }

  Future<void> shareFamilyQuizInvite({
    required BuildContext context,
    required String sessionCode,
  }) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: buildFamilyQuizInviteMessage(context, sessionCode),
        ),
      );

      await _analyticsService.logFamilyQuizInviteShared();
    } on Exception catch (_) {}
  }

  Future<void> shareBreedResult({
    required BuildContext context,
    required Breed breed,
    required int matchPercentage,
  }) async {
    try {
      final deepLink = 'https://dogality-2c71d.web.app/breed/${breed.id}';
      final shareText = context.l10n.shareBreedResultText(deepLink);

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
          text: shareText,
        ),
      );
    } on Exception catch (_) {}
  }
}
