import 'package:flutter/widgets.dart';

import '../data/notification_models.dart';
import '../data/notification_repository.dart';

/// Inbox + notification preferences, shared by the Home bell, the Account
/// tab badge, the inbox screen and the preferences screen.
class NotificationsController extends ChangeNotifier {
  NotificationsController({NotificationRepository? repository})
    : _repository = repository ?? NotificationRepository();

  final NotificationRepository _repository;

  List<CustomerNotification> _items = const [];
  Map<NotificationCategory, bool> _preferences = const {};
  bool _loading = false;
  bool _loaded = false;
  Object? _error;

  List<CustomerNotification> get items => _items;
  List<CustomerNotification> get unread =>
      _items.where((n) => !n.isRead).toList();
  int get unreadCount => _items.where((n) => !n.isRead).length;
  bool get isLoading => _loading;
  bool get isLoaded => _loaded;
  Object? get error => _error;

  /// Whether a category is delivered. Transactional ones always are;
  /// not-yet-available ones never are.
  bool isEnabled(NotificationCategory category) {
    if (!category.isAvailable) return false;
    if (category.isTransactional) return true;
    return _preferences[category] ?? false;
  }

  /// Loads once; pass [force] to refresh.
  Future<void> load({bool force = false}) async {
    if (_loading || (_loaded && !force)) return;
    // No notify here: load() is called from didChangeDependencies (during
    // build), and screens already show a skeleton until isLoaded.
    _loading = true;
    _error = null;
    try {
      final results = await Future.wait([
        _repository.list(),
        _repository.loadPreferences(),
      ]);
      _items = results[0] as List<CustomerNotification>;
      _preferences = results[1] as Map<NotificationCategory, bool>;
      _loaded = true;
    } catch (e) {
      _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> markRead(String id) async {
    final now = DateTime.now();
    _items = [for (final n in _items) n.id == id ? n.markedRead(now) : n];
    notifyListeners();
    await _repository.markRead(id);
  }

  Future<void> markAllRead() async {
    final now = DateTime.now();
    _items = [for (final n in _items) n.markedRead(now)];
    notifyListeners();
    await _repository.markAllRead();
  }

  /// Optimistic update; reverts if the server rejects it.
  Future<void> setEnabled(NotificationCategory category, bool enabled) async {
    if (category.isTransactional || !category.isAvailable) return;
    final previous = _preferences[category] ?? false;
    _preferences = {..._preferences, category: enabled};
    notifyListeners();
    try {
      await _repository.savePreference(category, enabled);
    } catch (_) {
      _preferences = {..._preferences, category: previous};
      notifyListeners();
      rethrow;
    }
  }
}

class NotificationsScope extends InheritedNotifier<NotificationsController> {
  const NotificationsScope({
    super.key,
    required NotificationsController controller,
    required super.child,
  }) : super(notifier: controller);

  static NotificationsController watch(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<NotificationsScope>()!
      .notifier!;

  static NotificationsController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<NotificationsScope>()!.notifier!;
}
