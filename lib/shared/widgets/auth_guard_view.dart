import 'package:flutter/material.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';
import 'package:provider/provider.dart';
import 'package:warisan_kating/core/router/app_router.dart';
import 'package:warisan_kating/features/auth/providers/auth_provider.dart';

/// Prompts unauthenticated users to sign in or continue in demo mode.
class AuthGuardView extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const AuthGuardView({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.lock_outline_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: SketchBox(
            color: SketchPalette.paperLight,
            radius: 14,
            rotation: -0.008,
            tape: SketchPalette.tapeBlue,
            seed: 27,
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: SketchBox(
                  color: SketchPalette.sageLight,
                  borderColor: SketchPalette.ink,
                  radius: 44,
                  strokeWidth: 1.7,
                  seed: 15,
                  padding: EdgeInsets.zero,
                  child: Center(
                    child: Icon(icon, size: 38, color: SketchPalette.sage),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => Navigator.pushNamed(context, AppRouter.login),
                icon: const Icon(Icons.login_rounded),
                label: const Text('Masuk / Daftar'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => context.read<AuthProvider>().signInDemo(),
                icon: const Icon(Icons.person_outline_rounded),
                label: const Text('Coba Mode Demo'),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
