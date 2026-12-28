import 'package:authora/core/router/route_names.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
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
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/ui/features/add_account/views/add_account_sheet.dart';
import 'package:material_ui/material_ui.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter show TextField;
import 'package:flutter/services.dart';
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
  final accounts = _repo();
  when(accounts.loadAccounts).thenAnswer((_) async => []);
  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider(
        create: (_) => NativeInteractionTracker(),
        dispose: (tracker) => tracker.dispose(),
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => SecurityQueryBloc(_MockSecurityRepository()),
        ),
        BlocProvider(create: (_) => AuthenticatorQueryBloc(accounts)),
        BlocProvider(
          create: (_) =>
              TagQueryBloc(repository)..add(const TagQueryEvent.load()),
        ),
        BlocProvider(create: (_) => TagMutationBloc(repository)),
      ],
      child: child,
    ),
  );
}

class _MockAuthenticatorRepository extends Mock
    implements AuthenticatorRepository {}

_MockAuthenticatorRepository _repo() {
  final repository = _MockAuthenticatorRepository();
  when(() => repository.findExisting(any())).thenAnswer((_) async => null);
  return repository;
}

Future<void> _pumpSheet(WidgetTester tester, {double textScale = 1}) async {
  final repository = _repo();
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

Future<void> _openAdvanced(WidgetTester tester) async {
  final toggle = find.byKey(const ValueKey('advanced-options'));
  await tester.ensureVisible(toggle);
  await tester.tap(toggle);
  await tester.pump();
}

Future<void> _selectKind(WidgetTester tester, String label) async {
  await _openAdvanced(tester);
  await tester.ensureVisible(find.text(label));
  await tester.pump();
  await tester.tap(find.text(label));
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

/// Opens the full-screen gallery import route, pushing it so a failed pick can
/// pop back to the placeholder (as it does in production).
Future<void> _pumpGallery(
  WidgetTester tester,
  _MockAuthenticatorRepository repository, {
  String? imagePath,
}) async {
  await tester.pumpWidget(
    RepositoryProvider<AuthenticatorRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (_) => AuthenticatorMutationBloc(repository),
        child: _withTags(
          MaterialApp.router(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => Scaffold(
                    body: TextButton(
                      onPressed: () => context.push('/gallery'),
                      child: const Text('Open gallery'),
                    ),
                  ),
                ),
                GoRoute(
                  path: '/gallery',
                  builder: (context, state) => AddAccountSheet.gallery(
                    galleryImagePath: imagePath,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('Open gallery'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump();
}

void main() {
  testWidgets('edit reuses the add form with locked code settings', (
    tester,
  ) async {
    final repository = _repo();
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
    ]) {
      expect(form.control(name).disabled, isTrue);
    }
    expect(form.control('secret').value, isNot(account.secret));
    expect(find.text('Edit account'), findsOneWidget);
    // Locked settings are shown as facts, not as disabled inputs.
    expect(find.text('Setup key'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('SHA-256'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('60s'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  setUpAll(() {
    registerFallbackValue(
      const AuthenticatorAccount(
        id: 'fallback-account',
        issuer: 'fallback',
        label: 'fallback',
        secret: 'JBSWY3DPEHPK3PXP',
        config: TotpConfig(
          algorithm: HashAlgorithm.sha1,
          digits: 6,
          periodSeconds: 30,
        ),
      ),
    );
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
    expect(find.text('Algorithm'), findsNothing);
    await _openAdvanced(tester);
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
    await _openAdvanced(tester);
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

  testWidgets('fields announce the label shown above them', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpSheet(tester);
    for (final (index, label) in [
      'Service',
      'Account name',
      'Setup key',
    ].indexed) {
      expect(
        tester.getSemantics(find.byType(EditableText).at(index)).label,
        contains(label),
      );
    }
    semantics.dispose();
  });

  testWidgets('HOTP form reveals the counter field', (tester) async {
    await _pumpSheet(tester);
    await _selectKind(tester, 'Counter');
    expect(find.text('Initial counter'), findsOneWidget);
  });

  testWidgets('HOTP counter field shows its own value, not the TOTP period', (
    tester,
  ) async {
    await _pumpSheet(tester);
    await _selectKind(tester, 'Counter');
    final field = tester.widget<ReactiveTextField<String>>(
      find.byKey(const ValueKey('manual-counter-field')),
    );
    expect(field.formControlName, 'counter');
    // The displayed text must be the counter ('0'), never the stale period.
    final editable = find.descendant(
      of: find.byKey(const ValueKey('manual-counter-field')),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(editable).controller.text, '0');
    expect(find.text('30'), findsNothing);
  });

  testWidgets('Steam form shows the offline-only notice', (tester) async {
    await _pumpSheet(tester);
    await _selectKind(tester, 'Steam');
    expect(find.text('Shared secret'), findsOneWidget);
    expect(
      find.textContaining('Trade and market confirmations'),
      findsOneWidget,
    );
  });

  testWidgets('review shows parsed details and imports on confirm', (
    tester,
  ) async {
    final repository = _repo();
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
    await tester.ensureVisible(find.text('Import'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    verify(() => repository.addDraft(any())).called(1);
    // The sheet closes on success.
    expect(find.text('Counter-based (HOTP)'), findsNothing);
    await tester.runAsync(bloc.close);
  });

  testWidgets('re-adding a trashed account offers to restore it', (
    tester,
  ) async {
    final repository = _repo();
    const preview = EnrollmentPreview(
      issuer: 'Example',
      label: 'user@example.com',
      kind: 'totp',
      algorithm: 'SHA1',
      digits: 6,
      periodSeconds: 30,
      requiresWeakConfirmation: false,
    );
    const draft = EnrollmentDraft(
      account: AuthenticatorAccount(
        id: 'draft-1',
        issuer: 'Example',
        label: 'user@example.com',
        secret: 'JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP',
        config: TotpConfig(
          algorithm: HashAlgorithm.sha1,
          digits: 6,
          periodSeconds: 30,
        ),
      ),
    );
    when(() => repository.preview(any())).thenReturn((preview, draft));
    when(
      () => repository.findExisting(any()),
    ).thenAnswer((_) async => (id: 'old-1', inTrash: true));
    when(() => repository.restore('old-1')).thenAnswer((_) async {});
    final bloc = await _pumpSheetModal(tester, repository);
    bloc.add(const AuthenticatorMutationEvent.previewEnrollment('uri'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.byKey(const ValueKey('existing-account-notice')),
      findsOneWidget,
    );
    expect(find.text('Already in Trash'), findsOneWidget);
    // Nothing can be imported on top of it.
    expect(find.text('Import'), findsNothing);
    await tester.ensureVisible(find.text('Restore'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    verify(() => repository.restore('old-1')).called(1);
    verifyNever(() => repository.addDraft(any()));
    await tester.runAsync(bloc.close);
  });

  testWidgets('Back from the review returns to the form', (tester) async {
    final repository = _repo();
    const preview = EnrollmentPreview(
      issuer: 'Example',
      label: 'user@example.com',
      kind: 'totp',
      requiresWeakConfirmation: false,
    );
    const draft = EnrollmentDraft(
      account: AuthenticatorAccount(
        id: 'draft-1',
        issuer: 'Example',
        label: 'user@example.com',
        secret: 'JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP',
        config: TotpConfig(
          algorithm: HashAlgorithm.sha1,
          digits: 6,
          periodSeconds: 30,
        ),
      ),
    );
    when(() => repository.preview(any())).thenReturn((preview, draft));
    final bloc = await _pumpSheetModal(tester, repository);
    bloc.add(const AuthenticatorMutationEvent.previewEnrollment('uri'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('review')), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('review')), findsNothing);
    expect(find.byKey(const ValueKey('manual')), findsOneWidget);
    expect(bloc.state.preview, isNull);
    await tester.runAsync(bloc.close);
  });

  testWidgets('weak review requires the weak-key confirmation', (
    tester,
  ) async {
    final repository = _repo();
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

  testWidgets('manual TOTP entry marks the URI as plain TOTP', (
    tester,
  ) async {
    final repository = _repo();
    const preview = EnrollmentPreview(
      issuer: 'Steam',
      label: 'user',
      kind: 'totp',
      algorithm: 'SHA1',
      digits: 6,
      periodSeconds: 30,
      requiresWeakConfirmation: false,
    );
    const draft = EnrollmentDraft(
      account: AuthenticatorAccount(
        id: 'draft-totp',
        issuer: 'Steam',
        label: 'user',
        secret: 'JBSWY3DPEHPK3PXP',
        config: TotpConfig(
          algorithm: HashAlgorithm.sha1,
          digits: 6,
          periodSeconds: 30,
        ),
      ),
    );
    when(() => repository.preview(any())).thenReturn((preview, draft));
    final bloc = await _pumpSheetModal(tester, repository);
    final form = tester
        .widget<ReactiveForm>(find.byType(ReactiveForm))
        .formGroup;
    form.control('issuer').updateValue('Steam');
    form.control('label').updateValue('user');
    form.control('secret').updateValue('JBSWY3DPEHPK3PXP');
    await tester.pump();
    await tester.tap(find.text('Save account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final uri =
        verify(() => repository.preview(captureAny())).captured.single
            as String;
    expect(Uri.parse(uri).host, 'totp');
    expect(Uri.parse(uri).queryParameters['encoder'], 'totp');
    await tester.runAsync(bloc.close);
  });

  testWidgets('notes field enforces the backup limit', (tester) async {
    await _pumpSheet(tester);
    final notesField = find.byWidgetPredicate(
      (widget) =>
          widget is ReactiveTextField<String> &&
          widget.formControlName == 'notes',
    );
    final textField = tester.widget<flutter.TextField>(
      find.descendant(
        of: notesField,
        matching: find.byType(flutter.TextField),
      ),
    );
    expect(textField.maxLength, 10000);
  });

  testWidgets('gallery picker failure shows a snackbar', (tester) async {
    final repository = _repo();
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
    await _pumpGallery(tester, repository);
    expect(find.text('Could not open your photos.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gallery image analysis failure shows a snackbar', (
    tester,
  ) async {
    final repository = _repo();
    const channel = MethodChannel(
      'dev.steenbakker.mobile_scanner/scanner/method',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'analyzeImage') {
        throw PlatformException(code: 'MOBILE_SCANNER_BARCODE_ERROR');
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await _pumpGallery(
      tester,
      repository,
      imagePath: '/tmp/authora-missing-image.png',
    );
    expect(find.text('Could not open your photos.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
