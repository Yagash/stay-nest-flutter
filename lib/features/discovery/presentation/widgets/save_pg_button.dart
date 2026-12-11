import 'package:flutter/material.dart';

import '../../../../shared_widgets.dart';
import '../../state/saved_pgs_controller.dart';

/// Heart toggle that saves / unsaves a PG.
class SavePgButton extends StatelessWidget {
  const SavePgButton({
    super.key,
    required this.pgId,
    required this.pgName,
    this.onImage = false,
  });

  final String pgId;
  final String pgName;

  /// Draws a solid circle behind the icon so it reads on top of photos.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final saved = SavedPgsScope.watch(context).isSaved(pgId);
    final colors = context.colors;
    final icon = Icon(
      saved ? Icons.favorite : Icons.favorite_border,
      color: saved ? colors.secondary : (onImage ? colors.onSurface : null),
    );

    void toggle() {
      final nowSaved = SavedPgsScope.read(context).toggle(pgId);
      AppToast.show(
        context,
        nowSaved ? 'Saved $pgName' : 'Removed from saved',
        intent: nowSaved ? AppIntent.success : AppIntent.info,
      );
    }

    final tooltip = saved ? 'Remove from saved' : 'Save';
    if (!onImage) {
      return IconButton(tooltip: tooltip, icon: icon, onPressed: toggle);
    }
    return IconButton.filled(
      tooltip: tooltip,
      icon: icon,
      onPressed: toggle,
      style: IconButton.styleFrom(
        backgroundColor: colors.surface.withValues(alpha: 0.92),
      ),
    );
  }
}
