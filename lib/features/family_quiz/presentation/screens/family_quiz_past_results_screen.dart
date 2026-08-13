import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/domain/usecases/get_family_quiz_results.dart';
import 'package:dogality/features/family_quiz/presentation/page/family_decision_addendum_page.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_results_body.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:flutter/material.dart';

class FamilyQuizPastResultsScreen extends StatelessWidget {
  const FamilyQuizPastResultsScreen({
    required this.sessionId,
    super.key,
  });

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FamilyQuizResult>(
      future: sl<GetFamilyQuizResults>()(sessionId: sessionId),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text('Past Family Quiz'),
              centerTitle: true,
            ),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading family results…',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text('Past Family Quiz'),
              centerTitle: true,
            ),
            body: Padding(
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
                      'Could not load these family quiz results.',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please try again in a moment.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Go back'),
                    ),
                  ],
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
            title: const Text('Past Family Quiz'),
            centerTitle: true,
          ),
          body: FamilyQuizResultsBody(
            result: result,
            onViewDecisionPlan: result.topMatch == null
                ? null
                : () async {
                    final breed = await sl<BreedsRepository>().getBreedById(
                      result.topMatch!.breedId,
                    );
                    if (breed == null || !context.mounted) return;
                    await Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => FamilyDecisionAddendumPage(
                          sessionId: sessionId,
                          result: result,
                          breed: breed,
                        ),
                      ),
                    );
                  },
          ),
        );
      },
    );
  }
}
