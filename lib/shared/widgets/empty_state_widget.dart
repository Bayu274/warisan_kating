import 'package:flutter/material.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';

<<<<<<< HEAD
/// Reusable empty-state widget with an icon, title, optional subtitle, and action.
=======
/// Reusable empty-state note with an icon, title, and optional subtitle.
>>>>>>> 8a8b892b7260a074fb1d826b71e3bbfd658981f9
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: SketchBox(
          color: SketchPalette.paperLight,
          radius: 12,
          rotation: -0.012,
          tape: SketchPalette.tapeYellow,
          seed: title.length + 21,
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 76,
                height: 76,
                child: SketchBox(
                  color: SketchPalette.sageLight,
                  borderColor: SketchPalette.sage,
                  radius: 40,
                  shadow: false,
                  padding: EdgeInsets.zero,
                  seed: 9,
                  child: Center(
                    child: Icon(icon, size: 36, color: SketchPalette.sage),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: SketchPalette.inkSoft,
                  ),
                ),
              ],
            ],
<<<<<<< HEAD
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(140, 42),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
=======
          ),
>>>>>>> 8a8b892b7260a074fb1d826b71e3bbfd658981f9
        ),
      ),
    );
  }
}
