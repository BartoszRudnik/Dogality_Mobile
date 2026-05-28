import 'package:dogality/features/premium/domain/entities/premium_status.dart';
import 'package:dogality/features/premium/domain/usecases/get_premium_status.dart';
import 'package:dogality/features/premium/domain/usecases/purchase_premium.dart';
import 'package:dogality/features/premium/domain/usecases/restore_premium.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'premium_state.dart';

class MyDogsPremiumCubit extends Cubit<PremiumState> {
  MyDogsPremiumCubit({
    required GetPremiumStatus getMyDogsPremiumStatus,
    required PurchasePremium purchaseMyDogsPremium,
    required RestorePremium restoreMyDogsPremium,
  }) : _getMyDogsPremiumStatus = getMyDogsPremiumStatus,
       _purchaseMyDogsPremium = purchaseMyDogsPremium,
       _restoreMyDogsPremium = restoreMyDogsPremium,
       super(PremiumState.initial());

  final GetPremiumStatus _getMyDogsPremiumStatus;
  final PurchasePremium _purchaseMyDogsPremium;
  final RestorePremium _restoreMyDogsPremium;

  Future<void> load() async {
    emit(
      state.copyWith(
        isLoading: true,
      ),
    );

    try {
      final status = await _getMyDogsPremiumStatus();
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

  Future<void> purchase() async {
    emit(state.copyWith(isLoading: true));

    try {
      await _purchaseMyDogsPremium();
      final status = await _getMyDogsPremiumStatus();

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
      await _restoreMyDogsPremium();
      final status = await _getMyDogsPremiumStatus();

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
