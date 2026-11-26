// Mock the plugin's Firestore types to test the production snapshot mapping.
// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/my_dogs/data/datasource/dog_remote_datasource.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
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

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _AppCheck extends Mock implements FirebaseAppCheck {}

class _Crashlytics extends Mock implements FirebaseCrashlytics {}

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
  late _Auth auth;
  late _AppCheck appCheck;
  late _Crashlytics crashlytics;
  late DogRemoteDataSourceImpl datasource;
  Map<String, dynamic>? sent;

  setUp(() {
    firestore = _Firestore();
    storage = _Storage();
    functions = _Functions();
    callable = _Callable();
    response = _Response();
    auth = _Auth();
    appCheck = _AppCheck();
    crashlytics = _Crashlytics();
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
      auth: auth,
      appCheck: appCheck,
      crashlytics: crashlytics,
    );
  });

  _Query dogListQuery() {
    final users = _Collection();
    final owner = _Document();
    final dogs = _Collection();
    final query = _Query();
    when(() => firestore.collection('users')).thenReturn(users);
    when(() => users.doc('owner-1')).thenReturn(owner);
    when(() => owner.collection('dogs')).thenReturn(dogs);
    when(() => dogs.orderBy('createdAt', descending: true)).thenReturn(query);
    return query;
  }

  _User mockCurrentOwner() {
    final user = _User();
    when(() => user.uid).thenReturn('owner-1');
    when(() => auth.currentUser).thenReturn(user);
    when(() => appCheck.getToken(true)).thenAnswer((_) async => 'app-check');
    when(() => user.getIdToken(true)).thenAnswer((_) async => 'auth');
    return user;
  }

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
      final query = dogListQuery();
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

  test(
    'a denied profile refresh keeps the cache while credentials renew',
    () async {
      final query = dogListQuery();
      final user = mockCurrentOwner();
      final cache = _QuerySnapshot();
      final server = _QuerySnapshot();
      final dog = _DogSnapshot();
      final denied = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
      when(() => cache.docs).thenReturn([dog]);
      when(() => server.docs).thenReturn([dog]);
      when(() => dog.id).thenReturn('server-dog');
      when(dog.data).thenReturn({
        'userId': 'owner-1',
        'breedId': 'beagle',
        'breedName': 'Beagle',
        'name': 'Luna',
        'createdAt': Timestamp.fromDate(DateTime(2026)),
      });
      var attempts = 0;
      when(query.snapshots).thenAnswer((_) async* {
        if (++attempts == 1) {
          yield cache;
          throw denied;
        }
        yield server;
      });

      final snapshots = await datasource
          .watchDogProfiles(userId: 'owner-1')
          .toList();

      expect(snapshots.first.single.id, 'server-dog');
      expect(snapshots.last.single.id, 'server-dog');
      verifyInOrder([
        () => appCheck.getToken(true),
        () => user.getIdToken(true),
      ]);
      verify(query.snapshots).called(2);
      verifyZeroInteractions(crashlytics);
    },
  );

  test('a second rejection stops and logs only the Firestore code', () async {
    final query = dogListQuery();
    mockCurrentOwner();
    final denied = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'permission-denied',
      message: 'Private document path',
    );
    when(query.snapshots).thenAnswer((_) => Stream.error(denied));
    when(
      () => crashlytics.recordError(
        'permission-denied',
        any(),
        reason: 'My Dogs profile read',
      ),
    ).thenAnswer((_) async {});

    await expectLater(
      datasource.watchDogProfiles(userId: 'owner-1'),
      emitsInOrder([emitsError(same(denied)), emitsDone]),
    );

    verify(query.snapshots).called(2);
    verify(() => appCheck.getToken(true)).called(1);
    verify(
      () => crashlytics.recordError(
        'permission-denied',
        any(),
        reason: 'My Dogs profile read',
      ),
    ).called(1);
    verifyNoMoreInteractions(crashlytics);
  });

  test('changing accounts during App Check refresh stops the retry', () async {
    final query = dogListQuery();
    final originalUser = mockCurrentOwner();
    final newUser = _User();
    when(() => newUser.uid).thenReturn('owner-2');
    when(() => appCheck.getToken(true)).thenAnswer((_) async {
      when(() => auth.currentUser).thenReturn(newUser);
      return 'app-check';
    });
    final rejected = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unauthenticated',
    );
    when(query.snapshots).thenAnswer((_) => Stream.error(rejected));
    when(
      () => crashlytics.recordError(
        'unauthenticated',
        any(),
        reason: 'My Dogs profile read',
      ),
    ).thenAnswer((_) async {});

    await expectLater(
      datasource.watchDogProfiles(userId: 'owner-1'),
      emitsInOrder([emitsError(same(rejected)), emitsDone]),
    );

    verify(query.snapshots).called(1);
    verifyNever(() => originalUser.getIdToken(true));
  });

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
