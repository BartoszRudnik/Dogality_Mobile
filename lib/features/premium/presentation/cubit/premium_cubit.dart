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

  Future<void> purchase(Package package) async {
    emit(state.copyWith(isLoading: true));

    try {
      await _purchasePremium(package);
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
