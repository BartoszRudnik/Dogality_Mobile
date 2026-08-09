part of 'comparison_cubit.dart';

sealed class ComparisonState extends Equatable {
  const ComparisonState();
  @override
  List<Object?> get props => [];
}

final class ComparisonInitial extends ComparisonState {}

final class ComparisonLoading extends ComparisonState {
  const ComparisonLoading({this.isPostPurchase = false});

  final bool isPostPurchase;

  @override
  List<Object?> get props => [isPostPurchase];
}

final class ComparisonSuccess extends ComparisonState {
  const ComparisonSuccess({required this.report});

  final ComparisonResultModel report;

  @override
  List<Object?> get props => [report];
}

final class ComparisonFailure extends ComparisonState {
  const ComparisonFailure({required this.message});
  final String message;

  @override
  List<Object?> get props => [message];
}

final class ComparisonPremiumRequired extends ComparisonState {
  const ComparisonPremiumRequired();

  @override
  List<Object?> get props => [];
}

final class ComparisonAccountRequired extends ComparisonState {
  const ComparisonAccountRequired();

  @override
  List<Object?> get props => [];
}

final class ComparisonAvailable extends ComparisonState {
  const ComparisonAvailable({required this.report});

  final ComparisonResultModel report;

  @override
  List<Object?> get props => [report];
}
