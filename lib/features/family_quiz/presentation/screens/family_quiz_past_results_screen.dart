import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/domain/usecases/get_family_quiz_results.dart';
import 'package:dogality/features/family_quiz/presentation/page/family_decision_plan_preview_page.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_results_body.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class FamilyQuizPastResultsScreen extends HookWidget {
  const FamilyQuizPastResultsScreen({
    required this.sessionId,
    super.key,
  });

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final reloadKey = useState(0);
    final resultsFuture = useMemoized(
      () => sl<GetFamilyQuizResults>()(sessionId: sessionId),
      [sessionId, reloadKey.value],
    );

    return FutureBuilder<FamilyQuizResult>(
      future: resultsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(context.l10n.familyQuizPastTitle),
              centerTitle: true,
            ),
            body: DogalityContent(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.familyQuizLoadingResults,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(context.l10n.familyQuizPastTitle),
              centerTitle: true,
            ),
            body: DogalityContent(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 56,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.familyQuizLoadResultsFailed,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.l10n.familyQuizTryAgainSoon,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => reloadKey.value++,
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(context.l10n.tryAgain),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(context.l10n.familyQuizGoBack),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final result = snapshot.data!;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(context.l10n.familyQuizPastTitle),
            centerTitle: true,
          ),
          body: DogalityContent(
            child: FamilyQuizResultsBody(
              result: result,
              onViewDecisionPlan: result.topMatch == null
                  ? null
                  : () async {
                      await Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => FamilyDecisionPlanPreviewPage(
                            result: result,
                          ),
                        ),
                      );
                    },
            ),
          ),
        );
      },
    );
  }
}
