import 'package:authora/core/router/app_router.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/tag_repository.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements AuthenticatorRepository {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  testWidgets('trash route owns its BLoC and loads only once on rebuild', (
    tester,
  ) async {
    final repository = _Repository();
    var loads = 0;
    when(repository.loadTrashedSummaries).thenAnswer((_) async {
      loads++;
      return [];
    });
    final auth = _AuthBloc();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: const AuthState(secretsAccessible: true),
    );
    late StateSetter rebuild;
    await tester.pumpWidget(
      RepositoryProvider<AuthenticatorRepository>.value(
        value: repository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider(
              create: (_) => AuthenticatorMutationBloc(repository),
            ),
            BlocProvider(
              create: (_) => AuthenticatorQueryBloc(repository),
            ),
            BlocProvider(
              create: (_) => TagQueryBloc(TagRepository(repository)),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return buildTrashRoute(context);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(loads, 1);
    // Re-run the route builder. A throwaway bloc created in the builder would
    // schedule a second load and leak; the provider-owned BLoC must not.
    rebuild(() {});
    await tester.pump();
    await tester.pump();
    expect(loads, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('trash route does not load while secrets are inaccessible', (
    tester,
  ) async {
    final repository = _Repository();
    final auth = _AuthBloc();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: const AuthState(isLocked: true),
    );
    await tester.pumpWidget(
      RepositoryProvider<AuthenticatorRepository>.value(
        value: repository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider(
              create: (_) => AuthenticatorMutationBloc(repository),
            ),
            BlocProvider(
              create: (_) => AuthenticatorQueryBloc(repository),
            ),
            BlocProvider(
              create: (_) => TagQueryBloc(TagRepository(repository)),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(builder: buildTrashRoute),
          ),
        ),
      ),
    );
    await tester.pump();
    verifyNever(() => repository.loadTrashedSummaries());
    expect(tester.takeException(), isNull);
  });
}
