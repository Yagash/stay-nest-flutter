import 'package:flutter/widgets.dart';

import '../data/discovery_repository.dart';

/// Provides the [DiscoveryRepository] to screens, so tests can inject a
/// fast or failing one.
class DiscoveryScope extends InheritedWidget {
  const DiscoveryScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final DiscoveryRepository repository;

  static DiscoveryRepository of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DiscoveryScope>()!.repository;

  @override
  bool updateShouldNotify(DiscoveryScope oldWidget) =>
      repository != oldWidget.repository;
}
