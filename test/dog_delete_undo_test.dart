import 'dart:async';

import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/utils/confirm_delete.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Dogs extends Mock implements DogProfileCubit {}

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
  late _Dogs cubit;
  setUp(() {
    cubit = _Dogs();
    when(() => cubit.state).thenReturn(DogProfileLoaded(dogs: [dog]));
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.isClosed).thenReturn(false);
    when(() => cubit.deleteDog('owner', 'dog')).thenAnswer((_) async => true);
  });

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<DogProfileCubit>.value(
        value: cubit,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(accessibleNavigation: true),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => confirmDelete(context, dog),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets(
    'deletion uses five-second deadline even when action snackbar persists',
    (tester) async {
      await open(tester);
      await tester.pump(const Duration(seconds: 4));
      verifyNever(() => cubit.deleteDog('owner', 'dog'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      verify(() => cubit.deleteDog('owner', 'dog')).called(1);
    },
  );
  testWidgets('Undo cancels the scheduled deletion', (tester) async {
    await open(tester);
    await tester.tap(find.text('UNDO'));
    await tester.pump(const Duration(seconds: 6));
    verifyNever(() => cubit.deleteDog('owner', 'dog'));
  });
  testWidgets('failed deletion is communicated instead of claiming success', (
    tester,
  ) async {
    when(() => cubit.deleteDog('owner', 'dog')).thenAnswer((_) async => false);
    await open(tester);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(
      find.text('We couldn’t delete this profile. Please try again.'),
      findsOneWidget,
    );
  });
}
