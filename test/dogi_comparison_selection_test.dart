import 'dart:convert';
import 'dart:io';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/widgets/dogi_comparison_guide.dart';
import 'package:dogality/features/explore/presentation/widgets/explore_screen_list.dart';
import 'package:dogality/features/quiz/data/models/breed_model.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Explore extends Fake implements ExploreCubit {
  _Explore(this.selection);
  final ValueNotifier<Set<String>> selection;
  @override
  void toggleBreedSelection(String id) {
    final next = {...selection.value};
    if (!next.add(id)) next.remove(id);
    selection.value = next;
  }
}

void main() {
  final source =
      jsonDecode(File('assets/json/breeds_data.json').readAsStringSync())
          as List;
  final breeds = source
      .take(8)
      .map(
        (item) => BreedModel.fromJson(Map<String, dynamic>.from(item as Map)),
      )
      .toList();
  for (final locale in ['en', 'es', 'fr', 'de', 'pl']) {
    testWidgets('comparison cards keep position across selection in $locale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final selection = ValueNotifier<Set<String>>({});
      final scroll = ScrollController();
      addTearDown(selection.dispose);
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        RepositoryProvider<ExploreCubit>.value(
          value: _Explore(selection),
          child: MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.6),
                  disableAnimations: true,
                ),
                child: Scaffold(
                  body: ValueListenableBuilder(
                    valueListenable: selection,
                    builder: (_, ids, _) => CustomScrollView(
                      controller: scroll,
                      slivers: [
                        ExploreScreenList(
                          state: ExploreLoaded(
                            allBreeds: breeds,
                            filteredBreeds: breeds,
                            isSelectionMode: true,
                            selectedIds: ids,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      // Remote breed thumbnails may keep their loading indicator animating.
      // The layout under test only needs the finite selection transition.
      await tester.pump(const Duration(milliseconds: 300));
      final guide = find.byType(DogiComparisonGuide);
      final height = tester.getSize(guide).height;
      scroll.jumpTo(100);
      await tester.pump();
      final firstCard = find
          .ancestor(
            of: find.text(breeds.first.name),
            matching: find.byType(AnimatedContainer),
          )
          .first;
      final top = tester.getTopLeft(firstCard).dy;
      for (final ids in [
        {breeds.first.id},
        {breeds.first.id, breeds[1].id},
        <String>{},
      ]) {
        selection.value = ids;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.getSize(guide).height, height);
        expect(scroll.offset, 100);
        expect(tester.getTopLeft(firstCard).dy, closeTo(top, .1));
        expect(tester.takeException(), isNull);
      }
    });
  }
}
