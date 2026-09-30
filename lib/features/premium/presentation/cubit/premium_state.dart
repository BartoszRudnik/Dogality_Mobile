part of 'premium_cubit.dart';

class PremiumState {
  const PremiumState({
    required this.isLoading,
    required this.status,
    this.errorMessage,
    this.purchaseErrorCode,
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
  final String? purchaseErrorCode;

  bool get hasAccess => status.isActive;

  PremiumState copyWith({
    bool? isLoading,
    PremiumStatus? status,
    String? errorMessage,
    String? purchaseErrorCode,
    bool clearError = false,
  }) {
    return PremiumState(
      isLoading: isLoading ?? this.isLoading,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      purchaseErrorCode: clearError
          ? null
          : purchaseErrorCode ?? this.purchaseErrorCode,
    );
  }
}
