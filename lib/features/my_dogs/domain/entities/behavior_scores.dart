import 'package:equatable/equatable.dart';

class BehaviorScores extends Equatable {
  const BehaviorScores({
    this.leash = 0,
    this.recall = 0,
    this.focus = 0,
    this.calm = 0,
    this.impulse = 0,
  });

  final int leash;
  final int recall;
  final int focus;
  final int calm;
  final int impulse;

  BehaviorScores copyWith({
    int? leash,
    int? recall,
    int? focus,
    int? calm,
    int? impulse,
  }) => BehaviorScores(
    leash: leash ?? this.leash,
    recall: recall ?? this.recall,
    focus: focus ?? this.focus,
    calm: calm ?? this.calm,
    impulse: impulse ?? this.impulse,
  );

  @override
  List<Object?> get props => [leash, recall, focus, calm, impulse];
}
