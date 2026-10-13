import 'dart:async';

import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/generated_code.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthenticatorRepository extends Mock
    implements AuthenticatorRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const AuthenticatorAccount(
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
    );
    registerFallbackValue(DateTime.fromMillisecondsSinceEpoch(0));
  });

  late _MockAuthenticatorRepository repository;
  late Completer<List<AuthenticatorAccount>> pendingAccounts;

  setUp(() {
    repository = _MockAuthenticatorRepository();
    pendingAccounts = Completer<List<AuthenticatorAccount>>();
  });

  for (final entry in <String, List<String>>{
    'nameAsc': ['a', 'b', 'c'],
    'nameDesc': ['c', 'b', 'a'],
    'newest': ['b', 'a', 'c'],
    'oldest': ['c', 'a', 'b'],
  }.entries) {
    test('sorts accounts by ${entry.key} and retains order on tick', () async {
      AuthenticatorAccount account(String id, String issuer, DateTime? date) =>
          AuthenticatorAccount(
            id: id,
            issuer: issuer,
            label: '$id@example.com',
            secret: 'JBSWY3DPEHPK3PXP',
            createdAt: date,
            config: const HotpConfig(
              algorithm: HashAlgorithm.sha1,
              digits: 6,
              counter: 0,
            ),
          );
      when(repository.loadAccounts).thenAnswer(
        (_) async => [
          account('b', 'beta', DateTime(2026, 3)),
          account('c', 'Charlie', null),
          account('a', 'Alpha', DateTime(2026)),
        ],
      );
      final bloc = AuthenticatorQueryBloc(repository);
      addTearDown(bloc.close);
      final loaded = bloc.stream.firstWhere(
        (s) => s.status == AuthenticatorQueryStatus.loaded,
      );
      bloc.add(const AuthenticatorQueryEvent.load());
      await loaded;
      bloc.add(AuthenticatorQueryEvent.setSort(entry.key));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.codes.map((c) => c.accountId), entry.value);
      bloc.add(AuthenticatorQueryEvent.tick(DateTime(2026, 5)));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.codes.map((c) => c.accountId), entry.value);
    });
  }

  for (final date in <DateTime?>[null, DateTime.utc(2026)]) {
    test('date sorting reverses stored order for tied dates ($date)', () async {
      when(repository.loadAccounts).thenAnswer(
        (_) async => [
          for (final id in ['first', 'second', 'third'])
            AuthenticatorAccount(
              id: id,
              issuer: id,
              label: id,
              secret: 'JBSWY3DPEHPK3PXP',
              createdAt: date,
              config: const HotpConfig(
                algorithm: HashAlgorithm.sha1,
                digits: 6,
                counter: 0,
              ),
            ),
        ],
      );
      final bloc = AuthenticatorQueryBloc(repository);
      addTearDown(bloc.close);
      final loaded = bloc.stream.firstWhere(
        (state) => state.status == AuthenticatorQueryStatus.loaded,
      );
      bloc.add(const AuthenticatorQueryEvent.load());
      await loaded;
      final newest = bloc.stream.firstWhere(
        (state) => state.codes.first.accountId == 'third',
      );
      bloc.add(const AuthenticatorQueryEvent.setSort('newest'));
      await newest;
      expect(bloc.state.codes.map((code) => code.accountId), [
        'third',
        'second',
        'first',
      ]);
      final oldest = bloc.stream.firstWhere(
        (state) => state.codes.first.accountId == 'first',
      );
      bloc.add(const AuthenticatorQueryEvent.setSort('oldest'));
      await oldest;
      expect(bloc.state.codes.map((code) => code.accountId), [
        'first',
        'second',
        'third',
      ]);
    });
  }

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
        const AuthenticatorAccount(
          id: 'account-id',
          issuer: 'Example',
          label: 'user@example.com',
          secret: 'JBSWY3DPEHPK3PXP',
          config: TotpConfig(
            algorithm: HashAlgorithm.sha1,
            digits: 6,
            periodSeconds: 30,
          ),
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

  blocTest<AuthenticatorQueryBloc, AuthenticatorQueryState>(
    'HOTP codes do not change on tick without an explicit advance',
    build: () {
      const account = AuthenticatorAccount(
        id: 'hotp-1',
        issuer: 'Example',
        label: 'user@example.com',
        secret: 'JBSWY3DPEHPK3PXP',
        config: HotpConfig(
          algorithm: HashAlgorithm.sha1,
          digits: 6,
          counter: 7,
        ),
      );
      when(repository.loadAccounts).thenAnswer((_) async => [account]);
      when(
        () => repository.codeFor(any(), any()),
      ).thenAnswer((_) {
        return const GeneratedCode(
          accountId: 'hotp-1',
          issuer: 'Example',
          label: 'user@example.com',
          kind: 'hotp',
          code: '969429',
          counter: 7,
        );
      });
      return AuthenticatorQueryBloc(repository);
    },
    act: (bloc) async {
      bloc.add(const AuthenticatorQueryEvent.load());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final first = bloc.state.codes.single.code;
      expect(first, isEmpty);
      bloc.add(AuthenticatorQueryEvent.tick(DateTime.now()));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.codes.single.code, first);
    },
    expect: () => [
      const AuthenticatorQueryState(
        status: AuthenticatorQueryStatus.loading,
      ),
      // The tick recomputes identical HOTP codes, which the bloc
      // deduplicates: exactly one loaded emission proves no advance.
      isA<AuthenticatorQueryState>(),
    ],
  );

  blocTest<AuthenticatorQueryBloc, AuthenticatorQueryState>(
    'session PINs unlock legacy codes and are wiped on lock',
    build: () {
      const account = AuthenticatorAccount(
        id: 'motp-1',
        issuer: 'Example',
        label: 'user@example.com',
        secret: '7ac61d4736f51a2b',
        config: MotpConfig(pinPolicy: MotpPinPolicy.askEveryTime),
      );
      when(repository.loadAccounts).thenAnswer((_) async => [account]);
      when(
        () => repository.codeFor(any(), any(), pin: any(named: 'pin')),
      ).thenAnswer((invocation) {
        final pin = invocation.namedArguments[const Symbol('pin')] as String?;
        if (pin == '5555') {
          return const GeneratedCode(
            accountId: 'motp-1',
            issuer: 'Example',
            label: 'user@example.com',
            kind: 'motp',
            code: 'c42a26',
          );
        }
        return const GeneratedCode(
          accountId: 'motp-1',
          issuer: 'Example',
          label: 'user@example.com',
          kind: 'motp',
          code: '',
          pinRequired: true,
        );
      });
      return AuthenticatorQueryBloc(repository);
    },
    act: (bloc) async {
      bloc.add(const AuthenticatorQueryEvent.load());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.codes.single.pinRequired, isTrue);
      bloc.add(
        const AuthenticatorQueryEvent.submitPin(
          accountId: 'motp-1',
          pin: '5555',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.codes.single.code, 'c42a26');
      bloc.add(const AuthenticatorQueryEvent.clear());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const AuthenticatorQueryEvent.load());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.codes.single.pinRequired, isTrue);
    },
    expect: () => [
      const AuthenticatorQueryState(
        status: AuthenticatorQueryStatus.loading,
      ),
      isA<AuthenticatorQueryState>(),
      isA<AuthenticatorQueryState>(),
      const AuthenticatorQueryState(),
      const AuthenticatorQueryState(
        status: AuthenticatorQueryStatus.loading,
      ),
      isA<AuthenticatorQueryState>(),
    ],
  );
}
