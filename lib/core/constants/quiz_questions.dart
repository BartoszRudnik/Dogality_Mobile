import 'package:flutter/material.dart';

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
    'title': 'How tolerant are your neighbors to noise?',
    'type': QuestionType.singleChoice,
    'options': [
      {
        'label': 'Thin walls / Strict silence',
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
];
