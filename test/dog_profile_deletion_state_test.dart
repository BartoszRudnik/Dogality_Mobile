import 'dart:async';

import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/usecases/delete_dog_profie.dart';
import 'package:dogality/features/my_dogs/domain/usecases/save_dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/usecases/upload_dog_photo.dart';
import 'package:dogality/features/my_dogs/domain/usecases/watch_dog_profiles.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Watch extends Mock implements WatchDogProfiles {}

class _Delete extends Mock implements DeleteDogProfile {}

class _Save extends Mock implements SaveDogProfile {}

class _Upload extends Mock implements UploadDogPhoto {}

class _Breeds extends Mock implements BreedsRepository {}

class _Analytics extends Mock implements AnalyticsService {}

void main() {
  final dog = DogProfile(
    id: 'dog',
    userId: 'owner',
    breedId: 'mixed',
    breedName: 'Mixed',
    name: 'Luna',
    createdAt: DateTime(2026),
    breedImageEndpointUrl: '',
  );
  late StreamController<List<DogProfile>> snapshots;
  late Completer<Result<void, AppFailure>> acknowledgement;
  late DogProfileCubit cubit;
  late _Delete delete;
  setUp(() async {
    snapshots = StreamController<List<DogProfile>>();
    acknowledgement = Completer<Result<void, AppFailure>>();
    final watch = _Watch();
    delete = _Delete();
    when(() => watch('owner')).thenAnswer((_) => snapshots.stream);
    when(
      () => delete('owner', 'dog'),
    ).thenAnswer((_) => acknowledgement.future);
    cubit = DogProfileCubit(
      watchDogProfiles: watch,
      deleteDogProfile: delete,
      saveDogProfile: _Save(),
      uploadDogPhoto: _Upload(),
      breedsRepository: _Breeds(),
      analyticsService: _Analytics(),
    );
    await cubit.watchProfiles('owner');
    final initial = cubit.stream.first;
    snapshots.add([dog]);
    await initial;
  });
  tearDown(() async {
    await cubit.close();
    await snapshots.close();
  });

  test(
    'optimistic snapshot cannot close the profile before backend confirmation',
    () async {
      final operation = cubit.deleteDog('owner', 'dog');
      snapshots.add([]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<DogProfileDeleting>());
      expect((cubit.state as DogProfileDeleting).dogs, [dog]);
      expect(await cubit.deleteDog('owner', 'dog'), isFalse);
      verify(() => delete('owner', 'dog')).called(1);
      acknowledgement.complete(const Success(null));
      expect(await operation, isTrue);
      expect((cubit.state as DogProfileLoaded).dogs, isEmpty);
    },
  );
  test('failed deletion restores the profile and permits retry', () async {
    final operation = cubit.deleteDog('owner', 'dog');
    snapshots.add([]);
    await Future<void>.delayed(Duration.zero);
    acknowledgement.complete(const Failure(NetworkFailure()));
    expect(await operation, isFalse);
    expect((cubit.state as DogProfileLoaded).dogs, [dog]);
    when(
      () => delete('owner', 'dog'),
    ).thenAnswer((_) async => const Success(null));
    expect(await cubit.deleteDog('owner', 'dog'), isTrue);
  });
  test(
    'completion after leaving the feature never emits into a closed cubit',
    () async {
      final operation = cubit.deleteDog('owner', 'dog');
      await cubit.close();
      acknowledgement.complete(const Success(null));
      expect(await operation, isTrue);
    },
  );
}
