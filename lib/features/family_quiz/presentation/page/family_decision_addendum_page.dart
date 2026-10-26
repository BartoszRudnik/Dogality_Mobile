import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/utils/localized_error_message.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/presentation/widgets/dogality_markdown_viewer.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/breed_report/presentation/page/paywall_page.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class FamilyDecisionAddendumPage extends HookWidget {
  const FamilyDecisionAddendumPage({
    required this.sessionId,
    required this.result,
    required this.breed,
    super.key,
  });

  final String sessionId;
  final FamilyQuizResult result;
  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final reloadKey = useState(0);
    final isGenerating = useState(false);
    final progressMessage = useState<String?>(null);
    final localeCubit = context.watch<LocaleCubit>();
    final locale = localeCubit.contentLanguageCode;
    final loadFuture = useMemoized(
      () => _getAddendum(locale),
      [sessionId, breed.id, locale, reloadKey.value],
    );
    final snapshot = useFuture(loadFuture);

    Future<void> generate() async {
      try {
        progressMessage.value = context.l10n.familyAddendumCreating;
        await FirebaseFunctions.instance
            .httpsCallable('generateFamilyDecisionAddendum')
            .call<Map<String, dynamic>>({
              'sessionId': sessionId,
              'breedId': breed.id,
              'locale': locale,
            });
        sl<AnalyticsService>()
            .logFamilyPlanUnlocked(
              breedId: breed.id,
              participantCount: result.participantCount,
            )
            .ignore();
        reloadKey.value++;
      } on FirebaseFunctionsException catch (error) {
        if (error.code == 'aborted') {
          await Future<void>.delayed(const Duration(seconds: 2));
          if (context.mounted) reloadKey.value++;
          return;
        }
        rethrow;
      }
    }

    Future<bool> buyCredits() async {
      final purchased = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => PaywallPage(
            analyticsSource: 'family_quiz_addendum',
            reportPreview: ReportPaywallPreview(
              breedName: breed.name,
              matchPercentage: result.topMatch?.matchPercentage,
              matchReasons: result.topMatch?.strengths ?? const [],
              warnings: result.conflicts
                  .map((item) => item.description)
                  .toList(),
            ),
          ),
          fullscreenDialog: true,
        ),
      );
      return purchased == true;
    }

    Future<void> unlock() async {
      isGenerating.value = true;
      progressMessage.value = context.l10n.familyAddendumCheckingCredit;
      try {
        // The backend consumes an existing credit atomically. The paywall is
        // shown only when the wallet genuinely has no credit available.
        await generate();
      } on FirebaseFunctionsException catch (error) {
        if (error.code == 'resource-exhausted' && context.mounted) {
          isGenerating.value = false;
          progressMessage.value = null;
          final purchased = await buyCredits();
          if (!purchased || !context.mounted) return;
          isGenerating.value = true;
          progressMessage.value = context.l10n.familyAddendumPaymentConfirmed;
          try {
            await generate();
          } on FirebaseFunctionsException catch (retryError) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _localizedUnlockError(context, retryError),
                ),
              ),
            );
          }
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _localizedUnlockError(context, error),
              ),
            ),
          );
        }
      } finally {
        isGenerating.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.familyAddendumTitle),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: DogalityContent(
        child: switch (snapshot.connectionState) {
          ConnectionState.waiting || ConnectionState.active => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  progressMessage.value ?? context.l10n.familyAddendumChecking,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          _ when snapshot.hasData => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _FamilyAddendumHeader(
                breedName: breed.name,
                participantCount: result.participantCount,
              ),
              const SizedBox(height: 20),
              DogalityMarkdownViewer(content: snapshot.data!),
            ],
          ),
          _ when _isLocked(snapshot.error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _UnlockAddendumCard(
                breedName: breed.name,
                isGenerating: isGenerating.value,
                progressMessage: progressMessage.value,
                onUnlock: unlock,
              ),
            ),
          ),
          _ => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.familyAddendumLoadFailed,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => reloadKey.value++,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(context.l10n.tryAgain),
                  ),
                ],
              ),
            ),
          ),
        },
      ),
    );
  }

  Future<String> _getAddendum(String locale) async {
    final response = await FirebaseFunctions.instance
        .httpsCallable('getFamilyDecisionAddendum')
        .call<Map<String, dynamic>>({
          'sessionId': sessionId,
          'breedId': breed.id,
          'locale': locale,
        });
    final addendum = Map<String, dynamic>.from(
      response.data['addendum'] as Map<dynamic, dynamic>,
    );
    final markdown = addendum['markdown'] as String?;
    if (markdown == null || markdown.trim().isEmpty) {
      throw StateError('Family decision addendum is unavailable.');
    }
    return markdown;
  }

  String _localizedUnlockError(
    BuildContext context,
    FirebaseFunctionsException error,
  ) {
    final localized = localizedErrorMessage(
      context,
      error.message ?? error.code,
    );
    return localized == context.l10n.errorGeneric
        ? context.l10n.familyAddendumUnlockFailed
        : localized;
  }
}

bool _isLocked(Object? error) =>
    error is FirebaseFunctionsException && error.code == 'permission-denied';

class _FamilyAddendumHeader extends StatelessWidget {
  const _FamilyAddendumHeader({
    required this.breedName,
    required this.participantCount,
  });

  final String breedName;
  final int participantCount;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      context.l10n.familyAddendumHeader(breedName, participantCount),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.4),
    ),
  );
}

class _UnlockAddendumCard extends StatelessWidget {
  const _UnlockAddendumCard({
    required this.breedName,
    required this.isGenerating,
    required this.progressMessage,
    required this.onUnlock,
  });

  final String breedName;
  final bool isGenerating;
  final String? progressMessage;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.groups_rounded, color: AppColors.primary, size: 42),
        const SizedBox(height: 14),
        Text(
          context.l10n.familyAddendumUnlockTitle,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.familyAddendumUnlockDescription(breedName),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: isGenerating ? null : onUnlock,
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          icon: isGenerating
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.auto_awesome_rounded),
          label: Text(
            isGenerating
                ? context.l10n.familyAddendumPreparing
                : context.l10n.familyAddendumUnlock,
          ),
        ),
      ],
    ),
  );
}
