import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:dogality/features/dog_training/presentation/cubit/training_session_cubit.dart';
import 'package:dogality/features/dog_training/presentation/screen/training_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TrainingSessionPage extends StatelessWidget {
  const TrainingSessionPage({
    required this.title,
    required this.session,
    super.key,
  });

  final String title;
  final TrainingSession session;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TrainingSessionCubit>(
      create: (context) => sl<TrainingSessionCubit>(
        param1: session,
        param2: session.id,
      ),
      child: TrainingSessionScreen(
        title: title,
        session: session,
      ),
    );
  }
}
