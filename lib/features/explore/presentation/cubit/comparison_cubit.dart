import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/explore/data/models/comparison_result_model.dart';
import 'package:dogality/features/explore/domain/repositories/comparison_repository.dart';
import 'package:dogality/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'comparison_state.dart';

class ComparisonCubit extends Cubit<ComparisonState> {
  ComparisonCubit({
    required ComparisonRepository comparisonRepository,
    required WalletRepository walletRepository,
  }) : _walletRepository = walletRepository,
       _comparisonRepository = comparisonRepository,
       super(ComparisonInitial());

  final ComparisonRepository _comparisonRepository;
  final WalletRepository _walletRepository;

  Future<void> generateComparison(String breed1, String breed2) async {
    final hasAccess = await _walletRepository.hasAccessToAiFeature();

    if (!hasAccess) {
      emit(const ComparisonPremiumRequired());
      return;
    }

    emit(ComparisonLoading());

    final result = await _comparisonRepository.getComparison(
      breed1,
      breed2,
    );

    switch (result) {
      case Success(value: final report):
        if (report.source == 'openai') {
          await _walletRepository.consumeCredit();
        }

        emit(ComparisonSuccess(report: report));

      case Failure(error: final failure):
        emit(ComparisonFailure(message: failure.message));
    }
  }
}
