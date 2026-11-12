import 'package:authora/app.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/account_access_guard.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _SecurityRepository extends Mock implements SecurityRepository {}

class _AuthenticatorRepository extends Mock
    implements AuthenticatorRepository {}

void main() {
  testWidgets('Authora starts with its native interaction service provided', (
    tester,
  ) async {
    final security = _SecurityRepository();
    final accounts = _AuthenticatorRepository();
    final tracker = NativeInteractionTracker();
    final guard = AccountAccessGuard();
    when(security.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
        appLockEnabled: false,
        screenPrivacyEnabled: true,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
      ),
    );
    when(() => security.setScreenPrivacyEnabled(true)).thenAnswer((_) async {});
    when(accounts.loadAccounts).thenAnswer((_) async => []);

    await tester.pumpWidget(
      AuthoraApp(
        authenticatorRepository: accounts,
        securityRepository: security,
        accountAccessGuard: guard,
        nativeInteractionTracker: tracker,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Authora'), findsOneWidget);
    expect(guard.isUnlocked, isTrue);

    await tracker.run(() async {});
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    tracker.dispose();
  });
}
