import 'package:dogality/features/premium/domain/entities/premium_status.dart';
import 'package:dogality/features/premium/domain/usecases/get_premium_status.dart';
import 'package:dogality/features/premium/domain/usecases/purchase_premium.dart';
import 'package:dogality/features/premium/domain/usecases/restore_premium.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

part 'premium_state.dart';

class PremiumCubit extends Cubit<PremiumState> {
  PremiumCubit({
    required GetPremiumStatus getPremiumStatus,
    required PurchasePremium purchasePremium,
    required RestorePremium restorePremium,
  }) : _getPremiumStatus = getPremiumStatus,
       _purchasePremium = purchasePremium,
       _restorePremium = restorePremium,
       super(PremiumState.initial());

  final GetPremiumStatus _getPremiumStatus;
  final PurchasePremium _purchasePremium;
  final RestorePremium _restorePremium;

  Future<void> load() async {
    emit(
      state.copyWith(
        isLoading: true,
      ),
    );

    try {
      final status = await _getPremiumStatus();

      emit(
        state.copyWith(
          isLoading: false,
          status: status,
        ),
      );
    } on Exception catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<PurchaseResult?> purchase(Package package) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final result = await _purchasePremium(package);
      try {
        final status = await _getPremiumStatus();

        emit(
          state.copyWith(isLoading: false, status: status, clearError: true),
        );
      } on Exception catch (error) {
        emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
      }
      return result;
    } on PurchasesErrorCode catch (e) {
      final isCancelled = e == PurchasesErrorCode.purchaseCancelledError;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: isCancelled ? null : e.name,
          purchaseErrorCode: isCancelled ? null : e.name,
          clearError: isCancelled,
        ),
      );
      return null;
    } on Exception catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
          purchaseErrorCode: 'store_purchase_failed',
        ),
      );
      return null;
    }
  }

  Future<void> restore() async {
    emit(state.copyWith(isLoading: true));

    try {
      await _restorePremium();
      final status = await _getPremiumStatus();

      emit(
        state.copyWith(
          isLoading: false,
          status: status,
        ),
      );
    } on Exception catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
