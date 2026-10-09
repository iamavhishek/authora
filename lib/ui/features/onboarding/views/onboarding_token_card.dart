import 'package:auth_app/domain/models/generated_code.dart';
import 'package:auth_app/ui/features/home/views/account_code_card.dart';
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
    return AccountCodeCard(
      key: const ValueKey('onboarding-token-preview'),
      item: GeneratedCode(
        accountId: 'onboarding-sample',
        issuer: title,
        label: caption,
        kind: 'totp',
        code: '482913',
        progress: .72,
        secondsRemaining: 22,
      ),
      hideCode: false,
      showNextCode: false,
      tapToCopyEnabled: false,
      showAccountName: true,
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
