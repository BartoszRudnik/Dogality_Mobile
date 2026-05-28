part of 'premium_cubit.dart';

class PremiumState {
  const PremiumState({
    required this.isLoading,
    required this.status,
    this.errorMessage,
  });

  factory PremiumState.initial() {
    return const PremiumState(
      isLoading: false,
      status: PremiumStatus(
        access: PremiumAccess.unknown,
      ),
    );
  }

  final bool isLoading;
  final PremiumStatus status;
  final String? errorMessage;

  bool get hasAccess => status.isActive;

  PremiumState copyWith({
    bool? isLoading,
    PremiumStatus? status,
    String? errorMessage,
  }) {
    return PremiumState(
      isLoading: isLoading ?? this.isLoading,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}
