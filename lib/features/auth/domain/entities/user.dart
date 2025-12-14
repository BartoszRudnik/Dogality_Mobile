import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({
    required this.id,
    this.isAnonymous = true,
    this.reportCredits = 0,
    this.hasUnlimitedComparisons = false,
  });
  final String id;
  final bool isAnonymous;
  final int reportCredits;
  final bool hasUnlimitedComparisons;

  static const empty = User(id: '');

  bool get isEmpty => id.isEmpty;
  bool get isNotEmpty => id.isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    isAnonymous,
    reportCredits,
    hasUnlimitedComparisons,
  ];
}
