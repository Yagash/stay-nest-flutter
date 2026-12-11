import 'notification_models.dart';

/// Fake notification API (`pg-notification-service`):
/// `GET /v1/notifications`, `PATCH /v1/notifications/{id}/read`,
/// `GET|PATCH /v1/notification-preferences`.
class NotificationRepository {
  NotificationRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  /// When true the next call throws, to exercise error states.
  bool failNextCall = false;

  Future<void> _simulateNetwork() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (failNextCall) {
      failNextCall = false;
      throw Exception('Could not load notifications.');
    }
  }

  Future<List<CustomerNotification>> list() async {
    await _simulateNetwork();
    final now = DateTime.now();
    return [
      CustomerNotification(
        id: 'nt_6',
        category: NotificationCategory.savedPgUpdates,
        title: 'Beds opened up at Lotus Ladies Hostel',
        body: '3 beds are now available in a PG you saved.',
        createdAt: now.subtract(const Duration(minutes: 35)),
        pgId: 'pg_1002',
      ),
      CustomerNotification(
        id: 'nt_5',
        category: NotificationCategory.listingUpdates,
        title: 'New PG in Gachibowli',
        body: 'Cyber Nest Gachibowli is now live on StayNest.',
        createdAt: now.subtract(const Duration(hours: 3)),
        pgId: 'pg_3001',
      ),
      CustomerNotification(
        id: 'nt_4',
        category: NotificationCategory.accountSecurity,
        title: 'New sign-in to your account',
        body:
            'You signed in on a new device. If this wasn\'t you, sign out '
            'of all devices from your account.',
        createdAt: now.subtract(const Duration(hours: 9)),
      ),
      CustomerNotification(
        id: 'nt_3',
        category: NotificationCategory.reminders,
        title: 'Still looking in Koramangala?',
        body: '2 PGs in Koramangala have beds available this week.',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        readAt: now.subtract(const Duration(days: 1)),
      ),
      CustomerNotification(
        id: 'nt_2',
        category: NotificationCategory.listingUpdates,
        title: 'New PG in Whitefield',
        body: 'Habitat Co-living Whitefield is now live on StayNest.',
        createdAt: now.subtract(const Duration(days: 4)),
        readAt: now.subtract(const Duration(days: 3)),
        pgId: 'pg_1003',
      ),
      CustomerNotification(
        id: 'nt_1',
        category: NotificationCategory.accountSecurity,
        title: 'Welcome to StayNest',
        body: 'Your account is ready. Save PGs you like to get updates.',
        createdAt: now.subtract(const Duration(days: 9)),
        readAt: now.subtract(const Duration(days: 9)),
      ),
    ];
  }

  Future<void> markRead(String id) => _simulateNetwork();

  Future<void> markAllRead() => _simulateNetwork();

  Future<Map<NotificationCategory, bool>> loadPreferences() async {
    await _simulateNetwork();
    return {
      for (final c in NotificationCategory.values)
        c: c.isAvailable && c != NotificationCategory.reminders,
    };
  }

  Future<void> savePreference(NotificationCategory category, bool enabled) =>
      _simulateNetwork();
}
