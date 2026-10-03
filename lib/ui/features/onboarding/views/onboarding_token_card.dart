import 'package:auth_app/ui/core/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class OnboardingTokenCard extends StatelessWidget {
  const OnboardingTokenCard({
    super.key,
    required this.title,
    required this.caption,
  });
  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('onboarding-token-preview'),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.key_rounded, size: 22, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 24),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '482 913',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: colors.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
                letterSpacing: 4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: .72,
              minHeight: 4,
              color: colors.primary,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            caption,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

@Preview(
  name: 'Sample token · light',
  group: 'Onboarding',
  size: Size(390, 300),
)
Widget onboardingTokenLightPreview() => MaterialApp(
  theme: AppTheme.light('emerald'),
  home: const Scaffold(
    body: Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: OnboardingTokenCard(
          title: 'Sample account',
          caption: 'Demo code · not for signing in',
        ),
      ),
    ),
  ),
);

@Preview(name: 'Sample token · dark', group: 'Onboarding', size: Size(390, 300))
Widget onboardingTokenDarkPreview() => MaterialApp(
  theme: AppTheme.dark('violet'),
  home: const Scaffold(
    body: Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: OnboardingTokenCard(
          title: 'Sample account',
          caption: 'Demo code · not for signing in',
        ),
      ),
    ),
  ),
);
