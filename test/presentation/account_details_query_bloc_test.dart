import 'dart:async';

import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/account_details_query_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements AuthenticatorRepository {}

void main() {
  const account = AuthenticatorAccount(
    id: 'account',
    issuer: 'GitHub',
    label: 'User',
    secret: 'SECRET',
    config: TotpConfig(
      algorithm: HashAlgorithm.sha1,
      digits: 6,
      periodSeconds: 30,
    ),
    tags: ['work'],
    notes: 'Note',
    iconSlug: 'github',
  );

  test('loads the requested account into editor state', () async {
    final repository = _Repository();
    when(repository.loadAccounts).thenAnswer((_) async => [account]);
    final bloc = AccountDetailsQueryBloc(repository);
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (state) => state.status == AccountDetailsStatus.loaded,
    );
    bloc.add(const AccountDetailsRequested('account'));
    final details = (await loaded).details!;
    expect(details.id, 'account');
    expect(details.issuer, 'GitHub');
    expect(details.tags, ['work']);
    expect(details.iconSlug, 'github');
    verify(repository.loadAccounts).called(1);
  });

  test(
    'missing accounts and repository failures produce failure state',
    () async {
      for (final missing in [true, false]) {
        final repository = _Repository();
        when(repository.loadAccounts).thenAnswer((_) async {
          if (!missing) throw const FormatException('Storage unavailable');
          return [];
        });
        final bloc = AccountDetailsQueryBloc(repository);
        final failed = bloc.stream.firstWhere(
          (state) => state.status == AccountDetailsStatus.failure,
        );
        bloc.add(const AccountDetailsRequested('missing'));
        expect((await failed).details, isNull);
        await bloc.close();
      }
    },
  );

  test('closing the editor discards an in-flight result', () async {
    final repository = _Repository();
    final pending = Completer<List<AuthenticatorAccount>>();
    final started = Completer<void>();
    when(repository.loadAccounts).thenAnswer((_) {
      started.complete();
      return pending.future;
    });
    final bloc = AccountDetailsQueryBloc(repository);
    bloc.add(const AccountDetailsRequested('account'));
    await started.future;
    final closing = bloc.close();
    pending.complete([account]);
    await closing;
    expect(bloc.state.details, isNull);
  });
}
