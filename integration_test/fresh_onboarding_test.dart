import 'dart:io';

import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/main.dart' as app;
import 'package:authora/ui/features/home/views/home_screen.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

Future<void> waitFor(WidgetTester tester, Finder finder) async {
  final deadline = DateTime.now().add(const Duration(seconds: 45));
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Fresh onboarding did not reach $finder.');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('fresh production vault completes onboarding and reopens', (
    tester,
  ) async {
    expect(
      const bool.fromEnvironment('AUTHORA_INTEGRATION_TEST'),
      isTrue,
      reason: 'Run only with an isolated application ID and test opt-in.',
    );
    if (Platform.isAndroid) {
      expect(
        (await getTemporaryDirectory()).path,
        contains('/np.com.abhishekd.authora.integrationtest/'),
        reason: 'Never run fresh-vault setup in the normal Android app.',
      );
    }
    tester.testTextInput.register();
    addTearDown(tester.testTextInput.unregister);
    // Run in an isolated application ID on a fresh install. Use the same
    // real secure storage, initially locked guard and SQLCipher as main().
    app.main();
    await waitFor(tester, find.byType(OnboardingScreen));
    for (var step = 0; step < 3; step++) {
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await tester.pump(const Duration(milliseconds: 500));
    }
    final password = find.descendant(
      of: find.byKey(const ValueKey('vault-password-input')),
      matching: find.byType(EditableText),
    );
    await waitFor(tester, password);
    await tester.enterText(password, 'Integration123!');
    final confirmation = find.descendant(
      of: find.byKey(const ValueKey('vault-password-confirmation')),
      matching: find.byType(EditableText),
    );
    await tester.ensureVisible(confirmation);
    await tester.enterText(confirmation, 'Integration123!');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    final submit = find.byKey(const ValueKey('vault-password-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await waitFor(tester, find.byType(HomeScreen));
    final context = tester.element(find.byType(HomeScreen));
    final security = context.read<SecurityRepository>();
    final settings = await security.loadSettings();
    expect(settings.vaultPasswordEnabled, isTrue);
    expect(settings.onboardingComplete, isTrue);
    expect(
      await context.read<AuthenticatorRepository>().loadAccounts(),
      isEmpty,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    app.main();
    await waitFor(tester, find.byType(HomeScreen));
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(
      await tester
          .element(find.byType(HomeScreen))
          .read<AuthenticatorRepository>()
          .loadAccounts(),
      isEmpty,
    );
  });
}
