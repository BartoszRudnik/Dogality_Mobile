import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/widgets.dart';

extension BreedSizeFilterLocalization on BreedSizeFilter {
  String localizedLabel(BuildContext context) => switch (this) {
    BreedSizeFilter.small => context.l10n.exploreSizeSmall,
    BreedSizeFilter.medium => context.l10n.exploreSizeMedium,
    BreedSizeFilter.large => context.l10n.exploreSizeLarge,
  };
}

extension BreedQuickFilterLocalization on BreedQuickFilter {
  String localizedLabel(BuildContext context) => switch (this) {
    BreedQuickFilter.apartmentFriendly => context.l10n.exploreQuickApartment,
    BreedQuickFilter.familyFriendly => context.l10n.exploreQuickKids,
    BreedQuickFilter.quiet => context.l10n.exploreQuickQuiet,
    BreedQuickFilter.lowGrooming => context.l10n.exploreQuickLowGrooming,
    BreedQuickFilter.easyToTrain => context.l10n.exploreQuickEasyTraining,
    BreedQuickFilter.warmClimate => context.l10n.exploreQuickWarmWeather,
    BreedQuickFilter.coldClimate => context.l10n.exploreQuickColdWeather,
  };
}

extension BreedSortLocalization on BreedSort {
  String localizedLabel(BuildContext context) => switch (this) {
    BreedSort.alphabetical => context.l10n.exploreSortAlphabetical,
    BreedSort.apartmentFriendly => context.l10n.exploreQuickApartment,
    BreedSort.beginnerFriendly => context.l10n.exploreSortBeginnerFriendly,
    BreedSort.lowGrooming => context.l10n.exploreQuickLowGrooming,
  };
}

extension BreedFilterLocalization on BreedFilter {
  List<String> localizedLabels(BuildContext context) => [
    if (sizeFilter != null)
      context.l10n.exploreFilterSize(sizeFilter!.localizedLabel(context)),
    if (maxEnergy != null) context.l10n.exploreFilterEnergy(maxEnergy!),
    ...quickFilters.map((filter) => filter.localizedLabel(context)),
    if (sort != BreedSort.alphabetical)
      context.l10n.exploreFilterSort(sort.localizedLabel(context)),
  ];
}
