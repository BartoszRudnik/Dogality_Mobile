import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/page/family_decision_plan_preview_page.dart';
import 'package:dogality/features/family_quiz/presentation/page/family_quiz_page.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_results_body.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyQuizResultsScreen extends StatelessWidget {
  const FamilyQuizResultsScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FamilyQuizSessionCubit, FamilyQuizSessionState>(
      builder: (context, state) {
        if (state is! FamilyQuizSessionCompleted) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text('Family SoulMutts'),
              centerTitle: true,
            ),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Analyzing your family answers…',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        }

        final result = state.result;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: const Text('Your Family SoulMutts'),
            centerTitle: true,
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: ElevatedButton(
              onPressed: () async {
                await context.read<FamilyQuizSessionCubit>().leaveSession();

                if (context.mounted) {
                  await Navigator.of(context).pushReplacement<void, void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const FamilyQuizPage(),
                      settings: const RouteSettings(name: 'FamilyQuizPage'),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Start a New Family Quiz'),
            ),
          ),
          body: FamilyQuizResultsBody(
            result: result,
            onViewDecisionPlan: result.participantCount > 1
                ? () async {
                    await Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => FamilyDecisionPlanPreviewPage(
                          session: state.session,
                          result: result,
                        ),
                        settings: const RouteSettings(
                          name: 'FamilyDecisionPlanPreviewPage',
                        ),
                      ),
                    );
                  }
                : null,
          ),
        );
      },
    );
  }
}
