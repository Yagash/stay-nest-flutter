import 'package:flutter_test/flutter_test.dart';
import 'package:state/features/discovery/data/discovery_repository.dart';
import 'package:state/features/discovery/data/pg_mock_data.dart';
import 'package:state/features/discovery/data/pg_models.dart';

void main() {
  final repo = DiscoveryRepository(delay: Duration.zero);

  group('discovery only exposes APPROVED + PUBLISHED listings', () {
    test('search never returns a pending/draft PG', () async {
      final hidden = mockPgListings.where((p) => !p.isDiscoverable).toList();
      expect(hidden, isNotEmpty, reason: 'mock data should include one');

      final results = await repo.search();
      expect(results.map((p) => p.id), isNot(contains(hidden.first.id)));
      expect(results.every((p) => p.isDiscoverable), isTrue);
    });

    test('getById returns null for a non-discoverable PG', () async {
      expect(await repo.getById('pg_9001'), isNull);
      expect(await repo.getById('pg_1001'), isNotNull);
    });

    test('approved but unpublished is hidden too', () async {
      final base = mockPgListings.first;
      final unpublished = PgListing(
        id: 'x',
        name: base.name,
        category: base.category,
        description: base.description,
        address: base.address,
        amenities: base.amenities,
        photos: base.photos,
        policies: base.policies,
        floors: base.floors,
        availabilityUpdatedAt: base.availabilityUpdatedAt,
        listingStatus: ListingStatus.inactive,
      );
      final r = DiscoveryRepository(
        source: [unpublished],
        delay: Duration.zero,
      );
      expect(await r.search(), isEmpty);
    });
  });

  group('filters', () {
    test('text matches locality, city and PIN code', () async {
      expect(
        (await repo.search(const PgQuery(text: 'koramangala'))).single.id,
        'pg_1001',
      );
      expect(
        (await repo.search(const PgQuery(text: '560102'))).single.id,
        'pg_1002',
      );
      final chennai = await repo.search(const PgQuery(text: 'Chennai'));
      expect(chennai.every((p) => p.address.city == 'Chennai'), isTrue);
    });

    test('category', () async {
      final women = await repo.search(
        const PgQuery(categories: {PgCategory.women}),
      );
      expect(women, isNotEmpty);
      expect(women.every((p) => p.category == PgCategory.women), isTrue);
    });

    test('budget uses the starting price', () async {
      final cheap = await repo.search(const PgQuery(maxRent: 7000));
      expect(cheap, isNotEmpty);
      expect(cheap.every((p) => p.startingPrice.amount <= 7000), isTrue);
    });

    test('amenities must all be present', () async {
      final r = await repo.search(
        const PgQuery(amenities: {Amenity.gym, Amenity.food}),
      );
      expect(r.single.id, 'pg_3001');
    });

    test('availableOnly drops full PGs', () async {
      final all = await repo.search();
      final open = await repo.search(const PgQuery(availableOnly: true));
      expect(open.length, lessThan(all.length));
      expect(open.every((p) => p.hasOpenings), isTrue);
    });

    test('sort by price', () async {
      final r = await repo.search(const PgQuery(sort: PgSort.priceLowToHigh));
      final prices = r.map((p) => p.startingPrice.amount).toList();
      expect(prices, [...prices]..sort());
    });

    test('activeFilterCount ignores text and sort', () {
      const q = PgQuery(
        text: 'x',
        sort: PgSort.priceHighToLow,
        categories: {PgCategory.men},
        availableOnly: true,
      );
      expect(q.activeFilterCount, 2);
      expect(q.clearedFilters().activeFilterCount, 0);
      expect(q.clearedFilters().text, 'x');
    });
  });

  test('failNextCall throws once', () async {
    final r = DiscoveryRepository(delay: Duration.zero)..failNextCall = true;
    await expectLater(r.search(), throwsException);
    expect(await r.search(), isNotEmpty);
  });
}
