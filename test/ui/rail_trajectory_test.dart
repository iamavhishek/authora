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
import 'package:auth_app/data/repositories/tag_repository.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

class _MockSecurityRepository extends Mock implements SecurityRepository {}

/// Drives the query bloc with exact timestamps and samples the countdown
/// rail's tween target after each tick. Within one 30s period the targets
/// must be monotonically non-increasing (no upward jumps).
void main() {
  testWidgets('countdown rail targets decrease monotonically', (
    tester,
  ) async {
    final backing = <String, String?>{};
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
    final repository = AuthenticatorRepository(
      store: SecureAccountStore(
        AccountAccessGuard()..unlock(),
        storage: storage,
      ),
    );
    await repository.addManualTotp(
      issuer: 'GitHub',
      label: 'dev@example.com',
      secret: 'JBSWY3DPEHPK3PXP',
      confirmWeak: true,
    );

    late AuthenticatorQueryBloc queryBloc;
    final security = _MockSecurityRepository();
    when(security.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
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
    when(
      () => security.setScreenPrivacyEnabled(any()),
    ).thenAnswer((_) async {});
    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  TagQueryBloc(TagRepository(repository))
                    ..add(const TagQueryEvent.load()),
            ),
            BlocProvider(
              create: (_) => TagMutationBloc(TagRepository(repository)),
            ),
            BlocProvider(
              create: (_) {
                queryBloc = AuthenticatorQueryBloc(repository)
                  ..add(const AuthenticatorQueryEvent.load());
                return queryBloc;
              },
            ),
            BlocProvider(
              create: (_) => AuthenticatorMutationBloc(repository),
            ),
            BlocProvider(
              create: (_) =>
                  SecurityQueryBloc(security)
                    ..add(const SecurityQueryEvent.load()),
            ),
            BlocProvider(create: (_) => SecurityMutationBloc(security)),
          ],
          child: const HomeScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Fixed period starting at a round 30s boundary. Prime with the
    // boundary tick first so the load-time (real clock) emission is replaced.
    final periodStart = DateTime.utc(2026, 5, 1, 12);
    queryBloc.add(AuthenticatorQueryEvent.tick(periodStart));
    await tester.pump();
    final ends = <double>[];
    for (var ms = 0; ms <= 29000; ms += 1000) {
      queryBloc.add(
        AuthenticatorQueryEvent.tick(
          periodStart.add(Duration(milliseconds: ms)),
        ),
      );
      await tester.pump();
      final codes = queryBloc.state.codes;
      expect(codes, hasLength(1));
      ends.add(codes.single.progress ?? -1);
    }
    // ignore: avoid_print
    print('RAIL ENDS: $ends');
    for (var i = 1; i < ends.length; i++) {
      expect(
        ends[i],
        lessThanOrEqualTo(ends[i - 1]),
        reason: 'rail jumped up at step $i: ${ends.sublist(i - 1, i + 1)}',
      );
    }
  });
}
