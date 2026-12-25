import 'dart:async';

import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/account_transfer_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/account_transfer_codec.dart';
import 'package:authora/data/services/opened_transfer_service.dart';
import 'package:authora/domain/models/account_transfer.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:authora/presentation/transfer/bloc/mutation/transfer_mutation_bloc.dart';
import 'package:authora/presentation/transfer/bloc/mutation/transfer_mutation_state.dart';
import 'package:authora/presentation/transfer/bloc/query/transfer_query_bloc.dart';
import 'package:authora/presentation/transfer/bloc/query/transfer_query_state.dart';
import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/features/transfer/views/account_transfer_screen.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements AccountTransferRepository {}

class _SecurityRepository extends Mock implements SecurityRepository {}

class _SecurityBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  final demo = const AccountTransferCodec().demo();
  setUpAll(() {
    registerFallbackValue(TransferFormat.json);
    registerFallbackValue(demo);
    registerFallbackValue(() => true);
  });

  Future<
    ({
      TransferQueryBloc query,
      TransferMutationBloc mutation,
      _Repository repository,
      _SecurityRepository security,
    })
  >
  pump(WidgetTester tester, {double width = 390, double scale = 1}) async {
    await tester.binding.setSurfaceSize(Size(width, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _Repository();
    final securityRepository = _SecurityRepository();
    final security = _SecurityBloc();
    whenListen(
      security,
      const Stream<AuthState>.empty(),
      initialState: const AuthState(secretsAccessible: true),
    );
    final tracker = NativeInteractionTracker();
    final query = TransferQueryBloc(repository);
    final mutation = TransferMutationBloc(repository);
    addTearDown(query.close);
    addTearDown(mutation.close);
    addTearDown(tracker.dispose);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: tracker),
          RepositoryProvider<SecurityRepository>.value(
            value: securityRepository,
          ),
          RepositoryProvider(
            create: (_) => OpenedTransferService(),
            dispose: (service) => service.dispose(),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: security),
            BlocProvider<TransferQueryBloc>.value(value: query),
            BlocProvider<TransferMutationBloc>.value(value: mutation),
          ],
          // MaterialApp.router so dialog dismissal uses go_router,
          // as in production.
          child: MaterialApp.router(
            theme: AppTheme.dark(),
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => const AccountTransferScreen(),
                ),
              ],
            ),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
          ),
        ),
      ),
    );
    return (
      query: query,
      mutation: mutation,
      repository: repository,
      security: securityRepository,
    );
  }

  for (final width in [320.0, 800.0, 1440.0]) {
    testWidgets('export options fit $width with large text', (tester) async {
      await pump(tester, width: width, scale: 1.8);
      await tester.scrollUntilVisible(find.text('JSON backup'), 200);
      expect(find.text('JSON backup'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Demo SQL'), 250);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'export first warns and cancelling does not authenticate or save',
    (tester) async {
      final h = await pump(tester);
      await tester.tap(find.text('JSON backup'));
      await tester.pumpAndSettle();
      expect(find.text('Authenticate & save'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(
        () => h.repository.export(
          any(),
          demo: any(named: 'demo'),
          isActive: any(named: 'isActive'),
        ),
      );
    },
  );

  testWidgets('confirmed HTML export selects the correct format', (
    tester,
  ) async {
    final h = await pump(tester);
    when(
      () => h.repository.export(
        any(),
        demo: any(named: 'demo'),
        isActive: any(named: 'isActive'),
      ),
    ).thenAnswer((_) async => true);
    await tester.ensureVisible(find.text('HTML document'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HTML document'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Authenticate & save'));
    await tester.pumpAndSettle();
    verify(
      () => h.repository.export(
        TransferFormat.html,
        isActive: any(named: 'isActive'),
      ),
    ).called(1);
    expect(find.text('Export saved. Keep this file private.'), findsWidgets);
  });

  testWidgets('Back cancels the import review', (tester) async {
    final h = await pump(tester);
    when(
      () => h.repository.preview(
        isActive: any(named: 'isActive'),
        requestPassword: any(named: 'requestPassword'),
      ),
    ).thenAnswer((_) async => demo);
    await tester.scrollUntilVisible(find.text('Choose a backup file'), 200);
    await tester.tap(find.text('Choose a backup file'));
    await tester.pumpAndSettle();
    expect(find.text('Review import'), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Review import'), findsNothing);
    expect(h.query.state.status, TransferQueryStatus.initial);
  });

  testWidgets('import preview shows safe metadata and can be cancelled', (
    tester,
  ) async {
    final h = await pump(tester);
    when(
      () => h.repository.preview(
        isActive: any(named: 'isActive'),
        requestPassword: any(named: 'requestPassword'),
      ),
    ).thenAnswer((_) async => demo);
    await tester.scrollUntilVisible(find.text('Choose a backup file'), 200);
    await tester.ensureVisible(find.text('Choose a backup file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose a backup file'));
    await tester.pumpAndSettle();
    expect(find.text('Example service'), findsOneWidget);
    expect(find.text('you@example.com'), findsOneWidget);
    expect(find.text(demo.accounts.single.secret), findsNothing);
    expect(find.text('Confirm import'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Review import'), findsNothing);
    expect(h.query.state.status, TransferQueryStatus.initial);
    expect(h.mutation.state.status, TransferMutationStatus.idle);
  });

  testWidgets('native operation disables repeated actions', (tester) async {
    final h = await pump(tester);
    final completer = Completer<AccountTransfer?>();
    when(
      () => h.repository.preview(
        isActive: any(named: 'isActive'),
        requestPassword: any(named: 'requestPassword'),
      ),
    ).thenAnswer((_) => completer.future);
    await tester.scrollUntilVisible(find.text('Choose a backup file'), 200);
    await tester.ensureVisible(find.text('Choose a backup file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose a backup file'));
    await tester.pump();
    await tester.tap(find.text('Choose a backup file'));
    await tester.pump();
    verify(
      () => h.repository.preview(
        isActive: any(named: 'isActive'),
        requestPassword: any(named: 'requestPassword'),
      ),
    ).called(1);
    completer.complete(null);
    await tester.pumpAndSettle();
  });

  testWidgets('encrypted export verifies the entered vault password', (
    tester,
  ) async {
    final h = await pump(tester);
    when(
      () => h.security.verifyVaultPassword(any()),
    ).thenAnswer(
      (_) async => throw const FormatException('Incorrect vault password.'),
    );
    when(
      () => h.repository.export(
        any(),
        demo: any(named: 'demo'),
        requestPassword: any(named: 'requestPassword'),
        isActive: any(named: 'isActive'),
      ),
    ).thenAnswer((invocation) async {
      final requestPassword =
          invocation.namedArguments[#requestPassword]
              as Future<String?> Function()?;
      await requestPassword?.call();
      return false;
    });
    await tester.tap(find.text('Export accounts'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(
      find.byKey(const ValueKey('vault-password-input')),
      'Wrong123!',
    );
    await tester.tap(find.byKey(const ValueKey('vault-password-submit')));
    await tester.pump();
    await tester.pump();
    verify(() => h.security.verifyVaultPassword('Wrong123!')).called(1);
    expect(
      find.text('Password does not match. Try your vault password again.'),
      findsOneWidget,
    );
    // The dialog stays open so the user can try again.
    expect(find.byKey(const ValueKey('vault-password-input')), findsOneWidget);
    // Cancel so the pending export prompt completes before teardown.
    await tester.tap(find.byKey(const ValueKey('vault-password-cancel')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('incorrect vault password failures are localized', (
    tester,
  ) async {
    final h = await pump(tester);
    when(
      () => h.repository.export(
        any(),
        demo: any(named: 'demo'),
        isActive: any(named: 'isActive'),
      ),
    ).thenThrow(const FormatException('Incorrect vault password.'));
    await tester.tap(find.text('JSON backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Authenticate & save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('Password does not match. Try your vault password again.'),
      findsWidgets,
    );
  });
}
