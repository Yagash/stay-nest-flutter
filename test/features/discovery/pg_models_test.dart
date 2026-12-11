import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/utils/formatters.dart';
import 'package:state/features/discovery/data/pg_models.dart';

Bed _bed(String id, BedStatus s, {int? rent}) =>
    Bed(id: id, label: id, status: s, rent: rent);

void main() {
  group('Room', () {
    test('per-bed room is available when any bed is free', () {
      final room = Room(
        id: 'r',
        number: '1',
        pricingMode: PricingMode.perBed,
        beds: [
          _bed('a', BedStatus.occupied, rent: 9000),
          _bed('b', BedStatus.available, rent: 8000),
        ],
      );
      expect(room.isAvailable, isTrue);
      expect(room.availableBeds, 1);
      expect(room.startingRent, 8000);
    });

    test('per-room room is available only when every bed is free', () {
      Room room(List<BedStatus> s) => Room(
        id: 'r',
        number: '1',
        pricingMode: PricingMode.perRoom,
        roomRent: 20000,
        beds: [for (final (i, st) in s.indexed) _bed('$i', st)],
      );
      expect(
        room([BedStatus.available, BedStatus.available]).isAvailable,
        isTrue,
      );
      expect(
        room([BedStatus.available, BedStatus.occupied]).isAvailable,
        isFalse,
      );
      expect(room([BedStatus.available]).startingRent, 20000);
    });

    test('starting rent prefers free beds', () {
      final room = Room(
        id: 'r',
        number: '1',
        pricingMode: PricingMode.perBed,
        beds: [
          _bed('a', BedStatus.occupied, rent: 5000),
          _bed('b', BedStatus.available, rent: 7000),
        ],
      );
      expect(room.startingRent, 7000);
    });
  });

  test('PG availability is derived from bed records', () {
    final pg = PgListing(
      id: 'p',
      name: 'P',
      category: PgCategory.men,
      description: '',
      address: const PgAddress(
        line1: '',
        locality: 'L',
        city: 'C',
        pinCode: '1',
        latitude: 0,
        longitude: 0,
      ),
      amenities: const [],
      photos: const [PgPhoto(PhotoKind.building, 'x')],
      policies: const PgPolicies(
        entryTimings: '',
        visitorRules: '',
        occupancyRules: '',
        houseRules: [],
      ),
      availabilityUpdatedAt: DateTime(2026),
      floors: [
        Floor(
          id: 'f',
          name: 'F',
          rooms: [
            Room(
              id: 'r1',
              number: '1',
              pricingMode: PricingMode.perBed,
              beds: [
                _bed('a', BedStatus.available, rent: 6000),
                _bed('b', BedStatus.maintenance, rent: 6000),
              ],
            ),
            Room(
              id: 'r2',
              number: '2',
              pricingMode: PricingMode.perRoom,
              roomRent: 15000,
              beds: [
                _bed('c', BedStatus.available),
                _bed('d', BedStatus.occupied),
              ],
            ),
          ],
        ),
      ],
    );

    final a = pg.availability;
    expect((a.available, a.occupied, a.maintenance, a.total), (2, 1, 1, 4));
    // Bed c is free but sits in a partly-occupied per-room room.
    expect(pg.openBeds, 1);
    expect(pg.startingPrice, (amount: 6000, mode: PricingMode.perBed));
  });

  group('formatInr', () {
    test('uses Indian digit grouping', () {
      expect(formatInr(500), '₹500');
      expect(formatInr(9500), '₹9,500');
      expect(formatInr(125000), '₹1,25,000');
      expect(formatInr(12345678), '₹1,23,45,678');
    });
  });

  test('formatTimeAgo', () {
    final now = DateTime(2026, 3, 20, 12);
    expect(formatTimeAgo(now, now: now), 'just now');
    expect(
      formatTimeAgo(now.subtract(const Duration(minutes: 5)), now: now),
      '5m ago',
    );
    expect(
      formatTimeAgo(now.subtract(const Duration(hours: 3)), now: now),
      '3h ago',
    );
    expect(
      formatTimeAgo(now.subtract(const Duration(days: 2)), now: now),
      '2d ago',
    );
    expect(formatTimeAgo(DateTime(2026, 3, 1), now: now), '1 Mar');
  });
}
