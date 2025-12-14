import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    this.isAnonymous = true,
    this.reportCredits = 0,
    this.hasUnlimitedComparisons = false,
    this.email = '',
  });

  final String id;
  final String email;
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
    email,
  ];
}
