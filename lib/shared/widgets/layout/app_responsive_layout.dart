import 'package:flutter/widgets.dart';

import 'app_responsive_builder.dart';

/// Shows [mobile], [tablet] or [desktop] depending on the available width,
/// falling back down the chain (desktop -> tablet -> mobile).
///
/// ```dart
/// AppResponsiveLayout(
///   mobile: (_) => const ListLayout(),
///   desktop: (_) => const MasterDetailLayout(),
/// )
/// ```
class AppResponsiveLayout extends StatelessWidget {
  const AppResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    return AppResponsiveBuilder(
      builder: (context, size, _) => resolveForScreenSize(
        size,
        mobile: mobile,
        tablet: tablet,
        desktop: desktop,
      )(context),
    );
  }
}
