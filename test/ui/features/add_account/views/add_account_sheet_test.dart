import 'package:authora/core/router/route_names.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/repositories/tag_repository.dart';
import 'package:authora/data/services/enrollment_parser.dart';
import 'package:authora/domain/models/account_editor_details.dart';
import 'package:authora/domain/models/authenticator_account.dart';
import 'package:authora/domain/models/authenticator_config.dart';
import 'package:authora/domain/models/enrollment_preview.dart';
import 'package:authora/domain/models/hash_algorithm.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/ui/features/add_account/views/add_account_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:reactive_forms/reactive_forms.dart';

class _MockSecurityRepository extends Mock implements SecurityRepository {}

class _MockTagRepository extends Mock implements TagRepository {}

Widget _withTags(Widget child) {
  final repository = _MockTagRepository();
  when(repository.loadTags).thenAnswer((_) async => []);
  return MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => SecurityQueryBloc(_MockSecurityRepository())),
      BlocProvider(
        create: (_) =>
            TagQueryBloc(repository)..add(const TagQueryEvent.load()),
      ),
      BlocProvider(create: (_) => TagMutationBloc(repository)),
    ],
    child: child,
  );
}

class _MockAuthenticatorRepository extends Mock
    implements AuthenticatorRepository {}

Future<void> _pumpSheet(WidgetTester tester, {double textScale = 1}) async {
  final repository = _MockAuthenticatorRepository();
  await tester.pumpWidget(
    RepositoryProvider<AuthenticatorRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (_) => AuthenticatorMutationBloc(repository),
        child: _withTags(
          MaterialApp.router(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) =>
                      const Scaffold(body: AddAccountSheet()),
                ),
                GoRoute(
                  name: RouteNames.addAccount,
                  path: '/add',
                  builder: (context, state) =>
                      switch (state.uri.queryParameters['mode']) {
                        'scan' => const Scaffold(body: AddAccountSheet.scan()),
                        'manual' => const Scaffold(
                          body: AddAccountSheet.manual(),
                        ),
                        _ => const Scaffold(body: AddAccountSheet.gallery()),
                      },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _selectKind(WidgetTester tester, String label) async {
  await tester.tap(find.text('Time-based (TOTP)'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  await tester.tap(find.text(label).last);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

/// Opens the sheet as a modal (as the home screen does) so the success
/// pop on import has a route to close.
Future<AuthenticatorMutationBloc> _pumpSheetModal(
  WidgetTester tester,
  _MockAuthenticatorRepository repository,
) async {
  final bloc = AuthenticatorMutationBloc(repository);
  await tester.pumpWidget(
    // MaterialApp.router so the success pop uses go_router, as in production.
    MaterialApp.router(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) =>
                        RepositoryProvider<AuthenticatorRepository>.value(
                          value: repository,
                          child: BlocProvider.value(
                            value: bloc,
                            child: _withTags(const AddAccountSheet()),
                          ),
                        ),
                  ),
                  child: const Text('Open sheet'),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('Open sheet'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  return bloc;
}

void main() {
  testWidgets('edit reuses the add form with locked code settings', (
    tester,
  ) async {
    final repository = _MockAuthenticatorRepository();
    const account = AuthenticatorAccount(
      id: 'existing',
      issuer: 'GitHub',
      label: 'user@example.com',
      secret: 'JBSWY3DPEHPK3PXP',
      config: TotpConfig(
        algorithm: HashAlgorithm.sha256,
        digits: 8,
        periodSeconds: 60,
      ),
      notes: 'Existing notes',
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider(
          create: (_) => AuthenticatorMutationBloc(repository),
          child: _withTags(
            AddAccountSheet.edit(
              account: AccountEditorDetails.fromAccount(account),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final form = tester
        .widget<ReactiveForm>(find.byType(ReactiveForm))
        .formGroup;
    expect(form.control('issuer').value, 'GitHub');
    expect(form.control('label').value, 'user@example.com');
    expect(form.control('notes').value, 'Existing notes');
    expect(form.control('issuer').enabled, isTrue);
    expect(form.control('algorithm').value, HashAlgorithm.sha256);
    expect(form.control('digits').value, 8);
    expect(form.control('period').value, '60');
    for (final name in [
      'kind',
      'secret',
      'algorithm',
      'digits',
      'period',
      'counter',
      'pin',
    ]) {
      expect(form.control(name).disabled, isTrue);
    }
    expect(form.control('secret').value, isNot(account.secret));
    expect(find.text('Edit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  setUpAll(() {
    registerFallbackValue(
      const EnrollmentDraft(
        account: AuthenticatorAccount(
          id: 'fallback',
          issuer: 'fallback',
          label: 'fallback',
          secret: 'JBSWY3DPEHPK3PXP',
          config: TotpConfig(
            algorithm: HashAlgorithm.sha1,
            digits: 6,
            periodSeconds: 30,
          ),
        ),
      ),
    );
  });

  testWidgets('manual TOTP form shows algorithm and period fields', (
    tester,
  ) async {
    await _pumpSheet(tester);
    expect(find.text('Service'), findsOneWidget);
    expect(find.text('Algorithm'), findsOneWidget);
    expect(find.text('Period (seconds)'), findsOneWidget);
  });

  testWidgets('manual entry stays usable on a narrow phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpSheet(tester, textScale: 2);
    await tester.scrollUntilVisible(
      find.text('Algorithm'),
      160,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.scrollUntilVisible(
      find.text('Digits'),
      160,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.scrollUntilVisible(
      find.text('Period (seconds)'),
      160,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.takeException(), isNull);
    final form = tester
        .widget<ReactiveForm>(find.byType(ReactiveForm))
        .formGroup;
    expect(form.control('digits').value, 6);
    expect(form.control('period').value, '30');
  });

  testWidgets('HOTP form reveals the counter field', (tester) async {
    await _pumpSheet(tester);
    await _selectKind(tester, 'Counter-based (HOTP)');
    expect(find.text('Initial counter'), findsOneWidget);
  });

  testWidgets('Steam form shows the offline-only notice', (tester) async {
    await _pumpSheet(tester);
    await _selectKind(tester, 'Steam Guard');
    expect(find.text('Shared secret'), findsOneWidget);
    expect(
      find.textContaining('Trade and market confirmations'),
      findsOneWidget,
    );
  });

  testWidgets('legacy forms show compatibility warnings', (tester) async {
    await _pumpSheet(tester);
    await _selectKind(tester, 'Mobile-OTP (Legacy)');
    expect(find.textContaining('legacy format'), findsWidgets);
  });

  testWidgets('review shows parsed details and imports on confirm', (
    tester,
  ) async {
    final repository = _MockAuthenticatorRepository();
    const preview = EnrollmentPreview(
      issuer: 'Example',
      label: 'user@example.com',
      kind: 'hotp',
      algorithm: 'SHA1',
      digits: 6,
      counter: 7,
      requiresWeakConfirmation: false,
    );
    const draft = EnrollmentDraft(
      account: AuthenticatorAccount(
        id: 'draft-1',
        issuer: 'Example',
        label: 'user@example.com',
        secret: 'JBSWY3DPEHPK3PXP',
        config: HotpConfig(
          algorithm: HashAlgorithm.sha1,
          digits: 6,
          counter: 7,
        ),
      ),
    );
    when(() => repository.preview(any())).thenReturn((preview, draft));
    when(() => repository.addDraft(any())).thenAnswer((_) async {});
    final bloc = await _pumpSheetModal(tester, repository);
    bloc.add(const AuthenticatorMutationEvent.previewEnrollment('uri'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Counter-based (HOTP)'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Standard'), findsOneWidget);
    await tester.tap(find.text('Import'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    verify(() => repository.addDraft(any())).called(1);
    // The sheet closes on success.
    expect(find.text('Counter-based (HOTP)'), findsNothing);
    await tester.runAsync(bloc.close);
  });

  testWidgets('weak review requires the weak-key confirmation', (
    tester,
  ) async {
    final repository = _MockAuthenticatorRepository();
    const preview = EnrollmentPreview(
      issuer: 'Example',
      label: 'user@example.com',
      kind: 'totp',
      requiresWeakConfirmation: true,
      strengthMessage: 'Only 40 bits.',
    );
    const draft = EnrollmentDraft(
      account: AuthenticatorAccount(
        id: 'draft-1',
        issuer: 'Example',
        label: 'user@example.com',
        secret: '2FASTEST',
        config: TotpConfig(
          algorithm: HashAlgorithm.sha1,
          digits: 6,
          periodSeconds: 30,
        ),
      ),
      requiresWeakConfirmation: true,
    );
    when(() => repository.preview(any())).thenReturn((preview, draft));
    when(() => repository.addDraft(any())).thenAnswer((_) async {});
    final bloc = await _pumpSheetModal(tester, repository);
    bloc.add(const AuthenticatorMutationEvent.previewEnrollment('uri'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Weak secret'), findsOneWidget);
    expect(find.text('Import weak key'), findsOneWidget);
    await tester.tap(find.text('Import weak key'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    verify(() => repository.addDraft(any())).called(1);
    await tester.runAsync(bloc.close);
  });
}
