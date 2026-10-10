import 'dart:convert';
import 'dart:typed_data';

import 'package:auth_app/core/router/app_router.dart';
import 'package:auth_app/data/services/account_transfer_codec.dart';
import 'package:auth_app/data/services/opened_transfer_service.dart';
import 'package:auth_app/data/services/transfer_password_cipher.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:auth_app/l10n/app_localizations_en.dart';
import 'package:auth_app/l10n/app_localizations_ne.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/features/home/views/home_screen.dart';
import 'package:auth_app/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:auth_app/ui/features/transfer/views/account_transfer_screen.dart';
import 'package:auth_app/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:reactive_forms/reactive_forms.dart';

import 'support/test_app.dart';

Future<void> _waitUntil(WidgetTester tester, bool Function() ready) async {
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (!ready()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('The expected app state did not appear within 30 seconds.');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump();
}

Future<void> _waitFor(WidgetTester tester, Finder finder) =>
    _waitUntil(tester, () => finder.evaluate().isNotEmpty);

Future<void> _type(WidgetTester tester, String key, String value) async {
  final input = find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextField),
  );
  await tester.ensureVisible(input);
  await _waitUntil(tester, () => !tester.widget<TextField>(input).readOnly);
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
  await tester.enterText(input, value);
  await _waitUntil(
    tester,
    () =>
        (ReactiveForm.of(tester.element(input))! as FormGroup)
            .control(
              key == 'vault-password-confirmation'
                  ? 'confirmation'
                  : 'password',
            )
            .value ==
        value,
  );
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump();
}

bool _checked(WidgetTester tester, String id) => tester
    .widget<Semantics>(
      find.byKey(ValueKey('password-requirement-$id')),
    )
    .properties
    .checked!;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets(
    'onboarding protects account keys, validates live, and requires password after lock',
    (tester) async {
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final harness = TestAppHarness();
      await harness.initialize(deviceAuthenticationAvailable: true);
      addTearDown(harness.dispose);
      await tester.pumpWidget(harness.app);
      await _waitFor(tester, find.byType(OnboardingScreen));

      final en = AppLocalizationsEn();
      final ne = AppLocalizationsNe();
      final query = tester
          .element(find.byType(OnboardingScreen))
          .read<SecurityQueryBloc>();
      debugPrint('INTEGRATION: welcome step');
      expect(find.text(en.welcomeTitle), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(en.privateByDesign), findsOneWidget);
      expect(find.text(en.worksOffline), findsOneWidget);
      debugPrint('INTEGRATION: privacy step and back navigation');
      await tester.tap(find.text(en.back));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(en.welcomeTitle), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(en.makeItYours), findsOneWidget);
      debugPrint('INTEGRATION: appearance, theme, accent, and language');
      await tester.tap(find.text(en.themeDark));
      await _waitUntil(tester, () => query.state.themeMode == 'dark');
      final accent = find.byKey(const ValueKey('onboarding-accent-mint'));
      await tester.ensureVisible(accent);
      await tester.tap(accent);
      await _waitUntil(tester, () => query.state.accentColor == 'mint');
      final nepali = find.text(en.languageNepali);
      await tester.ensureVisible(nepali);
      await tester.tap(nepali);
      await _waitUntil(tester, () => query.state.localeCode == 'ne');
      expect(find.text(ne.makeItYours), findsOneWidget);
      await tester.tap(find.text(ne.languageEnglish));
      await _waitUntil(tester, () => query.state.localeCode == 'en');
      expect(harness.settingsData['authly.theme_mode'], 'dark');
      expect(harness.settingsData['authly.accent_color'], 'mint');
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(en.setProtection), findsOneWidget);
      debugPrint(
        'INTEGRATION: device protection, confirmation cancellation, and disable',
      );
      await tester.tap(find.byType(SwitchListTile));
      await _waitUntil(tester, () => query.state.appLockEnabled);
      expect(await harness.store.requiresAuthentication(), isTrue);
      await tester.tap(find.byType(SwitchListTile));
      await _waitFor(tester, find.text(en.disableDeviceAuthTitle));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(en.keepProtection));
      await tester.pump(const Duration(milliseconds: 300));
      expect(query.state.appLockEnabled, isTrue);
      await tester.tap(find.byType(SwitchListTile));
      await _waitFor(tester, find.text(en.disableDeviceAuthTitle));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(en.protectionDisable));
      await _waitUntil(tester, () => !query.state.appLockEnabled);
      expect(await harness.store.requiresAuthentication(), isFalse);
      debugPrint(
        'INTEGRATION: cancel password setup without completing onboarding',
      );
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await _waitFor(tester, find.byType(TransferPasswordDialog));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('vault-password-cancel')));
      await _waitUntil(
        tester,
        () => find.byType(TransferPasswordDialog).evaluate().isEmpty,
      );
      expect(harness.settingsData['authly.onboarding.complete'], isNull);
      debugPrint('INTEGRATION: password checklist and validation');
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await _waitFor(tester, find.byType(TransferPasswordDialog));
      await tester.pump(const Duration(milliseconds: 300));
      expect(harness.settingsData['authly.onboarding.complete'], isNull);
      expect(_checked(tester, 'length'), isFalse);

      await _type(tester, 'vault-password-input', 'weak');
      expect(_checked(tester, 'lowercase'), isTrue);
      expect(_checked(tester, 'uppercase'), isFalse);
      expect(_checked(tester, 'number'), isFalse);
      expect(_checked(tester, 'special'), isFalse);
      await _type(tester, 'vault-password-confirmation', 'weak');
      await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      await tester.pump();
      expect(find.byType(TransferPasswordDialog), findsOneWidget);
      expect(harness.settingsData['authly.onboarding.complete'], isNull);

      const password = 'Integration123!';
      await _type(tester, 'vault-password-input', 'Aa1!${'a' * 61}');
      expect(_checked(tester, 'length'), isFalse);
      await _type(tester, 'vault-password-input', password);
      await _type(tester, 'vault-password-confirmation', 'Mismatch123!');
      expect(_checked(tester, 'match'), isFalse);
      await _type(tester, 'vault-password-confirmation', password);
      for (final rule in [
        'length',
        'uppercase',
        'lowercase',
        'number',
        'special',
        'match',
      ]) {
        expect(_checked(tester, rule), isTrue, reason: rule);
      }
      debugPrint('INTEGRATION: finish setup and encrypted account storage');
      await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      await _waitFor(tester, find.byType(HomeScreen));
      await _waitFor(tester, find.text('Integration service'));
      expect(harness.settingsData['authly.onboarding.complete'], 'true');
      expect(await harness.store.requiresPassword(), isTrue);
      expect(
        harness.accountData.values.any(
          (value) => value?.contains(TestAppHarness.publicTestSecret) ?? false,
        ),
        isFalse,
      );
      expect(
        harness.keyData.values.any(
          (value) => value?.contains(password) ?? false,
        ),
        isFalse,
      );

      final security = tester
          .element(find.byType(HomeScreen))
          .read<SecurityQueryBloc>();
      debugPrint('INTEGRATION: background lock');
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _waitFor(tester, find.byKey(const ValueKey('vault-unlock')));
      expect(harness.guard.isUnlocked, isFalse);
      await expectLater(harness.store.read(), throwsStateError);

      await tester.tap(find.byKey(const ValueKey('vault-unlock')));
      await _waitFor(
        tester,
        find.byKey(const ValueKey('vault-password-input')),
      );
      debugPrint('INTEGRATION: reject wrong unlock password');
      await _type(tester, 'vault-password-input', 'Incorrect123!');
      await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      await _waitUntil(
        tester,
        () =>
            security.state.status == SecurityQueryStatus.loaded &&
            security.state.isLocked,
      );
      expect(harness.guard.isUnlocked, isFalse);
      expect(find.byType(HomeScreen), findsNothing);

      await tester.tap(find.byKey(const ValueKey('vault-unlock')));
      await _waitFor(
        tester,
        find.byKey(const ValueKey('vault-password-input')),
      );
      debugPrint('INTEGRATION: unlock and restore accounts');
      await _type(tester, 'vault-password-input', password);
      await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      await _waitFor(tester, find.text('Integration service'));
      expect(harness.guard.isUnlocked, isTrue);
      final restored = await harness.accounts.loadAccounts();
      expect(restored.single.secret == TestAppHarness.publicTestSecret, isTrue);

      debugPrint('INTEGRATION: encrypted export round trip');
      const codec = AccountTransferCodec();
      final backup = AccountTransfer(restored, await harness.store.readTags());
      final exported = await harness.store.encryptExport(
        codec.encode(backup, TransferFormat.json),
      );
      final decrypted = await TransferPasswordCipher().decrypt(
        exported,
        password,
      );
      expect(codec.decode(decrypted, TransferFormat.json).accounts, restored);
      await expectLater(
        TransferPasswordCipher().decrypt(exported, 'Incorrect123!'),
        throwsFormatException,
      );
      debugPrint('INTEGRATION: opened backup waits for unlock, then previews');
      final opened = tester
          .element(find.byType(HomeScreen))
          .read<OpenedTransferService>();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _waitFor(tester, find.byKey(const ValueKey('vault-unlock')));
      opened.receive({
        'name': 'backup.tokn',
        'bytes': Uint8List.fromList(utf8.encode(exported)),
      });
      await tester.pump(const Duration(milliseconds: 200));
      expect(opened.hasPending, isTrue);
      expect(find.byType(AccountTransferScreen), findsNothing);
      await tester.tap(find.byKey(const ValueKey('vault-unlock')));
      await _waitFor(
        tester,
        find.byKey(const ValueKey('vault-password-input')),
      );
      await _type(tester, 'vault-password-input', password);
      await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      await _waitFor(tester, find.byType(AccountTransferScreen));
      await _waitFor(
        tester,
        find.byKey(const ValueKey('vault-password-input')),
      );
      await _type(tester, 'vault-password-input', password);
      await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      await _waitFor(tester, find.text(en.transferReview));
      expect(opened.hasPending, isFalse);
      expect((await harness.accounts.loadAccounts()).length, restored.length);
      expect(find.text(en.transferConfirm), findsOneWidget);
      // Warm opening another file replaces the preview without reopening a picker.
      opened.receive({
        'name': 'second.tokn',
        'bytes': Uint8List.fromList(utf8.encode(exported)),
      });
      await _waitFor(
        tester,
        find.byKey(const ValueKey('vault-password-input')),
      );
      await tester.tap(find.byKey(const ValueKey('vault-password-cancel')));
      await _waitUntil(
        tester,
        () => find.byType(TransferPasswordDialog).evaluate().isEmpty,
      );
      expect((await harness.accounts.loadAccounts()).length, restored.length);
      debugPrint(
        'INTEGRATION: device authentication reopens vault without password',
      );
      await harness.security.setAppLockEnabled(true);
      appRouter.go('/settings');
      security.add(const SecurityQueryEvent.refresh());
      await _waitUntil(tester, () => security.state.appLockEnabled);
      final biometricToggle = find.byKey(
        const ValueKey('biometric-vault-unlock'),
      );
      await _waitFor(tester, biometricToggle);
      await tester.ensureVisible(biometricToggle);
      await tester.tap(biometricToggle);
      await _waitFor(
        tester,
        find.byKey(const ValueKey('vault-password-input')),
      );
      await _type(tester, 'vault-password-input', 'Wrong123!');
      await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      await _waitFor(tester, find.text(en.vaultPasswordIncorrect));
      expect(security.state.biometricUnlockEnabled, isFalse);
      await _type(tester, 'vault-password-input', password);
      await _waitUntil(
        tester,
        () =>
            find.text(en.vaultPasswordIncorrect).evaluate().isEmpty &&
            tester
                    .widget<FilledButton>(
                      find.byKey(const ValueKey('vault-password-submit')),
                    )
                    .onPressed !=
                null,
      );
      await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      await tester.pump();
      await _waitUntil(
        tester,
        () =>
            security.state.biometricUnlockEnabled ||
            find.text(en.vaultPasswordIncorrect).evaluate().isNotEmpty ||
            find.text(en.transferFailed).evaluate().isNotEmpty,
      );
      expect(
        security.state.biometricUnlockEnabled,
        isTrue,
        reason:
            'saved=${harness.settingsData["tokn.biometric_unlock.enabled"]}, unlocked=${harness.guard.isUnlocked}, error=${find.text(en.transferFailed).evaluate().isNotEmpty}',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      harness.guard.lock();
      appRouter.go('/');
      await tester.pumpWidget(harness.app);
      await _waitFor(tester, find.byType(HomeScreen));
      await _waitFor(tester, find.text('Integration service'));
      expect(find.byType(TransferPasswordDialog), findsNothing);
      final quickExport = await harness.store.encryptExport('biometric export');
      expect(
        await TransferPasswordCipher().decrypt(quickExport, password),
        'biometric export',
      );
      debugPrint(
        'INTEGRATION: all onboarding, file-opening and biometric unlock steps passed',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
