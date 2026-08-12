import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BreedSizeFilter', () {
    test('uses inclusive catalogue ranges instead of exact score matches', () {
      expect(BreedSizeFilter.small.matches(1), isTrue);
      expect(BreedSizeFilter.small.matches(2), isTrue);
      expect(BreedSizeFilter.small.matches(3), isFalse);

      expect(BreedSizeFilter.medium.matches(2), isFalse);
      expect(BreedSizeFilter.medium.matches(3), isTrue);
      expect(BreedSizeFilter.medium.matches(4), isFalse);

      expect(BreedSizeFilter.large.matches(3), isFalse);
      expect(BreedSizeFilter.large.matches(4), isTrue);
      expect(BreedSizeFilter.large.matches(5), isTrue);
    });

    test('describes active filters for user-facing states', () {
      const filter = BreedFilter(
        sizeFilter: BreedSizeFilter.small,
        maxEnergy: 3,
        quickFilters: {
          BreedQuickFilter.familyFriendly,
          BreedQuickFilter.lowGrooming,
        },
      );

      expect(
        filter.labels,
        [
          'Small size',
          'Energy up to 3/5',
          'Good with kids',
          'Low grooming',
        ],
      );
    });

    test('treats a non-default sort as a visible active choice', () {
      const filter = BreedFilter(sort: BreedSort.lowGrooming);

      expect(filter.isActive, isTrue);
      expect(filter.labels, ['Sort: Low grooming']);
    });
  });
}
