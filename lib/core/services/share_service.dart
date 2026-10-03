import 'dart:io';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/breed_share_photo.dart';
import 'package:dogality/core/services/breed_share_poster.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShareService {
  ShareService({required AnalyticsService analyticsService})
    : _analyticsService = analyticsService;

  final AnalyticsService _analyticsService;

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
      final copy = context.l10n;
      final shareText = matchPercentage > 0
          ? '${copy.shareBreedResultText(deepLink)}\n${copy.shareCompatibility(matchPercentage)}'
          : copy.sharePosterBreedText(breed.name, deepLink);

      final directory = await getTemporaryDirectory();
      final photo = await prepareBreedSharePhoto(
        imageUrl: breed.imageUrlEndpoint,
        destinationDirectory: directory,
      );
      late final List<int> posterBytes;
      try {
        posterBytes = await renderBreedSharePoster(
          photoBytes: await photo.file.readAsBytes(),
          breedName: breed.name,
          eyebrow: matchPercentage > 0
              ? copy.shareItsAMatch
              : copy.sharePosterBreedSpotlight,
          headline: matchPercentage > 0
              ? copy.shareFoundSoulMutt
              : copy.sharePosterFindYourMatch,
          callToAction: copy.sharePosterFindYourMatch,
          matchLabel: matchPercentage > 0
              ? copy.shareCompatibility(matchPercentage)
              : null,
        );
      } finally {
        await photo.file.delete();
      }
      final poster = File(
        '${directory.path}/dogality_poster_${DateTime.now().microsecondsSinceEpoch}.png',
      );
      await poster.writeAsBytes(posterBytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(poster.path, mimeType: 'image/png')],
          text: shareText,
        ),
      );
    } on Object catch (error, stackTrace) {
      debugPrint('Could not share breed poster: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(context.l10n.shareBreedImageFailed)),
        );
      }
    }
  }
}
