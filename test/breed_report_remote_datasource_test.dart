// Firebase plugin APIs are sealed, while mocktail needs interface mocks here.
// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/breed_report/data/datasources/breed_report_remote_datasource.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _MockFunctions extends Mock implements FirebaseFunctions {}

class _MockFirestore extends Mock implements FirebaseFirestore {}

class _MockCollectionReference extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

class _MockDocumentReference extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

class _MockDocumentSnapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  const breedId = 'norwich-terrier';
  const report = {'markdown': '# Norwich Terrier plan'};

  late _MockAuth auth;
  late _MockFirestore firestore;
  late _MockCollectionReference users;
  late _MockCollectionReference reports;
  late _MockDocumentReference userDocument;
  late _MockDocumentReference reportDocument;
  late _MockDocumentSnapshot reportSnapshot;
  late BreedReportRemoteDatasource datasource;

  setUp(() {
    auth = _MockAuth();
    firestore = _MockFirestore();
    users = _MockCollectionReference();
    reports = _MockCollectionReference();
    userDocument = _MockDocumentReference();
    reportDocument = _MockDocumentReference();
    reportSnapshot = _MockDocumentSnapshot();
    datasource = BreedReportRemoteDatasource(
      auth: auth,
      firestore: firestore,
      functions: _MockFunctions(),
      contentLanguageCode: () => 'en',
    );
  });

  void arrangeUserReport({
    required String userId,
    required bool exists,
  }) {
    final user = _MockUser();
    when(() => user.uid).thenReturn(userId);
    when(() => auth.currentUser).thenReturn(user);
    when(() => firestore.collection('users')).thenReturn(users);
    when(() => users.doc(userId)).thenReturn(userDocument);
    when(() => userDocument.collection('unlocked_reports')).thenReturn(reports);
    when(() => reports.doc(breedId)).thenReturn(reportDocument);
    when(() => reportDocument.get()).thenAnswer((_) async => reportSnapshot);
    when(() => reportSnapshot.exists).thenReturn(exists);
    if (exists) {
      when(() => reportSnapshot.data()).thenReturn(report);
    }
  }

  test(
    "returns the owner's report for a breed regardless of quiz profile",
    () async {
      arrangeUserReport(userId: 'user-a', exists: true);
      const personalization = BreedReportPersonalization(
        userAnswers: {'activity_level': 3},
        matchPercentage: 100,
        matchReasons: ['Perfect energy match'],
        warnings: [],
      );

      final result = await datasource.fetchExistingBreedReport(
        breedId: breedId,
        personalization: personalization,
      );

      expect(result, report);
      verify(() => reports.doc(breedId)).called(1);
      verifyNever(() => firestore.collection('breed_reports'));
    },
  );

  test(
    "does not return another user's report from the global cache",
    () async {
      arrangeUserReport(userId: 'user-b', exists: false);

      final result = await datasource.fetchExistingBreedReport(
        breedId: breedId,
      );

      expect(result, isNull);
      verify(() => reports.doc(breedId)).called(1);
      verifyNever(() => firestore.collection('breed_reports'));
    },
  );

  test(
    'does not treat a failed entitlement lookup as a missing report',
    () async {
      arrangeUserReport(userId: 'user-a', exists: true);
      when(() => reportDocument.get()).thenThrow(Exception('offline'));

      await expectLater(
        datasource.fetchExistingBreedReport(breedId: breedId),
        throwsException,
      );
    },
  );
}
