import 'dart:async';

import 'package:authora/core/router/route_names.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/repositories/tag_repository.dart';
import 'package:authora/data/services/account_access_guard.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/authenticator/bloc/query/account_details_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/ui/core/account_tag_picker.dart';
import 'package:authora/ui/features/add_account/views/edit_account_page.dart';
import 'package:authora/ui/features/home/views/account_code_card.dart';
import 'package:authora/ui/features/home/views/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mocktail/mocktail.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../support/security_mutation_sync.dart';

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
  return repository;
}

Future<_MockSecurityRepository> _pumpHome(
  WidgetTester tester,
  AuthenticatorRepository repository, {
  bool hideCodes = false,
  bool showNextCode = false,
  bool tapToCopyEnabled = true,
  bool showAccountName = true,
  bool gridViewEnabled = false,
  Size size = const Size(800, 2400),
  double textScale = 1,
  bool withPlaceholderRoute = false,
  _MockSecurityRepository? securityOverride,
}) async {
  // Tall surface so every card is built (ListView lazily builds items).
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  final security = securityOverride ?? _MockSecurityRepository();
  var gridView = gridViewEnabled;
  if (securityOverride == null) {
    when(() => security.setGridViewEnabled(any())).thenAnswer((
      invocation,
    ) async {
      gridView = invocation.positionalArguments.single as bool;
    });
    when(security.loadSettings).thenAnswer(
      (_) async => SecuritySettings(
        appLockEnabled: false,
        screenPrivacyEnabled: true,
        hideCodes: hideCodes,
        showNextCode: showNextCode,
        tapToCopyEnabled: tapToCopyEnabled,
        showAccountName: showAccountName,
        gridViewEnabled: gridView,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
      ),
    );
    when(security.loadDeferredSettings).thenAnswer(
      (_) async => SecurityDeferredSettings(
        hideCodes: hideCodes,
        showNextCode: showNextCode,
        tapToCopyEnabled: tapToCopyEnabled,
        onlineIconsEnabled: false,
        showAccountName: showAccountName,
        accountSort: 'oldest',
        gridViewEnabled: gridView,
      ),
    );
  }
  when(
    () => security.setScreenPrivacyEnabled(any()),
  ).thenAnswer((_) async {});
  when(
    () => security.copySensitiveCode(any()),
  ).thenAnswer((_) async {});
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthenticatorRepository>.value(value: repository),
        RepositoryProvider<SecurityRepository>.value(value: security),
        RepositoryProvider(
          create: (_) => NativeInteractionTracker(),
          dispose: (tracker) => tracker.dispose(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthBloc(security)..add(const AuthEvent.load()),
          ),
          BlocProvider(
            create: (_) =>
                TagQueryBloc(TagRepository(repository))
                  ..add(const TagQueryEvent.load()),
          ),
          BlocProvider(
            create: (_) => TagMutationBloc(TagRepository(repository)),
          ),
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
        // MaterialApp.router so editor navigation uses the real named
        // routes (/edit/:id), exactly as in production.
        child: SecurityMutationSync(
          child: MaterialApp.router(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => const HomeScreen(),
                ),
                if (withPlaceholderRoute)
                  GoRoute(
                    path: '/other',
                    builder: (context, state) =>
                        const Scaffold(body: Text('Other')),
                  ),
                GoRoute(
                  path: '/edit/:id',
                  name: RouteNames.editAccount,
                  builder: (context, state) {
                    final accountId = state.pathParameters['id']!;
                    return BlocProvider(
                      create: (_) =>
                          AccountDetailsQueryBloc(repository)
                            ..add(AccountDetailsRequested(accountId)),
                      child: EditAccountPage(accountId: accountId),
                    );
                  },
                ),
              ],
            ),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
          ),
        ),
      ),
    ),
  );
  // Explicit pumps: the shared 1s ticker never lets pumpAndSettle settle.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
  return security;
}

void main() {
  testWidgets('card orders service, account, tags and codes with current left', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final account = (await repository.loadAccounts()).firstWhere(
      (a) => a.issuer == 'GitHub',
    );
    await repository.updateDetails(id: account.id, tags: ['Work']);
    await _pumpHome(tester, repository, showNextCode: true);
    final code = tester
        .element(find.byType(HomeScreen))
        .read<AuthenticatorQueryBloc>()
        .state
        .codes
        .firstWhere((c) => c.accountId == account.id);
    String format(String value) =>
        '${value.substring(0, value.length ~/ 2)} ${value.substring(value.length ~/ 2)}';
    final current = find.text(format(code.code));
    final next = find.text(format(code.nextCode!));
    expect(
      tester.getTopLeft(find.text('GitHub')).dy,
      lessThan(tester.getTopLeft(find.text('dev@example.com')).dy),
    );
    expect(
      tester.getTopLeft(find.text('dev@example.com')).dy,
      lessThan(tester.getTopLeft(current).dy),
    );
    expect(tester.getTopLeft(current).dx, lessThan(tester.getTopLeft(next).dx));
    expect(
      tester
          .getBottomLeft(
            find.descendant(
              of: find.byType(Card).first,
              matching: find.text('Work'),
            ),
          )
          .dy,
      lessThan(tester.getTopLeft(current).dy),
    );
    expect(
      tester.widget<Text>(current).style!.fontSize,
      greaterThan(tester.widget<Text>(next).style!.fontSize!),
    );
  });

  testWidgets('grid toggle saves preference and switches back to list', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final security = await _pumpHome(tester, repository);
    expect(find.byKey(const ValueKey('account-list')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('toggle-card-layout')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    verify(() => security.setGridViewEnabled(true)).called(1);
    expect(find.byKey(const ValueKey('account-grid')), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('GitHub')).dy,
      tester.getTopLeft(find.text('Bank')).dy,
    );
    await tester.tap(find.byKey(const ValueKey('toggle-card-layout')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    verify(() => security.setGridViewEnabled(false)).called(1);
    expect(find.byKey(const ValueKey('account-list')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed grid preference leaves the current list usable', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final security = await _pumpHome(tester, repository);
    when(() => security.setGridViewEnabled(true))
        .thenThrow(StateError('failed'));
    await tester.tap(find.byKey(const ValueKey('toggle-card-layout')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('account-list')), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const ValueKey('toggle-card-layout')))
          .onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  for (final config in [
    (width: 360.0, scale: 1.0),
    (width: 800.0, scale: 1.0),
    (width: 1280.0, scale: 1.0),
    (width: 360.0, scale: 1.5),
  ]) {
    testWidgets(
      'saved grid fits ${config.width} at ${config.scale}x and retains filtering',
      (tester) async {
        final repository = await _seedRepository({});
        final account = (await repository.loadAccounts()).firstWhere(
          (a) => a.issuer == 'GitHub',
        );
        await repository.updateDetails(
          id: account.id,
          tags: ['Work', 'A longer personal account tag'],
        );
        await _pumpHome(
          tester,
          repository,
          gridViewEnabled: true,
          showNextCode: true,
          size: Size(config.width, 2400),
          textScale: config.scale,
        );
        expect(
          find.byKey(
            ValueKey(config.width >= 600 ? 'account-grid' : 'account-list'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(
          find.byKey(const ValueKey('tag-filter-Work')),
        );
        await tester.tap(find.byKey(const ValueKey('tag-filter-Work')));
        await tester.pump();
        expect(find.text('GitHub'), findsOneWidget);
        expect(find.text('Bank'), findsNothing);
        expect(
          find.byKey(
            ValueKey(config.width >= 600 ? 'account-grid' : 'account-list'),
          ),
          findsOneWidget,
        );
        await tester.longPress(find.text('GitHub'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Edit account'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'search and tags stay visible, combine, and clear independently',
    (tester) async {
      final repository = await _seedRepository({});
      final accounts = await repository.loadAccounts();
      final github = accounts.firstWhere((a) => a.issuer == 'GitHub');
      final bank = accounts.firstWhere((a) => a.issuer == 'Bank');
      await repository.updateDetails(id: github.id, tags: ['Work']);
      await repository.updateDetails(id: bank.id, tags: ['Workplace']);
      await TagRepository(repository).createTag('Unused');
      await _pumpHome(tester, repository);
      expect(find.byKey(const ValueKey('home-search')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-tags')), findsOneWidget);
      expect(find.byKey(const ValueKey('tag-filter-Work')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tag-filter-Work')));
      await tester.pump();
      expect(find.text('GitHub'), findsOneWidget);
      expect(find.text('Bank'), findsNothing);
      await tester.enterText(find.byKey(const ValueKey('home-search')), 'Bank');
      await tester.pump();
      expect(find.text('No matching accounts'), findsOneWidget);
      expect(find.byKey(const ValueKey('home-tags')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('clear-search')));
      await tester.pump();
      expect(find.text('GitHub'), findsOneWidget);
      expect(find.text('Bank'), findsNothing);
      await tester.enterText(find.byKey(const ValueKey('home-search')), 'Bank');
      await tester.pump();
      await tester.tap(find.text('Clear filters'));
      await tester.pump();
      expect(find.text('Bank'), findsOneWidget);
      expect(find.text('GitHub'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('home-search')))
            .controller!
            .text,
        isEmpty,
      );
      await tester.tap(find.byKey(const ValueKey('tag-filter-Unused')));
      await tester.pump();
      expect(find.text('No matching accounts'), findsOneWidget);
      expect(find.byTooltip('Add account'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('edit saves names and notes without changing the token secret', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final before = (await repository.loadAccounts()).firstWhere(
      (a) => a.issuer == 'GitHub',
    );
    await _pumpHome(tester, repository);
    await tester.longPress(find.text('GitHub'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Edit account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    Finder field(String name) => find.byWidgetPredicate(
      (widget) =>
          widget is ReactiveTextField<String> && widget.formControlName == name,
    );
    await tester.enterText(field('issuer'), 'GitHub Work');
    await tester.enterText(field('label'), 'work@example.com');
    await tester.enterText(field('notes'), 'Recovery contact: help desk');
    await tester.tap(find.text('Save account'));
    await tester.pumpAndSettle();
    final after = (await repository.loadAccounts()).firstWhere(
      (a) => a.id == before.id,
    );
    expect(after.issuer, 'GitHub Work');
    expect(after.label, 'work@example.com');
    expect(after.notes, 'Recovery contact: help desk');
    expect(after.secret, before.secret);
    expect(find.text('GitHub Work'), findsOneWidget);
  });

  testWidgets('cancelled QR authentication does not reveal a setup code', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final security = await _pumpHome(tester, repository);
    when(security.canAuthenticate).thenAnswer((_) async => true);
    when(security.authenticate).thenAnswer((_) async => false);
    await tester.longPress(find.text('GitHub'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Show QR code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('Authenticate to show the setup QR code.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'This QR code contains your setup key. Scan it to add this account on another device.',
      ),
      findsNothing,
    );
  });
  testWidgets('a visible button opens the same actions as a long press', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    await _pumpHome(tester, repository);
    await tester.tap(find.byTooltip('Options for GitHub'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Edit account'), findsOneWidget);
    expect(find.text('Move to trash'), findsOneWidget);
  });

  testWidgets('long press replaces menu and adds persistent tags', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final security = await _pumpHome(tester, repository);
    expect(find.byType(PopupMenuButton<void>), findsNothing);
    await tester.longPress(find.text('GitHub'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    for (final label in [
      'Edit account',
      'Show QR code',
      'Edit tags',
      'Move to trash',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    verifyNever(() => security.copySensitiveCode(any()));
    await tester.tap(find.text('Edit tags'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    for (final tag in ['Work', 'Personal']) {
      await tester.tap(find.text('New tag'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), tag);
      await tester.tap(find.widgetWithText(FilledButton, 'New tag'));
      await tester.pumpAndSettle();
    }
    final workPill = find.descendant(
      of: find.byType(AccountTagPicker),
      matching: find.text('Work'),
    );
    await tester.tap(workPill);
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(AccountTagPicker),
        matching: find.byIcon(LucideIcons.check),
      ),
      findsOneWidget,
    );
    await tester.tap(workPill);
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    final account = (await repository.loadAccounts()).firstWhere(
      (a) => a.issuer == 'GitHub',
    );
    expect(account.tags, unorderedEquals(['Work', 'Personal']));
    expect(
      await TagRepository(repository).loadTags(),
      containsAll(['Work', 'Personal']),
    );
    expect(
      find.descendant(of: find.byType(Card), matching: find.text('Work')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'QR sheet requires authentication and renders using qr directly',
    (tester) async {
      final repository = await _seedRepository({});
      final security = await _pumpHome(tester, repository);
      when(security.canAuthenticate).thenAnswer((_) async => true);
      when(security.authenticate).thenAnswer((_) async => true);
      await tester.longPress(find.text('GitHub'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Show QR code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      verify(security.authenticate).called(1);
      expect(
        find.text(
          'This QR code contains your setup key. Scan it to add this account on another device.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('sort icon opens sort sheet and saves the selected order', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final security = await _pumpHome(tester, repository);
    when(() => security.setAccountSort('nameAsc')).thenAnswer((_) async {});
    await tester.tap(find.byIcon(LucideIcons.arrowUpDown));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Name · A–Z'), findsOneWidget);
    expect(find.text('Name · Z–A'), findsOneWidget);
    expect(find.text('Added date · newest first'), findsOneWidget);
    expect(find.text('Added date · oldest first'), findsOneWidget);
    await tester.tap(find.text('Name · A–Z'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    verify(() => security.setAccountSort('nameAsc')).called(1);
    expect(find.text('Name · A–Z'), findsNothing);
    final bloc = tester
        .element(find.byType(HomeScreen))
        .read<AuthenticatorQueryBloc>();
    expect(bloc.state.codes.map((code) => code.issuer), [
      'Bank',
      'GitHub',
      'Steam',
    ]);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'next preview copies next while card background copies current',
    (tester) async {
      final repository = await _seedRepository({});
      final security = await _pumpHome(tester, repository, showNextCode: true);
      final bloc = tester
          .element(find.byType(HomeScreen))
          .read<AuthenticatorQueryBloc>();
      final item = bloc.state.codes.firstWhere((c) => c.kind == 'totp');
      final next = item.nextCode!;
      final middle = next.length ~/ 2;
      await tester.tap(
        find.text('${next.substring(0, middle)} ${next.substring(middle)}'),
      );
      await tester.pump();
      verify(() => security.copySensitiveCode(next)).called(1);
      verifyNever(() => security.copySensitiveCode(item.code));
      await tester.tap(find.text('GitHub'));
      await tester.pump();
      verify(() => security.copySensitiveCode(item.code)).called(1);
    },
  );
  testWidgets('hides account labels while keeping service names and codes', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    await _pumpHome(tester, repository, showAccountName: false);
    expect(find.text('dev@example.com'), findsNothing);
    expect(find.text('GitHub'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            RegExp(r'^\d{3} \d{3}$').hasMatch(widget.data!),
      ),
      findsOneWidget,
    );
  });
  for (final enabled in [true, false]) {
    testWidgets('tap to copy respects enabled=$enabled', (tester) async {
      final repository = await _seedRepository({});
      final security = await _pumpHome(
        tester,
        repository,
        tapToCopyEnabled: enabled,
      );
      expect(
        find.text('Tap a code to copy it'),
        findsNothing,
      );
      final code = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            RegExp(r'^\d{3} \d{3}$').hasMatch(widget.data!),
      );
      expect(code, findsOneWidget);
      await tester.tap(code);
      await tester.pump();
      if (enabled) {
        verify(() => security.copySensitiveCode(any())).called(1);
      } else {
        verifyNever(() => security.copySensitiveCode(any()));
      }
    });
  }
  testWidgets('tap to copy copies hidden codes without a second setting', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final security = await _pumpHome(
      tester,
      repository,
      hideCodes: true,
    );
    expect(find.text('••• •••'), findsOneWidget);
    await tester.tap(find.text('••• •••'));
    await tester.pump();
    verify(() => security.copySensitiveCode(any())).called(1);
    expect(
      find.text('Show verification codes in Settings to copy.'),
      findsNothing,
    );
  });

  testWidgets('renders type badges and formats per token kind', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    await _pumpHome(tester, repository);

    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('HOTP'), findsOneWidget);
    expect(find.text('Steam'), findsWidgets);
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

    expect(find.textContaining('•'), findsWidgets);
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

  testWidgets(
    'next code rolls into current without overflow on a narrow phone',
    (tester) async {
      final repository = await _seedRepository({});
      await _pumpHome(tester, repository, showNextCode: true);
      tester.view.physicalSize = const Size(360, 2400);
      await tester.pump();
      final context = tester.element(find.byType(HomeScreen));
      final bloc = context.read<AuthenticatorQueryBloc>();
      final current = bloc.state.codes.firstWhere(
        (code) => code.kind == 'totp',
      );
      final expected = current.nextCode!;
      final now = DateTime.now();
      bloc.add(
        AuthenticatorQueryEvent.tick(
          now.add(Duration(seconds: current.secondsRemaining!)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      expect(
        bloc.state.codes.firstWhere((code) => code.kind == 'totp').code,
        expected,
      );
      final middle = expected.length ~/ 2;
      expect(
        find.text(
          '${expected.substring(0, middle)} ${expected.substring(middle)}',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('codes stay hidden until the critical settings are loaded', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final security = _MockSecurityRepository();
    final gate = Completer<SecuritySettings>();
    when(security.loadSettings).thenAnswer((_) => gate.future);
    await _pumpHome(tester, repository, securityOverride: security);
    // The account list is already loaded, so only the privacy rule can be
    // masking the code and the account label here.
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('dev@example.com'), findsNothing);
    expect(find.textContaining('•••'), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            RegExp(r'^\d{3} \d{3}$').hasMatch(widget.data!),
      ),
      findsNothing,
    );
    gate.complete(
      const SecuritySettings(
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
    await tester.pump();
    await tester.pump();
    expect(find.text('dev@example.com'), findsOneWidget);
  });

  testWidgets('a covered Home ignores mutations and refreshes on return', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final security = await _pumpHome(
      tester,
      repository,
      withPlaceholderRoute: true,
    );
    final homeContext = tester.element(find.byType(HomeScreen));
    final mutation = homeContext.read<AuthenticatorMutationBloc>();
    final securityMutation = homeContext.read<SecurityMutationBloc>();
    final securityQuery = homeContext.read<SecurityQueryBloc>();
    final query = homeContext.read<AuthenticatorQueryBloc>();
    final securityStates = <SecurityQueryState>[];
    final subscription = securityQuery.stream.listen(securityStates.add);
    addTearDown(subscription.cancel);
    // Forget the startup loads (auth + security) so only Home's reactions to
    // the mutations below are counted.
    clearInteractions(security);
    final github = (await repository.loadAccounts()).firstWhere(
      (account) => account.issuer == 'GitHub',
    );

    GoRouter.of(homeContext).push('/other');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Other'), findsOneWidget);

    mutation.add(AuthenticatorMutationEvent.remove(github.id));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // The covered screen owns the mutation: Home neither notifies nor
    // reloads, so its stale list still contains the removed account.
    expect(find.byType(SnackBar), findsNothing);
    expect(
      query.state.codes.map((code) => code.accountId),
      contains(github.id),
    );
    verifyNever(security.loadSettings);

    GoRouter.of(tester.element(find.text('Other'))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(HomeScreen), findsOneWidget);

    securityMutation.add(const SecurityMutationEvent.setGridView(true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // A silent save on the current route reloads exactly once, through
    // refresh (never the loading status of load).
    verify(security.loadSettings).called(1);
    expect(securityStates, isNotEmpty);
    expect(
      securityStates.map((state) => state.status),
      everyElement(isNot(SecurityQueryStatus.loading)),
    );

    // Back on the current route the same listener reacts exactly once, with a
    // single snackbar and a single refresh.
    final bank = (await repository.loadAccounts()).firstWhere(
      (account) => account.issuer == 'Bank',
    );
    mutation.add(AuthenticatorMutationEvent.remove(bank.id));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      query.state.codes.map((code) => code.accountId),
      isNot(contains(bank.id)),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('copy confirmation waits for the copy to succeed', (
    tester,
  ) async {
    final repository = await _seedRepository({});
    final security = await _pumpHome(tester, repository);
    final copied = Completer<void>();
    when(
      () => security.copySensitiveCode(any()),
    ).thenAnswer((_) => copied.future);
    final tick = find.descendant(
      of: find.byType(AccountCodeCard),
      matching: find.byIcon(LucideIcons.check),
    );
    await tester.tap(find.text('GitHub'));
    await tester.pump();
    expect(tick, findsNothing);
    copied.complete();
    await tester.pump();
    await tester.pump();
    // The copied card shows a tick for four seconds, and no snackbar.
    expect(tick, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pump(const Duration(milliseconds: 3900));
    expect(tick, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tick, findsNothing);
  });

  testWidgets('copy failure shows a failure snackbar', (tester) async {
    final repository = await _seedRepository({});
    final security = await _pumpHome(tester, repository);
    when(
      () => security.copySensitiveCode(any()),
    ).thenAnswer((_) async => throw StateError('Clipboard unavailable'));
    await tester.tap(find.text('GitHub'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Could not copy the code. Try again.'), findsOneWidget);
  });

  testWidgets('photo picker failure shows a snackbar', (tester) async {
    final repository = await _seedRepository({});
    await _pumpHome(tester, repository);
    const channel = MethodChannel('plugins.flutter.io/image_picker');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      throw PlatformException(code: 'photo_access_denied');
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Add from gallery'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.text('Could not open your photos.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
