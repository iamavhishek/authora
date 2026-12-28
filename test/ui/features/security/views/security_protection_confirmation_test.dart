import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:authora/ui/features/security/views/security_protection_confirmation.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MutationBloc
    extends MockBloc<SecurityMutationEvent, SecurityMutationState>
    implements SecurityMutationBloc {}

void main() {
  setUpAll(
    () => registerFallbackValue(const SecurityMutationEvent.setAppLock(false)),
  );

  Future<_MutationBloc> mount(
    WidgetTester tester,
    SecurityProtection protection, {
    bool enabled = false,
  }) async {
    final bloc = _MutationBloc();
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) =>
                  BlocProvider<SecurityMutationBloc>.value(
                    value: bloc,
                    child: Builder(
                      builder: (context) => Scaffold(
                        body: TextButton(
                          onPressed: () => changeSecurityProtection(
                            context,
                            protection: protection,
                            enabled: enabled,
                          ),
                          child: const Text('Toggle'),
                        ),
                      ),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Toggle'));
    await tester.pumpAndSettle();
    return bloc;
  }

  for (final protection in SecurityProtection.values) {
    final enabled = protection == SecurityProtection.nextCode;
    final event = switch (protection) {
      SecurityProtection.deviceAuthentication =>
        const SecurityMutationEvent.setAppLock(false),
      SecurityProtection.screenPrivacy =>
        const SecurityMutationEvent.setScreenPrivacy(false),
      SecurityProtection.hiddenCodes =>
        const SecurityMutationEvent.setCodesHidden(false),
      SecurityProtection.nextCode =>
        const SecurityMutationEvent.setNextCodeShown(true),
    };
    final action = switch (protection) {
      SecurityProtection.hiddenCodes => 'Show codes',
      SecurityProtection.nextCode => 'Enable preview',
      _ => 'Disable',
    };

    testWidgets('$protection cancellation leaves protection untouched', (
      tester,
    ) async {
      final bloc = await mount(tester, protection, enabled: enabled);
      expect(find.byType(AppDialogScaffold), findsOneWidget);
      expect(
        find.text('You will need to verify your identity to continue.'),
        findsOneWidget,
      );
      verifyNever(() => bloc.add(any()));
      await tester.tap(find.text('Keep protection'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
      expect(find.byType(AppDialogScaffold), findsNothing);
    });

    testWidgets(
      '$protection confirmation starts the authenticated disabling flow',
      (tester) async {
        final bloc = await mount(tester, protection, enabled: enabled);
        verifyNever(() => bloc.add(any()));
        await tester.tap(find.text(action));
        await tester.pumpAndSettle();
        verify(() => bloc.add(event)).called(1);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('$protection dismissing the warning makes no changes', (
      tester,
    ) async {
      final bloc = await mount(tester, protection, enabled: enabled);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
    });
  }

  testWidgets('enabling protection does not show a disabling warning', (
    tester,
  ) async {
    final bloc = await mount(
      tester,
      SecurityProtection.deviceAuthentication,
      enabled: true,
    );
    expect(find.byType(AppDialogScaffold), findsNothing);
    verify(() => bloc.add(const SecurityMutationEvent.setAppLock(true)))
        .called(1);
  });
}
