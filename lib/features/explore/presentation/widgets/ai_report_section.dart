import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/auth/presentation/pages/login_page.dart';
import 'package:dogality/features/breed_report/presentation/page/paywall_page.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:dogality/features/explore/presentation/screen/comparison_report_screen.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AIReportSection extends StatelessWidget {
  const AIReportSection({
    required this.breedA,
    required this.breedB,
    super.key,
  });

  final Breed breedA;
  final Breed breedB;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ComparisonCubit, ComparisonState>(
      listener: (context, state) async {
        if (state is ComparisonPremiumRequired) {
          final comparisonCubit = context.read<ComparisonCubit>();

          await HapticFeedback.mediumImpact();
          if (!context.mounted) return;

          final success = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => const PaywallPage(),
              fullscreenDialog: true,
              settings: const RouteSettings(name: 'PaywallPage'),
            ),
          );

          if (success ?? false) {
            comparisonCubit
                .generateComparisonWithRetry(
                  breedA.name,
                  breedB.name,
                )
                .ignore();
          }
        } else if (state is ComparisonSuccess) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => ComparisonReportScreen(
                title: '${breedA.name} vs ${breedB.name}',
                markdownContent: state.report.markdownContent,
              ),
              settings: const RouteSettings(name: 'ComparisonReportScreen'),
            ),
          );
        } else if (state is ComparisonAccountRequired) {
          final comparisonCubit = context.read<ComparisonCubit>();
          final authCubit = context.read<AuthCubit>();

          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => const LoginPage(),
              settings: const RouteSettings(name: 'LoginPage'),
            ),
          );

          final authState = authCubit.state;

          if (authState.status == AuthStatus.authenticated) {
            await comparisonCubit.generateComparison(breedA.name, breedB.name);
          }
        }
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  'Expert AI Analysis',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            switch (state) {
              ComparisonAvailable() => Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Report Ready',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "You've already unlocked this expert comparison.",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<ComparisonCubit>().showUnlockedReport();
                      },
                      icon: const Icon(Icons.description),
                      label: const Text('VIEW FULL REPORT'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ComparisonAccountRequired() => Container(
                padding: const EdgeInsets.all(32),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      'Consulting our cynologist AI...\nThis may take a few seconds.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              ComparisonInitial() => Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Want a deeper dive?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Get a full personality & lifestyle match report generated by AI expert.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        context
                            .read<ComparisonCubit>()
                            .generateComparison(
                              breedA.name,
                              breedB.name,
                            )
                            .ignore();
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('GENERATE REPORT'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ComparisonLoading() => Container(
                padding: const EdgeInsets.all(32),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      'Consulting our cynologist AI...\nThis may take a few seconds.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              ComparisonFailure(:final message) => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.red,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Oops! Something went wrong.',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.red[800],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red[600]),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        context
                            .read<ComparisonCubit>()
                            .generateComparison(
                              breedA.name,
                              breedB.name,
                            )
                            .ignore();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ComparisonSuccess(:final report) => Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Report Ready',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "You've already unlocked this expert comparison.",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => ComparisonReportScreen(
                              title: '${breedA.name} vs ${breedB.name}',
                              markdownContent: report.markdownContent,
                            ),
                              settings: const RouteSettings(name: 'ComparisonReportScreen'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.description),
                      label: const Text('VIEW FULL REPORT'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ComparisonPremiumRequired() => Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Want a deeper dive?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Get a full personality & lifestyle match report generated by AI expert.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        context
                            .read<ComparisonCubit>()
                            .generateComparison(
                              breedA.name,
                              breedB.name,
                            )
                            .ignore();
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('GENERATE REPORT'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            },
          ],
        );
      },
    );
  }
}
