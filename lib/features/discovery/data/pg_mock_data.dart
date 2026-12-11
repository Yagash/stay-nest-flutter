import 'pg_models.dart';

/// Hand-written sample listings for the fake discovery API.
///
/// Includes one PENDING listing that must never appear in the app — the
/// repository filters it out exactly like the real discovery API will.

/// Builds a room from a bed-status string: A = available, O = occupied,
/// M = maintenance. `'AOA'` → three beds, the middle one occupied.
Room _room(
  String number,
  String beds, {
  int? bedRent,
  int? bedDeposit,
  int? roomRent,
  int? roomDeposit,
  bool ac = false,
  bool bath = false,
}) {
  const labels = 'ABCDEF';
  final perRoom = roomRent != null;
  return Room(
    id: 'rm_$number',
    number: number,
    pricingMode: perRoom ? PricingMode.perRoom : PricingMode.perBed,
    roomRent: roomRent,
    roomDeposit: roomDeposit,
    hasAc: ac,
    hasAttachedBath: bath,
    beds: [
      for (var i = 0; i < beds.length; i++)
        Bed(
          id: 'bd_${number}_${labels[i]}',
          label: 'Bed ${labels[i]}',
          status: switch (beds[i]) {
            'O' => BedStatus.occupied,
            'M' => BedStatus.maintenance,
            _ => BedStatus.available,
          },
          rent: perRoom ? null : bedRent,
          deposit: perRoom ? null : bedDeposit,
        ),
    ],
  );
}

List<PgPhoto> _photos(String name) => [
  PgPhoto(PhotoKind.building, '$name — front view'),
  const PgPhoto(PhotoKind.room, 'Twin sharing room'),
  const PgPhoto(PhotoKind.kitchen, 'Kitchen & dining'),
  const PgPhoto(PhotoKind.common, 'Common lounge'),
  const PgPhoto(PhotoKind.facility, 'Laundry area'),
];

const _standardRules = [
  'No smoking or alcohol inside the premises',
  'Keep common areas clean after use',
  'Inform the warden before staying out overnight',
  'Quiet hours from 10:30 PM to 6:00 AM',
];

final _now = DateTime.now();

final List<PgListing> mockPgListings = [
  PgListing(
    id: 'pg_1001',
    name: 'Nest Residency Koramangala',
    category: PgCategory.men,
    description:
        'Fully furnished PG two minutes from Forum Mall with home-style '
        'South and North Indian meals, high-speed Wi-Fi and daily '
        'housekeeping. Walking distance to Koramangala 5th Block cafés and '
        'bus stops to Silk Board and HSR.',
    address: const PgAddress(
      line1: '14, 8th Cross, 5th Block',
      locality: 'Koramangala',
      city: 'Bengaluru',
      pinCode: '560095',
      latitude: 12.9352,
      longitude: 77.6245,
    ),
    amenities: const [
      Amenity.wifi,
      Amenity.food,
      Amenity.laundry,
      Amenity.housekeeping,
      Amenity.powerBackup,
      Amenity.cctv,
      Amenity.hotWater,
    ],
    photos: _photos('Nest Residency'),
    policies: const PgPolicies(
      entryTimings: 'Gate open 5:30 AM – 11:00 PM',
      visitorRules: 'Visitors allowed in the lounge, 10 AM – 8 PM',
      occupancyRules: 'Men only · Students and working professionals',
      houseRules: _standardRules,
    ),
    floors: [
      Floor(
        id: 'fl_1001_1',
        name: 'Ground floor',
        rooms: [
          _room('G01', 'AO', bedRent: 9500, bedDeposit: 15000, bath: true),
          _room('G02', 'OOO', bedRent: 7500, bedDeposit: 10000),
        ],
      ),
      Floor(
        id: 'fl_1001_2',
        name: 'First floor',
        rooms: [
          _room(
            '101',
            'A',
            bedRent: 14500,
            bedDeposit: 25000,
            ac: true,
            bath: true,
          ),
          _room('102', 'AAM', bedRent: 7800, bedDeposit: 10000),
          _room('103', 'OA', bedRent: 9800, bedDeposit: 15000, ac: true),
        ],
      ),
    ],
    availabilityUpdatedAt: _now.subtract(const Duration(hours: 2)),
  ),
  PgListing(
    id: 'pg_1002',
    name: 'Lotus Ladies Hostel',
    category: PgCategory.women,
    description:
        'Safe and secure ladies PG in HSR Layout Sector 2 with biometric '
        'entry, 24×7 lady warden and CCTV. Three meals a day included. '
        'Close to Agara Lake and the Outer Ring Road tech parks.',
    address: const PgAddress(
      line1: '221, 27th Main, Sector 2',
      locality: 'HSR Layout',
      city: 'Bengaluru',
      pinCode: '560102',
      latitude: 12.9116,
      longitude: 77.6474,
    ),
    amenities: const [
      Amenity.wifi,
      Amenity.food,
      Amenity.security,
      Amenity.cctv,
      Amenity.laundry,
      Amenity.hotWater,
      Amenity.powerBackup,
    ],
    photos: _photos('Lotus Ladies Hostel'),
    policies: const PgPolicies(
      entryTimings: 'Gate open 6:00 AM – 10:00 PM',
      visitorRules: 'Female visitors only, in the reception area',
      occupancyRules: 'Women only · ID verification on move-in',
      houseRules: _standardRules,
    ),
    floors: [
      Floor(
        id: 'fl_1002_1',
        name: 'First floor',
        rooms: [
          _room(
            '101',
            'AA',
            bedRent: 10500,
            bedDeposit: 20000,
            ac: true,
            bath: true,
          ),
          _room('102', 'OAO', bedRent: 8500, bedDeposit: 15000, bath: true),
        ],
      ),
      Floor(
        id: 'fl_1002_2',
        name: 'Second floor',
        rooms: [
          _room(
            '201',
            'OO',
            bedRent: 10500,
            bedDeposit: 20000,
            ac: true,
            bath: true,
          ),
          _room(
            '202',
            'A',
            bedRent: 16000,
            bedDeposit: 30000,
            ac: true,
            bath: true,
          ),
        ],
      ),
    ],
    availabilityUpdatedAt: _now.subtract(const Duration(minutes: 35)),
  ),
  PgListing(
    id: 'pg_1003',
    name: 'Habitat Co-living Whitefield',
    category: PgCategory.coLiving,
    description:
        'Modern co-living spaces near ITPL with private and shared rooms, '
        'a gym, a rooftop lounge and community events every weekend. '
        'Whole-room rentals available for friends moving in together.',
    address: const PgAddress(
      line1: '3rd Floor, Prestige Tech Vista Rd',
      locality: 'Whitefield',
      city: 'Bengaluru',
      pinCode: '560066',
      latitude: 12.9698,
      longitude: 77.7500,
    ),
    amenities: const [
      Amenity.wifi,
      Amenity.ac,
      Amenity.gym,
      Amenity.housekeeping,
      Amenity.parking,
      Amenity.powerBackup,
      Amenity.tv,
      Amenity.cctv,
    ],
    photos: _photos('Habitat Co-living'),
    policies: const PgPolicies(
      entryTimings: 'No curfew · 24×7 smart-lock access',
      visitorRules: 'Guests allowed till 10 PM; overnight stays need approval',
      occupancyRules: 'Co-living · Working professionals preferred',
      houseRules: _standardRules,
    ),
    floors: [
      Floor(
        id: 'fl_1003_3',
        name: 'Third floor',
        rooms: [
          _room(
            '301',
            'AA',
            roomRent: 26000,
            roomDeposit: 52000,
            ac: true,
            bath: true,
          ),
          _room(
            '302',
            'OA',
            bedRent: 13500,
            bedDeposit: 27000,
            ac: true,
            bath: true,
          ),
          _room(
            '303',
            'A',
            bedRent: 21000,
            bedDeposit: 42000,
            ac: true,
            bath: true,
          ),
        ],
      ),
      Floor(
        id: 'fl_1003_4',
        name: 'Fourth floor',
        rooms: [
          _room(
            '401',
            'OO',
            roomRent: 25000,
            roomDeposit: 50000,
            ac: true,
            bath: true,
          ),
          _room(
            '402',
            'MA',
            bedRent: 13500,
            bedDeposit: 27000,
            ac: true,
            bath: true,
          ),
        ],
      ),
    ],
    availabilityUpdatedAt: _now.subtract(const Duration(days: 1)),
  ),
  PgListing(
    id: 'pg_1004',
    name: 'Sri Sai Comforts',
    category: PgCategory.men,
    description:
        'Budget-friendly PG close to Marathahalli bridge with veg meals, '
        'Wi-Fi and washing machine. Ideal for freshers working on the ORR.',
    address: const PgAddress(
      line1: '56, Munnekolala Main Rd',
      locality: 'Marathahalli',
      city: 'Bengaluru',
      pinCode: '560037',
      latitude: 12.9569,
      longitude: 77.7011,
    ),
    amenities: const [
      Amenity.wifi,
      Amenity.food,
      Amenity.laundry,
      Amenity.hotWater,
    ],
    photos: _photos('Sri Sai Comforts'),
    policies: const PgPolicies(
      entryTimings: 'Gate open 5:00 AM – 11:30 PM',
      visitorRules: 'Visitors allowed at reception only',
      occupancyRules: 'Men only',
      houseRules: _standardRules,
    ),
    floors: [
      Floor(
        id: 'fl_1004_1',
        name: 'First floor',
        rooms: [
          _room('101', 'OOOO', bedRent: 5500, bedDeposit: 6000),
          _room('102', 'OOA', bedRent: 6500, bedDeposit: 8000),
        ],
      ),
    ],
    availabilityUpdatedAt: _now.subtract(const Duration(hours: 6)),
  ),
  PgListing(
    id: 'pg_1005',
    name: 'Urban Nest Indiranagar',
    category: PgCategory.coLiving,
    description:
        'Boutique co-living on a quiet lane off 100 Feet Road. Every room '
        'has an attached bathroom; whole-room pricing for couples and '
        'friends. Metro station five minutes away.',
    address: const PgAddress(
      line1: '9, 2nd Cross, HAL 2nd Stage',
      locality: 'Indiranagar',
      city: 'Bengaluru',
      pinCode: '560038',
      latitude: 12.9784,
      longitude: 77.6408,
    ),
    amenities: const [
      Amenity.wifi,
      Amenity.ac,
      Amenity.housekeeping,
      Amenity.powerBackup,
      Amenity.cctv,
      Amenity.tv,
    ],
    photos: _photos('Urban Nest'),
    policies: const PgPolicies(
      entryTimings: 'No curfew',
      visitorRules: 'Guests welcome till 11 PM',
      occupancyRules: 'Co-living · Minimum stay 3 months',
      houseRules: _standardRules,
    ),
    floors: [
      Floor(
        id: 'fl_1005_1',
        name: 'First floor',
        rooms: [
          _room(
            '101',
            'OO',
            roomRent: 32000,
            roomDeposit: 64000,
            ac: true,
            bath: true,
          ),
          _room(
            '102',
            'OO',
            roomRent: 32000,
            roomDeposit: 64000,
            ac: true,
            bath: true,
          ),
          _room(
            '103',
            'M',
            roomRent: 22000,
            roomDeposit: 44000,
            ac: true,
            bath: true,
          ),
        ],
      ),
    ],
    availabilityUpdatedAt: _now.subtract(const Duration(days: 3)),
  ),
  PgListing(
    id: 'pg_1006',
    name: 'Green Leaf Women\'s PG',
    category: PgCategory.women,
    description:
        'Homely women\'s PG in Electronic City Phase 1 with a terrace '
        'garden, filtered water and transport to Infosys and Wipro gates.',
    address: const PgAddress(
      line1: '18, Neeladri Rd, Phase 1',
      locality: 'Electronic City',
      city: 'Bengaluru',
      pinCode: '560100',
      latitude: 12.8456,
      longitude: 77.6603,
    ),
    amenities: const [
      Amenity.wifi,
      Amenity.food,
      Amenity.security,
      Amenity.laundry,
      Amenity.parking,
    ],
    photos: _photos('Green Leaf'),
    policies: const PgPolicies(
      entryTimings: 'Gate open 6:00 AM – 10:30 PM',
      visitorRules: 'Parents and female guests only',
      occupancyRules: 'Women only',
      houseRules: _standardRules,
    ),
    floors: [
      Floor(
        id: 'fl_1006_1',
        name: 'Ground floor',
        rooms: [
          _room('G1', 'AAA', bedRent: 6800, bedDeposit: 8000),
          _room('G2', 'AO', bedRent: 8200, bedDeposit: 10000, bath: true),
        ],
      ),
    ],
    availabilityUpdatedAt: _now.subtract(const Duration(hours: 20)),
  ),
  PgListing(
    id: 'pg_2001',
    name: 'Marina Stay Adyar',
    category: PgCategory.men,
    description:
        'Clean and airy PG in Adyar near IIT Madras Gandhi Mandapam Road '
        'gate. Veg and non-veg meals, AC and non-AC rooms.',
    address: const PgAddress(
      line1: '7, 3rd Main Rd, Gandhi Nagar',
      locality: 'Adyar',
      city: 'Chennai',
      pinCode: '600020',
      latitude: 13.0067,
      longitude: 80.2570,
    ),
    amenities: const [
      Amenity.wifi,
      Amenity.food,
      Amenity.ac,
      Amenity.laundry,
      Amenity.powerBackup,
    ],
    photos: _photos('Marina Stay'),
    policies: const PgPolicies(
      entryTimings: 'Gate open 5:30 AM – 11:00 PM',
      visitorRules: 'Visitors allowed in the lobby',
      occupancyRules: 'Men only',
      houseRules: _standardRules,
    ),
    floors: [
      Floor(
        id: 'fl_2001_1',
        name: 'First floor',
        rooms: [
          _room('101', 'AO', bedRent: 8000, bedDeposit: 12000, ac: true),
          _room('102', 'AAA', bedRent: 6000, bedDeposit: 8000),
        ],
      ),
    ],
    availabilityUpdatedAt: _now.subtract(const Duration(hours: 4)),
  ),
  PgListing(
    id: 'pg_3001',
    name: 'Cyber Nest Gachibowli',
    category: PgCategory.coLiving,
    description:
        'Premium co-living next to the Financial District with a gym, '
        'gaming lounge and shuttle to HITEC City.',
    address: const PgAddress(
      line1: 'Plot 42, Telecom Nagar',
      locality: 'Gachibowli',
      city: 'Hyderabad',
      pinCode: '500032',
      latitude: 17.4401,
      longitude: 78.3489,
    ),
    amenities: const [
      Amenity.wifi,
      Amenity.ac,
      Amenity.gym,
      Amenity.food,
      Amenity.housekeeping,
      Amenity.parking,
      Amenity.tv,
    ],
    photos: _photos('Cyber Nest'),
    policies: const PgPolicies(
      entryTimings: 'No curfew · 24×7 access',
      visitorRules: 'Guests till 10 PM',
      occupancyRules: 'Co-living · Working professionals',
      houseRules: _standardRules,
    ),
    floors: [
      Floor(
        id: 'fl_3001_2',
        name: 'Second floor',
        rooms: [
          _room(
            '201',
            'AA',
            bedRent: 12500,
            bedDeposit: 25000,
            ac: true,
            bath: true,
          ),
          _room(
            '202',
            'A',
            roomRent: 19500,
            roomDeposit: 39000,
            ac: true,
            bath: true,
          ),
        ],
      ),
    ],
    availabilityUpdatedAt: _now.subtract(const Duration(minutes: 10)),
  ),
  // Submitted but not yet approved: must never be shown to customers.
  PgListing(
    id: 'pg_9001',
    name: 'Pending Review PG',
    category: PgCategory.men,
    description: 'Awaiting admin approval.',
    address: const PgAddress(
      line1: '1, Test Street',
      locality: 'BTM Layout',
      city: 'Bengaluru',
      pinCode: '560076',
      latitude: 12.9166,
      longitude: 77.6101,
    ),
    amenities: const [Amenity.wifi],
    photos: _photos('Pending Review PG'),
    policies: const PgPolicies(
      entryTimings: '-',
      visitorRules: '-',
      occupancyRules: '-',
      houseRules: [],
    ),
    floors: [
      Floor(
        id: 'fl_9001_1',
        name: 'First floor',
        rooms: [_room('101', 'AA', bedRent: 4000, bedDeposit: 4000)],
      ),
    ],
    availabilityUpdatedAt: _now,
    approvalStatus: ApprovalStatus.pending,
    listingStatus: ListingStatus.draft,
  ),
];
