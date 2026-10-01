import 'dart:async';

import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/domain/models/auth_account.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthenticatorRepository extends Mock
    implements AuthenticatorRepository {}

void main() {
  late _MockAuthenticatorRepository repository;
  late Completer<List<AuthAccount>> pendingAccounts;

  setUp(() {
    repository = _MockAuthenticatorRepository();
    pendingAccounts = Completer<List<AuthAccount>>();
  });

  blocTest<AuthenticatorQueryBloc, AuthenticatorQueryState>(
    'does not expose accounts when a pending load completes after clear',
    build: () {
      when(repository.loadAccounts).thenAnswer((_) => pendingAccounts.future);
      return AuthenticatorQueryBloc(repository);
    },
    act: (bloc) async {
      bloc.add(const AuthenticatorQueryEvent.load());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthenticatorQueryEvent.clear());
      await Future<void>.delayed(Duration.zero);
      pendingAccounts.complete([
        const AuthAccount(
          id: 'account-id',
          issuer: 'Example',
          label: 'user@example.com',
          secret: 'SUPERSECRET',
        ),
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    expect: () => [
      const AuthenticatorQueryState(
        status: AuthenticatorQueryStatus.loading,
      ),
      const AuthenticatorQueryState(),
    ],
    verify: (bloc) {
      expect(bloc.state.codes, isEmpty);
      expect(bloc.state.status, AuthenticatorQueryStatus.initial);
    },
  );
}
