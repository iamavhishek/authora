import 'dart:convert';
import 'dart:typed_data';

import 'package:authora/core/router/app_router.dart';
import 'package:authora/data/services/account_transfer_codec.dart';
import 'package:authora/data/services/opened_transfer_service.dart';
import 'package:authora/data/services/password_key_derivation.dart';
import 'package:authora/data/services/remembered_vault_password.dart';
import 'package:authora/data/services/transfer_password_cipher.dart';
import 'package:authora/domain/models/account_transfer.dart';
import 'package:authora/l10n/app_localizations_en.dart';
import 'package:authora/l10n/app_localizations_ne.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/ui/features/home/views/home_screen.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:authora/ui/features/security/views/app_pin_dialog.dart';
import 'package:authora/ui/features/security/views/app_pin_screen.dart';
import 'package:authora/ui/features/settings/views/settings_screen.dart';
import 'package:authora/ui/features/transfer/views/account_transfer_screen.dart';
import 'package:authora/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:material_ui/material_ui.dart';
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

Future<void> _pressPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    final key = find.byKey(ValueKey('pin-digit-$digit'));
    await tester.ensureVisible(key);
    await tester.pump();
    await tester.tap(key);
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('package password derivation matches existing vault keys', (
    tester,
  ) async {
    final salt = List<int>.generate(16, (index) => index);
    for (final vector in {
      'Vault123!': 'XKSHv+uU5cY+kT5fFvlJ89JNbmF0UJIFWlnrZWMhRp4=',
      'Vaulté123!🔐': 'Kw4aBIWXKtRH3523ddtF+Rq341Bx5rzaO7XyEP+9xaQ=',
    }.entries) {
      final key = await PasswordKeyDerivation.derive(vector.key, salt, 1000);
      expect(base64Encode(await key.extractBytes()), vector.value);
    }
    for (final rounds in [100000, 600000]) {
      final stopwatch = Stopwatch()..start();
      await PasswordKeyDerivation.derive('Vault123!', salt, rounds);
      debugPrint(
        'INTEGRATION: $rounds-round package password derivation: ${stopwatch.elapsedMilliseconds}ms',
      );
    }
  });

  testWidgets(
    'onboarding saves the password securely and automatically restores vault access',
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
      await tester.tap(
        find.widgetWithText(SwitchListTile, en.requireDeviceAuth),
      );
      await _waitUntil(tester, () => query.state.appLockEnabled);
      expect(await harness.store.requiresAuthentication(), isFalse);
      await tester.tap(
        find.widgetWithText(SwitchListTile, en.requireDeviceAuth),
      );
      await _waitFor(tester, find.text(en.disableDeviceAuthTitle));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(en.keepProtection));
      await tester.pump(const Duration(milliseconds: 300));
      expect(query.state.appLockEnabled, isTrue);
      await tester.tap(
        find.widgetWithText(SwitchListTile, en.requireDeviceAuth),
      );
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
        harness.settingsData.containsKey(RememberedVaultPassword.legacyKey),
        isFalse,
      );
      expect(
        jsonDecode(
          harness.settingsData[RememberedVaultPassword.recordKey]!,
        )['password'],
        password,
      );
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

      debugPrint(
        'INTEGRATION: secure-storage password unlock after backgrounding',
      );
      final security = tester.element(find.byType(HomeScreen)).read<AuthBloc>();
      security.add(const AuthEvent.lock());
      await _waitUntil(tester, () => !harness.guard.isUnlocked);
      security.add(const AuthEvent.resume());
      await _waitUntil(tester, () => harness.guard.isUnlocked);
      await _waitFor(tester, find.text('Integration service'));
      expect(find.byType(TransferPasswordDialog), findsNothing);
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
      debugPrint('INTEGRATION: opened backup requests its source password');
      final opened = tester
          .element(find.byType(HomeScreen))
          .read<OpenedTransferService>();
      opened.receive({
        'name': 'backup.authora',
        'bytes': Uint8List.fromList(utf8.encode(exported)),
      });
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
        'name': 'second.authora',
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
        'INTEGRATION: app authentication uses the saved vault password',
      );
      await harness.security.setAppLockEnabled(true);
      expect(
        (await harness.security.loadSettings()).biometricUnlockEnabled,
        isTrue,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      harness.guard.lock();
      appRouter.go('/');
      await tester.pumpWidget(harness.app);
      if (!RememberedVaultPassword.supportsBiometricProtection) {
        // Desktop biometrics cannot retain a protected reusable password.
        await _waitFor(tester, find.byKey(const ValueKey('vault-unlock')));
        await tester.tap(find.byKey(const ValueKey('vault-unlock')));
        await _waitFor(
          tester,
          find.byKey(const ValueKey('vault-password-input')),
        );
        await _type(tester, 'vault-password-input', password);
        await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
      }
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
  testWidgets(
    'device without biometrics uses an app PIN before any vault access',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final harness = TestAppHarness();
      await harness.initialize(secureScreenLock: false);
      addTearDown(harness.dispose);
      final en = AppLocalizationsEn();
      await harness.security.setupVaultPassword(() async => 'Vault123!');
      await harness.security.setOnboardingComplete();
      expect(await harness.security.canProtectApp(), isFalse);
      appRouter.go('/');
      await tester.pumpWidget(harness.app);
      await _waitFor(tester, find.text('Integration service'));
      appRouter.go('/settings');
      await _waitFor(tester, find.byType(SettingsScreen));
      final query = tester
          .element(find.byType(SettingsScreen))
          .read<SecurityQueryBloc>();
      final encryptedAccounts = Map.of(harness.accountData);
      final encryptedKeys = Map.of(harness.keyData);
      debugPrint('INTEGRATION: create and confirm the app PIN with our keypad');
      await tester.ensureVisible(find.byKey(const ValueKey('app-pin-setting')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('app-pin-setting')));
      await _waitFor(tester, find.byType(AppPinScreen));
      await tester.tap(find.byKey(const ValueKey('app-pin-setting')));
      await _waitFor(tester, find.byType(AppPinDialog));
      expect(find.byType(TextField), findsNothing);
      await _pressPin(tester, '174829');
      await _waitFor(tester, find.text(AppLocalizationsEn().pinConfirmTitle));
      await _pressPin(tester, '174829');
      await _waitUntil(
        tester,
        () => query.state.appPinEnabled && query.state.appLockEnabled,
      );
      expect(await harness.security.canProtectApp(), isTrue);
      expect(harness.accountData, encryptedAccounts);
      expect(harness.keyData, encryptedKeys);

      debugPrint(
        'INTEGRATION: incorrect PIN cannot fetch the saved password or vault',
      );
      final auth = tester.element(find.byType(AppPinScreen)).read<AuthBloc>();
      auth.add(const AuthEvent.lock());
      await _waitUntil(tester, () => !harness.guard.isUnlocked);
      harness.accountReads.clear();
      harness.keyReads.clear();
      harness.settingsReads.clear();
      auth.add(const AuthEvent.resume());
      await _waitFor(tester, find.byType(AppPinDialog));
      await _pressPin(tester, '111111');
      await _waitFor(tester, find.text(AppLocalizationsEn().pinIncorrect));
      expect(harness.guard.isUnlocked, isFalse);
      expect(harness.accountReads, isEmpty);
      expect(harness.keyReads, isEmpty);
      expect(harness.settingsReads, isNot(contains('tokn.vault_password.v1')));
      await _pressPin(tester, '174829');
      await _waitUntil(tester, () => auth.state.secretsAccessible);
      await _waitFor(tester, find.byType(AppPinScreen));
      expect(harness.guard.isUnlocked, isTrue);
      expect(
        harness.settingsReads,
        contains(RememberedVaultPassword.recordKey),
      );
      expect(harness.accountData, encryptedAccounts);
      expect(harness.keyData, encryptedKeys);

      debugPrint('INTEGRATION: removing the PIN requires PIN verification');
      await tester.ensureVisible(find.byKey(const ValueKey('app-pin-remove')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('app-pin-remove')));
      await _waitFor(tester, find.byType(AppPinDialog));
      await _pressPin(tester, '174829');
      await _waitFor(
        tester,
        find.text(en.removePinWithoutDeviceLockMessage),
      );
      await tester.tap(find.text(en.remove));
      await _waitUntil(
        tester,
        () => !query.state.appPinEnabled && !query.state.appLockEnabled,
      );
      expect(await harness.security.hasAppPin(), isFalse);
      expect(await harness.security.canProtectApp(), isFalse);
      expect(harness.accountData, encryptedAccounts);
      expect(harness.keyData, encryptedKeys);
      expect(
        jsonDecode(
          harness.settingsData[RememberedVaultPassword.recordKey]!,
        )['password'],
        'Vault123!',
      );
      debugPrint('INTEGRATION: custom PIN setup, unlock and removal passed');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
