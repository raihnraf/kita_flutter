import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import 'app_surface_card.dart';

class FeaturePlaceholderView extends StatelessWidget {
  const FeaturePlaceholderView({
    required this.icon,
    required this.title,
    required this.description,
    this.actions = const [],
    this.child,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;
  final List<Widget> actions;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: AppSpacing.md),
                  Text(title, style: textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(description, style: textTheme.bodyMedium),
                  if (child != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    child!,
                  ],
                ],
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              ...actions.map(
                (action) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: action,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
