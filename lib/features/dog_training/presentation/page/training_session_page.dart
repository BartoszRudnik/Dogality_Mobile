import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:dogality/features/dog_training/presentation/cubit/training_session_cubit.dart';
import 'package:dogality/features/dog_training/presentation/screen/training_session_screen.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TrainingSessionPage extends StatelessWidget {
  const TrainingSessionPage({
    required this.title,
    required this.session,
    required this.dogProfile,
    required this.planCategory,
    required this.planId,
    required this.isFree,
    this.isPreview = false,
    super.key,
  });

  final String title;
  final TrainingSession session;
  final DogProfile dogProfile;
  final String planCategory;
  final String planId;
  final bool isFree;
  final bool isPreview;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TrainingSessionCubit>(
      create: (context) => sl<TrainingSessionCubit>(
        param1: session,
        param2: dogProfile,
      ),
      child: TrainingSessionScreen(
        title: title,
        session: session,
        planCategory: planCategory,
        planId: planId,
        isFree: isFree,
        dog: dogProfile,
        isPreview: isPreview,
      ),
    );
  }
}
