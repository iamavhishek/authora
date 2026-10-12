import 'package:auth_app/app.dart';
import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:flutter/material.dart';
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
