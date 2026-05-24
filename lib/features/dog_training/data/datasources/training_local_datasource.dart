import 'dart:convert';

import 'package:dogality/features/dog_training/data/models/training_plan_model.dart';
import 'package:flutter/services.dart';

abstract class TrainingLocalDataSource {
  Future<List<TrainingPlanModel>> getTrainingPlans();
}

class TrainingLocalDataSourceImpl implements TrainingLocalDataSource {
  const TrainingLocalDataSourceImpl();

  static const _assetPath = 'assets/json/training_plans.json';

  @override
  Future<List<TrainingPlanModel>> getTrainingPlans() async {
    final raw = await rootBundle.loadString(_assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final plans = decoded['plans'] as List? ?? [];

    return plans.map((e) => TrainingPlanModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
