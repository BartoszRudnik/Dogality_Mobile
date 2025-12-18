import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/dogality_markdown_viewer.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ComparisonViewerScreen extends StatelessWidget {
  const ComparisonViewerScreen({
    required this.breed1,
    required this.breed2,
    super.key,
  });
  final String breed1;
  final String breed2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$breed1 vs $breed2')),
      body: BlocProvider(
        create: (_) =>
            sl<ComparisonCubit>()
              ..generateComparison(breed1, breed2).ignore(),
        child: BlocBuilder<ComparisonCubit, ComparisonState>(
          builder: (context, state) {
            if (state is ComparisonSuccess) {
              return SingleChildScrollView(
                child: DogalityMarkdownViewer(
                  content: state.report.markdownContent,
                  padding: const EdgeInsets.all(16),
                ),
              );
            }
            if (state is ComparisonFailure) {
              return Center(child: Text(state.message));
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
