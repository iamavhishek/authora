import 'package:authora/app.dart';
import 'package:authora/core/router/app_router.dart';
import 'package:authora/core/router/route_paths.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/account_access_guard.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/features/add_account/views/add_account_menu.dart';
import 'package:authora/ui/features/add_account/views/add_account_sheet.dart';
import 'package:authora/ui/features/home/views/home_screen.dart';
import 'package:authora/ui/features/tags/views/tags_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _SecurityRepository extends Mock implements SecurityRepository {}

class _AuthenticatorRepository extends Mock
    implements AuthenticatorRepository {}

/// Starts the whole app with the real router and gates. The returned list
/// holds every answer the app gave Android to "do you handle Back?".
///
/// With predictive back (Android 16), Android doesn't ask when Back is pressed:
/// it uses the last answer, and false closes the app.
Future<List<bool>> _startApp(
  WidgetTester tester, {
  bool appLock = false,
}) async {
  final security = _SecurityRepository();
  final accounts = _AuthenticatorRepository();
  final tracker = NativeInteractionTracker();
  when(security.loadSettings).thenAnswer(
    (_) async => SecuritySettings(
      appLockEnabled: appLock,
      screenPrivacyEnabled: true,
      hideCodes: false,
      showNextCode: false,
      themeMode: 'system',
      accentColor: 'emerald',
      deviceAccent: null,
      onboardingComplete: true,
    ),
  );
  when(() => security.hasPasswordRequester).thenReturn(true);
  when(security.unlockAccounts).thenAnswer((_) async => true);
  when(security.finalizeAccountUnlock).thenAnswer((_) async {});
  when(security.hasDeviceLock).thenAnswer((_) async => true);
  when(() => security.setScreenPrivacyEnabled(true)).thenAnswer((_) async {});
  when(accounts.loadAccounts).thenAnswer((_) async => []);

  final reported = <bool>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
      reported.add(call.arguments as bool);
    }
    return null;
  });
  addTearDown(() async {
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    tracker.dispose();
  });
  // Flutter only reports to Android once the app is in the foreground.
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

  appRouter.go(RoutePaths.home);
  await tester.pumpWidget(
    AuthoraApp(
      authenticatorRepository: accounts,
      securityRepository: security,
      accountAccessGuard: AccountAccessGuard(),
      nativeInteractionTracker: tracker,
    ),
  );
  await tester.pumpAndSettle();
  return reported;
}

Future<void> _openAddSheet(WidgetTester tester) async {
  await tester.tap(find.byIcon(LucideIcons.plus).first);
  await tester.pumpAndSettle();
  expect(find.byType(AddAccountMenu), findsOneWidget);
}

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);

  testWidgets('Back returns to Codes from a page opened by a sheet', (
    tester,
  ) async {
    final reported = await _startApp(tester);
    expect(reported.last, isFalse, reason: 'Back on Codes leaves the app');

    await _openAddSheet(tester);
    await tester.tap(find.text('Enter setup key'));
    await tester.pumpAndSettle();
    expect(find.byType(AddAccountSheet), findsOneWidget);
    expect(reported.last, isTrue);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(AddAccountSheet), findsNothing);
    expect(reported.last, isFalse);
  }, variant: android);

  testWidgets('Back closes an open sheet, not the page under it', (
    tester,
  ) async {
    final reported = await _startApp(tester);
    appRouter.push(RoutePaths.tags);
    await tester.pumpAndSettle();
    showAdaptivePopup<void>(
      context: tester.element(find.byType(TagsScreen)),
      builder: (_) => const Text('Sheet'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sheet'), findsOneWidget);
    expect(reported.last, isTrue);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Sheet'), findsNothing);
    expect(find.byType(TagsScreen), findsOneWidget);
    expect(reported.last, isTrue);
  }, variant: android);

  testWidgets('Back from another tab returns to Codes', (tester) async {
    final reported = await _startApp(tester);
    for (final path in [RoutePaths.settings, RoutePaths.transfer]) {
      appRouter.go(path);
      await tester.pumpAndSettle();
      expect(reported.last, isTrue);

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(reported.last, isFalse);
    }
    expect(await tester.binding.handlePopRoute(), isFalse);
  }, variant: android);

  testWidgets('The lock screen hides an open sheet, and Back still works '
      'after unlocking', (tester) async {
    final reported = await _startApp(tester, appLock: true);
    appRouter.push(RoutePaths.tags);
    await tester.pumpAndSettle();
    final auth = tester.element(find.byType(TagsScreen)).read<AuthBloc>();
    showAdaptivePopup<void>(
      context: tester.element(find.byType(TagsScreen)),
      builder: (_) => const Text('Private sheet'),
    );
    await tester.pumpAndSettle();

    auth.add(const AuthEvent.lock(immediate: true));
    await tester.pumpAndSettle();
    expect(auth.state.isLocked, isTrue);
    expect(find.text('Private sheet'), findsNothing);

    auth.add(const AuthEvent.resume());
    await tester.pumpAndSettle();
    expect(find.text('Private sheet'), findsOneWidget);
    expect(reported.last, isTrue);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Private sheet'), findsNothing);
    expect(find.byType(TagsScreen), findsOneWidget);
    expect(reported.last, isTrue);
  }, variant: android);
}
