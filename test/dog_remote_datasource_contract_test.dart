// Mock the plugin's Firestore types to test the production snapshot mapping.
// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/my_dogs/data/datasource/dog_remote_datasource.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Firestore extends Mock implements FirebaseFirestore {}

class _Collection extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

class _Document extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

class _Query extends Mock implements Query<Map<String, dynamic>> {}

class _QuerySnapshot extends Mock
    implements QuerySnapshot<Map<String, dynamic>> {}

class _DogSnapshot extends Mock
    implements QueryDocumentSnapshot<Map<String, dynamic>> {}

class _Storage extends Mock implements FirebaseStorage {}

class _Functions extends Mock implements FirebaseFunctions {}

class _Callable extends Mock implements HttpsCallable {}

class _Response extends Mock
    implements HttpsCallableResult<Map<String, dynamic>> {}

void main() {
  late _Firestore firestore;
  late _Storage storage;
  late _Functions functions;
  late _Callable callable;
  late _Response response;
  late DogRemoteDataSourceImpl datasource;
  Map<String, dynamic>? sent;

  setUp(() {
    firestore = _Firestore();
    storage = _Storage();
    functions = _Functions();
    callable = _Callable();
    response = _Response();
    sent = null;
    when(() => functions.httpsCallable(any())).thenReturn(callable);
    when(
      () => callable.call<Map<String, dynamic>>(any<Map<String, dynamic>>()),
    ).thenAnswer((call) {
      sent = Map<String, dynamic>.from(call.positionalArguments.single as Map);
      return Future.value(response);
    });
    datasource = DogRemoteDataSourceImpl(
      firestore: firestore,
      storage: storage,
      functions: functions,
    );
  });

  DogProfile profile(String id) => DogProfile(
    id: id,
    userId: 'owner-1',
    breedId: 'mixed_breed',
    breedName: 'Mixed breed',
    name: 'Luna',
    createdAt: DateTime(2026),
    breedImageEndpointUrl: '',
    approximateAge: 'adult',
    trainingFocus: 'recall',
    ownerExperience: 'some',
    dailyTrainingMinutes: 10,
    homeEnvironment: 'apartment',
    xp: 50,
    completedSessionIds: const ['recall_001'],
  );

  test(
    'the profile list loads legacy dogs saved without a breed image',
    () async {
      final users = _Collection();
      final owner = _Document();
      final dogs = _Collection();
      final query = _Query();
      final snapshot = _QuerySnapshot();
      final modern = _DogSnapshot();
      final legacy = _DogSnapshot();
      final createdAt = DateTime(2026);
      final legacyData = {
        'userId': 'owner-1',
        'breedId': 'beagle',
        'breedName': 'Beagle',
        'name': 'Luna',
        'createdAt': Timestamp.fromDate(createdAt),
        'photoUrl': 'https://example.test/profile.jpg',
        'xp': 50,
        'completedSessionIds': ['recall_001'],
      };
      const breedImageUrl = 'https://example.test/beagle.jpg';
      when(() => firestore.collection('users')).thenReturn(users);
      when(() => users.doc('owner-1')).thenReturn(owner);
      when(() => owner.collection('dogs')).thenReturn(dogs);
      when(() => dogs.orderBy('createdAt', descending: true)).thenReturn(query);
      when(query.snapshots).thenAnswer((_) => Stream.value(snapshot));
      when(() => snapshot.docs).thenReturn([modern, legacy]);
      when(() => modern.id).thenReturn('modern-dog');
      when(modern.data).thenReturn({
        ...legacyData,
        'name': 'Max',
        'breedImageEndpointUrl': breedImageUrl,
      });
      when(() => legacy.id).thenReturn('legacy-dog');
      when(legacy.data).thenReturn(legacyData);

      final result = await datasource.watchDogProfiles(userId: 'owner-1').first;

      expect(result.map((dog) => dog.id), ['modern-dog', 'legacy-dog']);
      expect(result.first.breedImageEndpointUrl, breedImageUrl);
      expect(result.last.breedImageEndpointUrl, isEmpty);
      expect(result.last.photoUrl, 'https://example.test/profile.jpg');
      expect(result.last.createdAt, createdAt);
      expect(result.last.completedSessionIds, ['recall_001']);
      expect(result.last.xp, 50);
    },
  );

  for (final id in ['', 'existing-dog-123']) {
    test('1.13 ${id.isEmpty ? 'create' : 'edit'} uses callable only', () async {
      when(() => response.data).thenReturn({
        'dogId': id.isEmpty ? 'request-123456' : id,
        'createdAtMs': DateTime(2026).millisecondsSinceEpoch,
        'replayed': false,
      });
      final result = await datasource.saveDogProfile(
        profile(id),
        requestId: 'request-123456',
      );

      expect(sent, {
        'requestId': 'request-123456',
        if (id.isNotEmpty) 'dogId': id,
        'profile': {
          'breedId': 'mixed_breed',
          'breedName': 'Mixed breed',
          'name': 'Luna',
          'breedImageEndpointUrl': '',
          'birthDateMs': null,
          'approximateAge': 'adult',
          'matchPercent': null,
          'quizSessionId': null,
          'trainingFocus': 'recall',
          'isConsidering': false,
          'ownerExperience': 'some',
          'dailyTrainingMinutes': 10,
          'homeEnvironment': 'apartment',
        },
      });
      expect(result.id, id.isEmpty ? 'request-123456' : id);
      expect(result.completedSessionIds, ['recall_001']);
      expect(result.xp, 50);
      verify(() => functions.httpsCallable('saveMyDogProfile')).called(1);
      verifyZeroInteractions(firestore);
      verifyZeroInteractions(storage);
    });
  }

  test(
    '1.13 completion includes planId and decodes a zero-XP replay',
    () async {
      when(() => response.data).thenReturn({
        'xpGained': 0,
        'newStreak': 2,
        'newXp': 50,
        'leveledUp': false,
        'scoreKey': null,
        'newScore': null,
      });
      final result = await datasource.completeSession(
        userId: 'owner-1',
        dogId: 'existing-dog-123',
        sessionId: 'recall_001',
        planCategory: 'recall',
        planId: 'recall_basic',
      );
      expect(sent, {
        'dogId': 'existing-dog-123',
        'sessionId': 'recall_001',
        'planCategory': 'recall',
        'planId': 'recall_basic',
      });
      expect(result.xpGained, 0);
      expect(result.newXp, 50);
      expect(result.newStreak, 2);
      expect(result.scoreKey, isNull);
      verify(
        () => functions.httpsCallable('completeDogTrainingSession'),
      ).called(1);
      verifyZeroInteractions(firestore);
      verifyZeroInteractions(storage);
    },
  );
}
