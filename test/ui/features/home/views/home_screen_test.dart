import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/ui/features/home/views/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

class _MockSecurityRepository extends Mock implements SecurityRepository {}

Future<AuthenticatorRepository> _seedRepository(
  Map<String, String?> backing,
) async {
  final storage = _MockSecureStorage();
  when(
    () => storage.read(key: any(named: 'key')),
  ).thenAnswer((invocation) async {
    final key = invocation.namedArguments[const Symbol('key')] as String;
    return backing[key];
  });
  when(
    () => storage.write(
      key: any(named: 'key'),
      value: any(named: 'value'),
    ),
  ).thenAnswer((invocation) async {
    final key = invocation.namedArguments[const Symbol('key')] as String;
    final value = invocation.namedArguments[const Symbol('value')] as String?;
    backing[key] = value;
  });
  when(
    () => storage.delete(key: any(named: 'key')),
  ).thenAnswer((invocation) async {
    final key = invocation.namedArguments[const Symbol('key')] as String;
    backing.remove(key);
  });
  final guard = AccountAccessGuard()..unlock();
  final repository = AuthenticatorRepository(
    store: SecureAccountStore(guard, storage: storage),
  );
  await repository.addManualTotp(
    issuer: 'GitHub',
    label: 'dev@example.com',
    secret: 'JBSWY3DPEHPK3PXP',
    confirmWeak: true,
  );
  await repository.addManualHotp(
    issuer: 'Bank',
    label: 'savings',
    secret: 'JBSWY3DPEHPK3PXP',
    counter: 7,
    confirmWeak: true,
  );
  await repository.addManualSteam(
    issuer: 'Steam',
    label: 'gamer',
    sharedSecret: 'MTIzNDU2Nzg5MDEyMzQ1Njc4OTA=',
  );
  await repository.addManualMotp(
    issuer: 'VPN',
    label: 'office',
    initSecret: '7ac61d4736f51a2b',
  );
  await repository.addFromUri(
    'otpauth://yaotp/Yandex:me?secret=LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI&pin=7586',
  );
  return repository;
}

Future<void> _pumpHome(
  WidgetTester tester,
  AuthenticatorRepository repository, {
  bool hideCodes = false,
  bool showNextCode = false,
}) async {
  // Tall surface so every card is built (ListView lazily builds items).
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  final security = _MockSecurityRepository();
  when(security.loadSettings).thenAnswer(
    (_) async => SecuritySettings(
      appLockEnabled: false,
      screenPrivacyEnabled: true,
      hideCodes: hideCodes,
      showNextCode: showNextCode,
      themeMode: 'system',
      accentColor: 'emerald',
      deviceAccent: null,
      onboardingComplete: true,
    ),
  );
  when(
    () => security.setScreenPrivacyEnabled(any()),
  ).thenAnswer((_) async {});
  when(
    () => security.copySensitiveCode(any()),
  ).thenAnswer((_) async {});
  await tester.pumpWidget(
    MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                AuthenticatorQueryBloc(repository)
                  ..add(const AuthenticatorQueryEvent.load()),
          ),
          BlocProvider(
            create: (_) => AuthenticatorMutationBloc(repository),
          ),
          BlocProvider(
            create: (_) =>
                SecurityQueryBloc(security)
                  ..add(const SecurityQueryEvent.load()),
          ),
          BlocProvider(
            create: (_) => SecurityMutationBloc(security),
          ),
        ],
        child: const HomeScreen(),
      ),
    ),
  );
  // Explicit pumps: the shared 1s ticker never lets pumpAndSettle settle.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

void main() {
  testWidgets('renders type badges and formats per token kind', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    await _pumpHome(tester, repository);

    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('HOTP'), findsOneWidget);
    expect(find.text('Steam'), findsWidgets);
    expect(find.text('Legacy'), findsWidgets);
    // TOTP cards carry no badge; numeric codes render grouped.
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            RegExp(r'^\d{3} \d{3}$').hasMatch(widget.data!),
      ),
      findsOneWidget,
    );
    // Steam codes render as five ungrouped characters.
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            RegExp(r'^[23456789BCDFGHJKMNPQRTVWXY]{5}$').hasMatch(widget.data!),
      ),
      findsOneWidget,
    );
    // HOTP cards show the counter and an explicit Generate action.
    expect(find.text('Counter 7'), findsNothing);
    expect(find.text('Generate a code to reveal it'), findsOneWidget);
    expect(find.text('Generate next code'), findsOneWidget);
    // Legacy PIN cards show PIN prompts instead of codes.
    expect(find.text('Enter PIN to reveal the code'), findsNWidgets(2));
  });

  testWidgets('Generate advances the HOTP counter exactly once', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    await _pumpHome(tester, repository);

    await tester.tap(find.text('Generate next code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    expect(find.text('Counter 7'), findsOneWidget);
    final accounts = await repository.loadAccounts();
    final hotp = accounts.firstWhere((a) => a.kind == 'hotp');
    expect((hotp.config as dynamic).counter, 8);
  });

  testWidgets('copying an HOTP code does not advance the counter', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    await _pumpHome(tester, repository);
    await tester.tap(find.text('Generate next code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    // Tap the HOTP code itself (ungrouped six digits), not Generate.
    final codeFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.data != null &&
          RegExp(r'^\d{6}$').hasMatch(widget.data!),
    );
    expect(codeFinder, findsOneWidget);
    await tester.tap(codeFinder);
    await tester.pump();

    final accounts = await repository.loadAccounts();
    final hotp = accounts.firstWhere((a) => a.kind == 'hotp');
    expect((hotp.config as dynamic).counter, 8);
  });

  testWidgets('hidden-code mode masks every code', (tester) async {
    final repository = await _seedRepository({});
    await _pumpHome(tester, repository, hideCodes: true);

    expect(find.textContaining('#'), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            RegExp(r'^\d{3} \d{3}$').hasMatch(widget.data!),
      ),
      findsNothing,
    );
  });

  testWidgets('next-code preview applies only to TOTP cards', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    await _pumpHome(tester, repository, showNextCode: true);

    // Only the TOTP card renders the rolling NEXT preview; HOTP, Steam,
    // and PIN-gated legacy cards never do.
    expect(find.text('NEXT'), findsOneWidget);
  });
}
