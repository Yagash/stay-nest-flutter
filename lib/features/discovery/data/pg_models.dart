import 'package:flutter/material.dart';

/// Customer-facing PG models (the discovery read model).
///
/// Hierarchy: PG → Floor → Room → Bed. Availability numbers are always
/// *derived* from bed records — never stored as separate editable totals.

/// Accommodation category. Final list is still to be confirmed by product
/// (current assumption: men / women / co-living).
enum PgCategory {
  men('Men', Icons.man_outlined),
  women('Women', Icons.woman_outlined),
  coLiving('Co-living', Icons.groups_outlined);

  const PgCategory(this.label, this.icon);
  final String label;
  final IconData icon;

  static PgCategory? fromName(String? name) {
    for (final c in values) {
      if (c.name == name) return c;
    }
    return null;
  }
}

enum ApprovalStatus { pending, approved, rejected }

enum ListingStatus { draft, published, inactive }

/// Bed availability, set manually by the PG owner.
enum BedStatus {
  available('Available'),
  occupied('Occupied'),
  maintenance('Maintenance');

  const BedStatus(this.label);
  final String label;
}

/// How a room is priced. `perRoom` rooms are let as a whole: individual beds
/// are not offered as separate units.
enum PricingMode {
  perBed('per bed'),
  perRoom('per room');

  const PricingMode(this.unitLabel);
  final String unitLabel;
}

enum Amenity {
  wifi('Wi-Fi', Icons.wifi),
  food('Food', Icons.restaurant_outlined),
  laundry('Laundry', Icons.local_laundry_service_outlined),
  parking('Parking', Icons.local_parking_outlined),
  cctv('CCTV', Icons.videocam_outlined),
  security('Security', Icons.shield_outlined),
  ac('AC', Icons.ac_unit),
  powerBackup('Power backup', Icons.bolt_outlined),
  housekeeping('Housekeeping', Icons.cleaning_services_outlined),
  hotWater('Hot water', Icons.water_drop_outlined),
  gym('Gym', Icons.fitness_center_outlined),
  tv('TV', Icons.tv_outlined);

  const Amenity(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum PhotoKind {
  building('Building', Icons.apartment_outlined),
  room('Room', Icons.bed_outlined),
  kitchen('Kitchen', Icons.kitchen_outlined),
  common('Common area', Icons.weekend_outlined),
  facility('Facilities', Icons.local_laundry_service_outlined);

  const PhotoKind(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// One listing photo. [url] comes from the media service; until real photos
/// exist it is null and the UI draws a branded placeholder for [kind].
@immutable
class PgPhoto {
  const PgPhoto(this.kind, this.caption, {this.url});
  final PhotoKind kind;
  final String caption;
  final String? url;
}

@immutable
class PgAddress {
  const PgAddress({
    required this.line1,
    required this.locality,
    required this.city,
    required this.pinCode,
    required this.latitude,
    required this.longitude,
  });

  final String line1;
  final String locality;
  final String city;
  final String pinCode;
  final double latitude;
  final double longitude;

  String get short => '$locality, $city';
  String get full => '$line1, $locality, $city $pinCode';
}

@immutable
class PgPolicies {
  const PgPolicies({
    required this.entryTimings,
    required this.visitorRules,
    required this.occupancyRules,
    required this.houseRules,
  });

  final String entryTimings;
  final String visitorRules;
  final String occupancyRules;
  final List<String> houseRules;
}

@immutable
class Bed {
  const Bed({
    required this.id,
    required this.label,
    required this.status,
    this.rent,
    this.deposit,
  });

  final String id;
  final String label;
  final BedStatus status;

  /// Monthly rent and deposit — only set when the room is priced per bed.
  final int? rent;
  final int? deposit;

  bool get isAvailable => status == BedStatus.available;
}

@immutable
class Room {
  const Room({
    required this.id,
    required this.number,
    required this.pricingMode,
    required this.beds,
    this.roomRent,
    this.roomDeposit,
    this.hasAc = false,
    this.hasAttachedBath = false,
  }) : assert(
         pricingMode == PricingMode.perRoom
             ? roomRent != null
             : roomRent == null,
         'perRoom rooms need roomRent; perBed rooms price each bed',
       );

  final String id;
  final String number;
  final PricingMode pricingMode;
  final List<Bed> beds;

  /// Monthly rent/deposit for the whole room — only for [PricingMode.perRoom].
  final int? roomRent;
  final int? roomDeposit;

  final bool hasAc;
  final bool hasAttachedBath;

  int get sharing => beds.length;
  String get sharingLabel => sharing == 1 ? 'Single' : '$sharing sharing';

  int countBeds(BedStatus status) =>
      beds.where((b) => b.status == status).length;

  int get availableBeds => countBeds(BedStatus.available);

  /// A per-room room can only be taken as a whole, so it is available only
  /// when every bed in it is free. A per-bed room is available when any is.
  bool get isAvailable => pricingMode == PricingMode.perRoom
      ? beds.isNotEmpty && beds.every((b) => b.isAvailable)
      : availableBeds > 0;

  /// Lowest monthly rent a customer could pay to stay in this room.
  int get startingRent {
    if (pricingMode == PricingMode.perRoom) return roomRent!;
    final rents = beds.map((b) => b.rent).whereType<int>();
    final open = beds.where((b) => b.isAvailable).map((b) => b.rent);
    final pool = open.whereType<int>().isNotEmpty
        ? open.whereType<int>()
        : rents;
    return pool.reduce((a, b) => a < b ? a : b);
  }
}

@immutable
class Floor {
  const Floor({required this.id, required this.name, required this.rooms});

  final String id;
  final String name;
  final List<Room> rooms;
}

/// Derived bed totals for a PG.
@immutable
class Availability {
  const Availability({
    required this.available,
    required this.occupied,
    required this.maintenance,
  });

  final int available;
  final int occupied;
  final int maintenance;

  int get total => available + occupied + maintenance;
}

/// A PG listing as the customer app sees it.
@immutable
class PgListing {
  const PgListing({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.address,
    required this.amenities,
    required this.photos,
    required this.policies,
    required this.floors,
    required this.availabilityUpdatedAt,
    this.approvalStatus = ApprovalStatus.approved,
    this.listingStatus = ListingStatus.published,
  });

  final String id;
  final String name;
  final PgCategory category;
  final String description;
  final PgAddress address;
  final List<Amenity> amenities;
  final List<PgPhoto> photos;
  final PgPolicies policies;
  final List<Floor> floors;
  final DateTime availabilityUpdatedAt;

  /// Approval and listing status are separate. Only APPROVED + PUBLISHED
  /// listings may ever reach the customer app.
  final ApprovalStatus approvalStatus;
  final ListingStatus listingStatus;

  bool get isDiscoverable =>
      approvalStatus == ApprovalStatus.approved &&
      listingStatus == ListingStatus.published;

  Iterable<Room> get rooms => floors.expand((f) => f.rooms);
  Iterable<Bed> get beds => rooms.expand((r) => r.beds);

  Availability get availability {
    var a = 0, o = 0, m = 0;
    for (final b in beds) {
      switch (b.status) {
        case BedStatus.available:
          a++;
        case BedStatus.occupied:
          o++;
        case BedStatus.maintenance:
          m++;
      }
    }
    return Availability(available: a, occupied: o, maintenance: m);
  }

  /// Beds a customer can actually take right now: free beds in per-bed rooms
  /// plus all beds of fully free per-room rooms.
  int get openBeds => rooms.fold(
    0,
    (sum, r) =>
        sum +
        (r.pricingMode == PricingMode.perRoom
            ? (r.isAvailable ? r.sharing : 0)
            : r.availableBeds),
  );

  bool get hasOpenings => rooms.any((r) => r.isAvailable);

  /// Cheapest monthly rent across rooms that have an opening (or across all
  /// rooms when the PG is full), with the unit it applies to.
  ({int amount, PricingMode mode}) get startingPrice {
    final candidates = rooms.where((r) => r.isAvailable).toList();
    final pool = candidates.isEmpty ? rooms.toList() : candidates;
    final best = pool.reduce(
      (a, b) => a.startingRent <= b.startingRent ? a : b,
    );
    return (amount: best.startingRent, mode: best.pricingMode);
  }

  Set<int> get sharingOptions => {for (final r in rooms) r.sharing};
}
