import 'package:dogality/features/premium/domain/entities/premium_status.dart';
import 'package:dogality/features/premium/domain/repositories/premium_repository.dart';
import 'package:dogality/features/premium/domain/usecases/get_premium_status.dart';
import 'package:dogality/features/premium/domain/usecases/purchase_premium.dart';
import 'package:dogality/features/premium/domain/usecases/restore_premium.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class _MockPremiumRepository extends Mock implements PremiumRepository {}

class _MockPackage extends Mock implements Package {}

class _MockPurchaseResult extends Mock implements PurchaseResult {}

void main() {
  late _MockPremiumRepository repository;
  late PremiumCubit cubit;
  late _MockPackage package;
  late _MockPurchaseResult purchaseResult;

  setUp(() {
    repository = _MockPremiumRepository();
    package = _MockPackage();
    purchaseResult = _MockPurchaseResult();
    cubit = PremiumCubit(
      getPremiumStatus: GetPremiumStatus(repository: repository),
      purchasePremium: PurchasePremium(repository: repository),
      restorePremium: RestorePremium(repository: repository),
    );
  });

  tearDown(() async => cubit.close());

  test('loading an existing entitlement is not a store purchase', () async {
    when(() => repository.getStatus()).thenAnswer(
      (_) async => const PremiumStatus(access: PremiumAccess.active),
    );

    await cubit.load();

    expect(cubit.state.hasAccess, isTrue);
    verifyNever(() => repository.purchase(package));
  });

  test('store success remains a success when status refresh fails', () async {
    when(() => repository.purchase(package)).thenAnswer(
      (_) async => purchaseResult,
    );
    when(() => repository.getStatus()).thenThrow(Exception('offline'));

    final result = await cubit.purchase(package);

    expect(result, same(purchaseResult));
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.errorMessage, isNotNull);
    verify(() => repository.purchase(package)).called(1);
  });

  test('failed store purchase returns no transaction', () async {
    when(() => repository.purchase(package)).thenThrow(Exception('cancelled'));

    final result = await cubit.purchase(package);

    expect(result, isNull);
    expect(cubit.state.hasAccess, isFalse);
    expect(cubit.state.purchaseErrorCode, 'store_purchase_failed');
  });

  test('cancelled purchase is not counted as a failure', () async {
    when(() => repository.purchase(package)).thenThrow(
      PurchasesErrorCode.purchaseCancelledError,
    );

    final result = await cubit.purchase(package);

    expect(result, isNull);
    expect(cubit.state.purchaseErrorCode, isNull);
    expect(cubit.state.errorMessage, isNull);
  });
}
