import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/my_dogs/data/datasource/dog_remote_datasource.dart';
import 'package:dogality/features/my_dogs/data/repository/dog_profile_repository_impl.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDogRemoteDataSource extends Mock implements DogRemoteDataSource {}

void main() {
  final profile = DogProfile(
    id: '',
    userId: 'owner-1',
    breedId: 'breed-1',
    breedName: 'Breed',
    name: 'Luna',
    createdAt: DateTime(2026),
    breedImageEndpointUrl: '',
  );

  test('stable request ID is sent through to the backend', () async {
    final dataSource = _MockDogRemoteDataSource();
    when(
      () => dataSource.saveDogProfile(
        profile,
        requestId: 'request-123',
      ),
    ).thenAnswer((_) async => profile);
    final repository = DogProfileRepositoryImpl(
      dogRemoteDataSource: dataSource,
    );

    final result = await repository.saveDogProfile(
      profile,
      requestId: 'request-123',
    );

    expect(result, isA<Success<DogProfile, AppFailure>>());
    verify(
      () => dataSource.saveDogProfile(profile, requestId: 'request-123'),
    ).called(1);
  });

  test('only a structured Premium denial becomes a quota failure', () async {
    final dataSource = _MockDogRemoteDataSource();
    when(
      () => dataSource.saveDogProfile(profile, requestId: 'request-123'),
    ).thenThrow(
      FirebaseFunctionsException(
        code: 'failed-precondition',
        message: 'Purchase confirmation pending',
        details: const <String, Object>{'reason': 'premium_required'},
      ),
    );
    final repository = DogProfileRepositoryImpl(
      dogRemoteDataSource: dataSource,
    );

    final result = await repository.saveDogProfile(
      profile,
      requestId: 'request-123',
    );

    expect(result, isA<Failure<DogProfile, AppFailure>>());
    expect(
      (result as Failure<DogProfile, AppFailure>).error,
      isA<QuotaFailure>(),
    );
  });
}
