import 'package:flutter/foundation.dart';

import 'pg_mock_data.dart';
import 'pg_models.dart';

enum PgSort {
  recommended('Recommended'),
  priceLowToHigh('Price: low to high'),
  priceHighToLow('Price: high to low'),
  mostAvailable('Most beds available');

  const PgSort(this.label);
  final String label;
}

/// Search + filter criteria for the discovery API.
@immutable
class PgQuery {
  const PgQuery({
    this.text = '',
    this.categories = const {},
    this.minRent,
    this.maxRent,
    this.sharing = const {},
    this.amenities = const {},
    this.availableOnly = false,
    this.sort = PgSort.recommended,
  });

  /// Matches PG name, locality, city or PIN code.
  final String text;
  final Set<PgCategory> categories;
  final int? minRent;
  final int? maxRent;

  /// Room sizes (1 = single, 2 = twin sharing…).
  final Set<int> sharing;
  final Set<Amenity> amenities;
  final bool availableOnly;
  final PgSort sort;

  static const rentFloor = 4000;
  static const rentCeiling = 35000;

  /// Number of filters applied (search text and sort not counted).
  int get activeFilterCount =>
      (categories.isEmpty ? 0 : 1) +
      (minRent != null || maxRent != null ? 1 : 0) +
      (sharing.isEmpty ? 0 : 1) +
      (amenities.isEmpty ? 0 : 1) +
      (availableOnly ? 1 : 0);

  PgQuery copyWith({
    String? text,
    Set<PgCategory>? categories,
    int? Function()? minRent,
    int? Function()? maxRent,
    Set<int>? sharing,
    Set<Amenity>? amenities,
    bool? availableOnly,
    PgSort? sort,
  }) {
    return PgQuery(
      text: text ?? this.text,
      categories: categories ?? this.categories,
      minRent: minRent != null ? minRent() : this.minRent,
      maxRent: maxRent != null ? maxRent() : this.maxRent,
      sharing: sharing ?? this.sharing,
      amenities: amenities ?? this.amenities,
      availableOnly: availableOnly ?? this.availableOnly,
      sort: sort ?? this.sort,
    );
  }

  /// Same search text, everything else reset.
  PgQuery clearedFilters() => PgQuery(text: text, sort: sort);
}

/// Fake customer discovery API (`pg-discovery-service`).
///
/// Swap the bodies for HTTP calls later; screens depend only on this class.
/// Like the real API, it only ever returns APPROVED + PUBLISHED listings.
class DiscoveryRepository {
  DiscoveryRepository({
    List<PgListing>? source,
    this.delay = const Duration(milliseconds: 500),
  }) : _source = source ?? mockPgListings;

  final List<PgListing> _source;
  final Duration delay;

  /// When true the next call throws, to exercise error states.
  bool failNextCall = false;

  Iterable<PgListing> get _discoverable =>
      _source.where((p) => p.isDiscoverable);

  Future<void> _simulateNetwork() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (failNextCall) {
      failNextCall = false;
      throw Exception('Could not reach StayNest. Check your connection.');
    }
  }

  Future<List<PgListing>> search([PgQuery query = const PgQuery()]) async {
    await _simulateNetwork();
    final text = query.text.trim().toLowerCase();

    final results = _discoverable.where((pg) {
      if (text.isNotEmpty) {
        final haystack = [
          pg.name,
          pg.address.locality,
          pg.address.city,
          pg.address.pinCode,
        ].join(' ').toLowerCase();
        if (!haystack.contains(text)) return false;
      }
      if (query.categories.isNotEmpty &&
          !query.categories.contains(pg.category)) {
        return false;
      }
      final price = pg.startingPrice.amount;
      if (query.minRent != null && price < query.minRent!) return false;
      if (query.maxRent != null && price > query.maxRent!) return false;
      if (query.sharing.isNotEmpty &&
          !pg.rooms.any(
            (r) =>
                query.sharing.contains(r.sharing) &&
                (!query.availableOnly || r.isAvailable),
          )) {
        return false;
      }
      if (!query.amenities.every(pg.amenities.contains)) return false;
      if (query.availableOnly && !pg.hasOpenings) return false;
      return true;
    }).toList();

    switch (query.sort) {
      case PgSort.recommended:
        // Listings with openings first, most recently updated first.
        results.sort((a, b) {
          final open = (b.hasOpenings ? 1 : 0) - (a.hasOpenings ? 1 : 0);
          if (open != 0) return open;
          return b.availabilityUpdatedAt.compareTo(a.availabilityUpdatedAt);
        });
      case PgSort.priceLowToHigh:
        results.sort(
          (a, b) => a.startingPrice.amount.compareTo(b.startingPrice.amount),
        );
      case PgSort.priceHighToLow:
        results.sort(
          (a, b) => b.startingPrice.amount.compareTo(a.startingPrice.amount),
        );
      case PgSort.mostAvailable:
        results.sort((a, b) => b.openBeds.compareTo(a.openBeds));
    }
    return results;
  }

  /// Full listing, or null if it doesn't exist or isn't discoverable.
  Future<PgListing?> getById(String id) async {
    await _simulateNetwork();
    for (final pg in _discoverable) {
      if (pg.id == id) return pg;
    }
    return null;
  }

  Future<List<PgListing>> getByIds(Iterable<String> ids) async {
    await _simulateNetwork();
    final wanted = ids.toSet();
    return _discoverable.where((p) => wanted.contains(p.id)).toList();
  }

  /// Cities that have at least one discoverable PG.
  List<String> get cities =>
      {for (final p in _discoverable) p.address.city}.toList();

  /// Popular localities for quick search shortcuts.
  List<String> get popularLocalities =>
      {for (final p in _discoverable) p.address.locality}.take(6).toList();
}
