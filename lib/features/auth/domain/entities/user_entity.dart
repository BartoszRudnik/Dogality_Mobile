import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    this.isAnonymous = true,
    this.reportCredits = 0,
    this.hasUnlimitedComparisons = false,
  });
  final String id;
  final bool isAnonymous;
  final int reportCredits;
  final bool hasUnlimitedComparisons;

  static const empty = UserEntity(id: '');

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
