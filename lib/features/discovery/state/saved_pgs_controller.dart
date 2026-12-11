import 'package:flutter/widgets.dart';

/// PGs the customer has saved ("shortlisted"). Kept in memory for now; later
/// this syncs with the customer's account on the backend.
class SavedPgsController extends ChangeNotifier {
  SavedPgsController([Iterable<String> initial = const []])
    : _ids = {...initial};

  final Set<String> _ids;

  /// Most recently saved first.
  List<String> get ids => _ids.toList().reversed.toList();
  int get count => _ids.length;

  bool isSaved(String pgId) => _ids.contains(pgId);

  /// Returns the new saved state.
  bool toggle(String pgId) {
    final saved = _ids.remove(pgId) ? false : _ids.add(pgId);
    notifyListeners();
    return saved;
  }

  void clear() {
    _ids.clear();
    notifyListeners();
  }
}

class SavedPgsScope extends InheritedNotifier<SavedPgsController> {
  const SavedPgsScope({
    super.key,
    required SavedPgsController controller,
    required super.child,
  }) : super(notifier: controller);

  static SavedPgsController watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SavedPgsScope>()!.notifier!;

  static SavedPgsController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SavedPgsScope>()!.notifier!;
}
