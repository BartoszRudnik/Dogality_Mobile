import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/auth/domain/entities/user_entity.dart';
import 'package:dogality/features/auth/domain/repositories/auth_repository.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/widgets/explore_screen_sliver_app_bar.dart';
import 'package:dogality/features/home/presentation/page/home_page.dart';
import 'package:dogality/features/locale/domain/app_locale.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/page/my_dogs_page.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz/presentation/screens/quiz_screen.dart';
import 'package:dogality/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

void main() {
  setUp(() => HydratedBloc.storage = _InMemoryStorage());

  testWidgets('Spanish home actions fit a narrow screen with large text', (
    tester,
  ) async {
    _setPhoneSize(tester, 320, 568);
    await tester.pumpWidget(
      _localizedApp(
        locale: 'es',
        textScale: 1.5,
        child: const HomePage(),
      ),
    );
    await tester.pump();

    expect(find.text('Encuentra mi perro · 2 min'), findsOneWidget);
    expect(find.textContaining('Family Quiz'), findsNothing);
    expect(tester.takeException(), isNull);
    final button = tester.getRect(find.byType(ElevatedButton));
    expect(button.left, greaterThanOrEqualTo(0));
    expect(button.right, lessThanOrEqualTo(320));
  });

  testWidgets('German guest sign-in action grows with its text', (
    tester,
  ) async {
    _setPhoneSize(tester, 320, 568);
    final authCubit = AuthCubit(authRepository: _GuestAuthRepository());
    addTearDown(authCubit.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: authCubit,
        child: _localizedApp(
          locale: 'de',
          textScale: 1.6,
          child: const MyDogsPage(),
        ),
      ),
    );
    await tester.pump();

    final button = tester.getRect(find.byType(FilledButton));
    final label = tester.getRect(find.text('Anmelden und Hund hinzufügen'));
    expect(button.contains(label.topLeft), isTrue);
    expect(button.contains(label.bottomRight), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'German Explore title stays clear of the compact compare action',
    (
      tester,
    ) async {
      for (final width in [320.0, 402.0]) {
        _setPhoneSize(tester, width, 874);
        await tester.pumpWidget(
          RepositoryProvider<ExploreCubit>.value(
            value: _NoopExploreCubit(),
            child: _localizedApp(
              locale: 'de',
              textScale: 1.3,
              child: const Scaffold(
                body: CustomScrollView(
                  slivers: [
                    ExploreScreenSliverAppBar(
                      isSelectionMode: false,
                      count: 0,
                      searchQuery: '',
                      filter: BreedFilter(),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 1000)),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final title = find.text('Dogopedia');
        final compare = find.byTooltip('Vergleichen');
        expect(title, findsOneWidget);
        expect(compare, findsOneWidget);
        expect(
          tester.getRect(title).right,
          lessThanOrEqualTo(tester.getRect(compare).left),
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('Polish quiz profile completeness aligns with progress', (
    tester,
  ) async {
    _setPhoneSize(tester, 402, 874);
    final localeCubit = LocaleCubit()..selectLocale(AppLocale.polish);
    final quizCubit = QuizCubit(
      totalQuestions: 13,
      analyticsService: _NoopAnalytics(),
    );
    addTearDown(localeCubit.close);
    addTearDown(quizCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>.value(value: localeCubit),
          BlocProvider<QuizCubit>.value(value: quizCubit),
        ],
        child: _localizedApp(locale: 'pl', child: const QuizScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final hint = tester.getRect(find.textContaining('Odpowiedzi na 0 z 13'));
    expect(hint.left, greaterThanOrEqualTo(24));
    expect(hint.right, lessThanOrEqualTo(402 - 24));
    expect(tester.takeException(), isNull);
  });
}

Widget _localizedApp({
  required String locale,
  required Widget child,
  double textScale = 1,
}) => MaterialApp(
  locale: Locale(locale),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: child,
    ),
  ),
);

void _setPhoneSize(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _GuestAuthRepository extends Fake implements AuthRepository {
  @override
  Stream<UserEntity> get user => Stream.value(UserEntity.empty);
}

class _NoopAnalytics extends Fake implements AnalyticsService {
  @override
  Future<void> logQuizQuestionViewed({
    required String questionId,
    required int questionNumber,
  }) async {}
}

class _NoopExploreCubit extends Fake implements ExploreCubit {}

class _InMemoryStorage implements Storage {
  final values = <String, dynamic>{};

  @override
  Future<void> clear() async => values.clear();

  @override
  Future<void> close() async {}

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  dynamic read(String key) => values[key];

  @override
  Future<void> write(String key, dynamic value) async => values[key] = value;
}
