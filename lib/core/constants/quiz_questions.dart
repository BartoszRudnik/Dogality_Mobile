import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class QuestionType {
  static const String singleChoice = 'single_choice';
  static const String slider = 'slider';
  static const String multipleChoice = 'multiple_choice';
}

final List<Map<String, dynamic>> quizQuestions = [
  {
    'id': 'living_space',
    'title': 'Where will your dog live?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Cozy Apartment',
        'value': 1,
        'icon': Icons.apartment_rounded,
      },
      {
        'label': 'House with Small Yard',
        'value': 3,
        'icon': Icons.home_rounded,
      },
      {
        'label': 'House with Large Garden / Farm',
        'value': 5,
        'icon': Icons.landscape_rounded,
      },
    ],
  },
  {
    'id': 'dog_size',
    'title': 'What size of dog do you prefer?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Small / "Lap dog" (<10kg)',
        'value': 1,
        'icon': Icons.cruelty_free_rounded,
      },
      {
        'label': 'Medium (10-25kg)',
        'value': 3,
        'icon': Icons.pets_rounded,
      },
      {
        'label': 'Large / Giant (25kg+)',
        'value': 5,
        'icon': Icons.shield_rounded,
      },
    ],
  },
  {
    'id': 'activity_level',
    'title': 'How active are you on weekends?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Netflix & Chill (Low Activity)',
        'value': 1,
        'icon': Icons.tv_rounded,
      },
      {
        'label': 'Casual Walks (Moderate)',
        'value': 3,
        'icon': Icons.directions_walk_rounded,
      },
      {
        'label': 'Hiking / Running (High Activity)',
        'value': 5,
        'icon': Icons.directions_run_rounded,
      },
    ],
  },
  {
    'id': 'experience',
    'title': 'What is your experience with dogs?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'First-time Owner',
        'value': 1,
        'icon': Icons.sentiment_satisfied_rounded,
      },
      {
        'label': 'I had a dog before',
        'value': 3,
        'icon': Icons.pets_rounded,
      },
      {
        'label': 'Experienced / Trainer',
        'value': 5,
        'icon': Icons.star_rounded,
      },
    ],
  },
  {
    'id': 'time_commitment',
    'title': 'How long will the dog stay alone daily?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Always with me (WFH)',
        'value': 1,
        'icon': Icons.laptop_mac_rounded,
      },
      {
        'label': 'Few hours (4-6h)',
        'value': 3,
        'icon': Icons.access_time_rounded,
      },
      {
        'label': 'Full work day (8h+)',
        'value': 5,
        'icon': Icons.work_rounded,
      },
    ],
  },
  {
    'id': 'trainability_preference',
    'title': 'What is your training expectation?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Eager to please (Easy training)',
        'value': 5,
        'icon': Icons.school_rounded,
      },
      {
        'label': 'Independent thinker (Challenge accepted)',
        'value': 1,
        'icon': Icons.lightbulb_rounded,
      },
    ],
  },
  {
    'id': 'kids',
    'title': 'Are there small children at home?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Yes, toddlers/babies',
        'value': true,
        'icon': Icons.child_care_rounded,
      },
      {
        'label': 'No / Older kids only',
        'value': false,
        'icon': Icons.person_off_rounded,
      },
    ],
  },
  {
    'id': 'climate',
    'title': 'What describes your local weather best?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Mostly Hot / Sunny',
        'value': 1,
        'icon': Icons.wb_sunny_rounded,
      },
      {
        'label': 'Moderate / Variable',
        'value': 3,
        'icon': Icons.cloud_rounded,
      },
      {
        'label': 'Cold / Snowy Winters',
        'value': 5,
        'icon': Icons.ac_unit_rounded,
      },
    ],
  },
  {
    'id': 'barking',
    'title': 'How important is a quiet dog to you?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Very important - I need a quiet breed',
        'value': 1,
        'icon': Icons.volume_mute_rounded,
      },
      {
        'label': 'Noise is okay',
        'value': 5,
        'icon': Icons.volume_up_rounded,
      },
    ],
  },
  {
    'id': 'grooming',
    'title': 'How much time for brushing/grooming?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Minimal (Wash & Go)',
        'value': 1,
        'icon': Icons.content_cut_rounded,
      },
      {
        'label': 'I can brush daily / Visit groomer',
        'value': 5,
        'icon': Icons.brush_rounded,
      },
    ],
  },
  {
    'id': 'hypoallergenic',
    'title': 'Any allergies or shedding concerns?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Yes - I need a low-shedding / hypoallergenic breed',
        'value': true,
        'icon': Icons.air_rounded,
      },
      {
        'label': 'No - shedding is fine',
        'value': false,
        'icon': Icons.check_circle_outline_rounded,
      },
    ],
  },
  {
    'id': 'budget',
    'title': 'Monthly budget for food & vet?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Budget-friendly (Small dog/Healthy)',
        'value': 1,
        'icon': Icons.savings_rounded,
      },
      {
        'label': 'Flexible / High budget',
        'value': 5,
        'icon': Icons.attach_money_rounded,
      },
    ],
  },
  {
    'id': 'dog_role',
    'title': 'What is the main role for your dog?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Companion / Cuddler',
        'value': 1,
        'icon': Icons.favorite_rounded,
      },
      {
        'label': 'Both - active companion and family dog',
        'value': 3,
        'icon': Icons.group_rounded,
      },
      {
        'label': 'Active Partner / Guard Dog',
        'value': 5,
        'icon': Icons.security_rounded,
      },
    ],
  },
];

/// Keeps matching values and question IDs stable while replacing only content
/// shown to the user. An invalid or unavailable catalog always falls back to
/// the English source, so a language change cannot break the quiz.
Future<List<Map<String, dynamic>>> loadLocalizedQuizQuestions(
  String locale,
) async {
  if (locale == 'en') return quizQuestions;

  try {
    final raw = await rootBundle.loadString('assets/i18n/quiz/$locale.json');
    final catalog = Map<String, dynamic>.from(jsonDecode(raw) as Map);

    return quizQuestions.map((question) {
      final localized = catalog[question['id']];
      if (localized is! Map) return question;

      final translated = Map<String, dynamic>.from(localized);
      final merged = Map<String, dynamic>.from(question);
      final title = translated['title'];
      if (title is String && title.trim().isNotEmpty) merged['title'] = title;

      final translatedOptions = translated['options'];
      if (translatedOptions is! Map) return merged;
      merged['options'] = (question['options'] as List).map((option) {
        final source = Map<String, dynamic>.from(option as Map);
        final label = translatedOptions[source['value'].toString()];
        if (label is String && label.trim().isNotEmpty) {
          source['label'] = label;
        }
        return source;
      }).toList();
      return merged;
    }).toList();
  } on Object {
    return quizQuestions;
  }
}
