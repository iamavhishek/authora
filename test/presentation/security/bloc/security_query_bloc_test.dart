import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements SecurityRepository {}

void main() {
  test('loading and refreshing settings never authenticates or releases vault keys', () async {
    final repository = _Repository();
    when(repository.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
        appLockEnabled: true,
        vaultPasswordEnabled: true,
        screenPrivacyEnabled: true,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
      ),
    );
    when(() => repository.setScreenPrivacyEnabled(true))
        .thenAnswer((_) async {});
    final bloc = SecurityQueryBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const SecurityQueryEvent.load());
    await bloc.stream.firstWhere((s) => s.status == SecurityQueryStatus.loaded);
    bloc.add(const SecurityQueryEvent.refresh());
    await Future<void>.delayed(Duration.zero);
    verifyNever(repository.unlockAccounts);
    verifyNever(repository.authenticate);
    verifyNever(repository.clearVaultKey);
  });
}
