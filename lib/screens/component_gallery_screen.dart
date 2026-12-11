import 'package:flutter/material.dart';

import '../core/theme/theme.dart';
import 'gallery/sections/basic_section.dart';
import 'gallery/sections/chat_section.dart';
import 'gallery/sections/data_viz_section.dart';
import 'gallery/sections/feedback_section.dart';
import 'gallery/sections/forms_section.dart';
import 'gallery/sections/navigation_section.dart';
import 'gallery/sections/theme_section.dart';

/// Live showcase of every component in lib/shared/widgets.
///
/// Each tab is one widget group. Change the colour or mode on the Theme tab
/// (or with the app bar toggle) and every tab recolours automatically.
class ComponentGalleryScreen extends StatelessWidget {
  const ComponentGalleryScreen({super.key});

  static const _tabs = <(String, IconData, Widget)>[
    ('Theme', Icons.palette_outlined, ThemeGallerySection()),
    ('Feedback', Icons.notifications_outlined, FeedbackGallerySection()),
    ('Basic UI', Icons.widgets_outlined, BasicGallerySection()),
    ('Charts & data', Icons.insert_chart_outlined, DataVizGallerySection()),
    ('Chat', Icons.chat_bubble_outline, ChatGallerySection()),
    ('Forms', Icons.edit_note_outlined, FormsGallerySection()),
    ('Navigation', Icons.menu_open_outlined, NavigationGallerySection()),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Component Gallery'),
          actions: const [ThemeModeToggleButton()],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final (label, icon, _) in _tabs)
                Tab(text: label, icon: Icon(icon)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final (label, _, section) in _tabs)
              _GalleryPage(key: PageStorageKey(label), child: section),
          ],
        ),
      ),
    );
  }
}

class _GalleryPage extends StatelessWidget {
  const _GalleryPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          children: [
            child,
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }
}

/// Cycles system → light → dark. Reads/writes the global ThemeController.
class ThemeModeToggleButton extends StatelessWidget {
  const ThemeModeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.watch(context);
    final (icon, label, next) = switch (controller.mode) {
      ThemeMode.system => (
        Icons.brightness_auto,
        'System theme',
        ThemeMode.light,
      ),
      ThemeMode.light => (Icons.light_mode, 'Light theme', ThemeMode.dark),
      ThemeMode.dark => (Icons.dark_mode, 'Dark theme', ThemeMode.system),
    };
    return IconButton(
      tooltip: '$label (tap to change)',
      icon: Icon(icon),
      onPressed: () => controller.setMode(next),
    );
  }
}
