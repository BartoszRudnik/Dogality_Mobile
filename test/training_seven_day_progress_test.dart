import 'dart:convert';
import 'dart:io';

import 'package:dogality/features/dog_training/data/models/training_plan_model.dart';
import 'package:dogality/features/dog_training/presentation/cubit/dog_training_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every plan resumes on day 4 and reaches day 7', () async {
    final catalog =
        jsonDecode(await File('assets/json/training_plans.json').readAsString())
            as Map<String, dynamic>;
    final plans = (catalog['plans'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(TrainingPlanModel.fromJson);

    for (final plan in plans) {
      final completedThree = plan.sessions
          .take(3)
          .map((session) => session.id)
          .toList();
      final resumed = DogTrainingLoaded(
        plans: [plan],
        completedSessionIds: completedThree,
      );
      expect(resumed.completedDaysInActivePlan, 3, reason: plan.id);
      expect(resumed.nextSession?.day, 4, reason: plan.id);
      expect(resumed.activePlanCompleted, isFalse, reason: plan.id);

      final completedSix = plan.sessions
          .take(6)
          .map((session) => session.id)
          .toList();
      final nearFinish = DogTrainingLoaded(
        plans: [plan],
        completedSessionIds: completedSix,
      );
      expect(nearFinish.nextSession?.day, 7, reason: plan.id);
      expect(nearFinish.completedDaysInActivePlan, 6, reason: plan.id);

      final completed = DogTrainingLoaded(
        plans: [plan],
        completedSessionIds: plan.sessions
            .map((session) => session.id)
            .toList(),
      );
      expect(completed.completedDaysInActivePlan, 7, reason: plan.id);
      expect(completed.activePlanCompleted, isTrue, reason: plan.id);
    }
  });
}
