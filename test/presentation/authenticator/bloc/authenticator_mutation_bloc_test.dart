import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthenticatorRepository extends Mock
    implements AuthenticatorRepository {}

void main() {
  late _MockAuthenticatorRepository repository;

  setUp(() => repository = _MockAuthenticatorRepository());

  test('enrollment events do not expose secrets in toString', () {
    const secret = 'JBSWY3DPEHPK3PXP';
    const event = AuthenticatorMutationEvent.addManual(
      issuer: 'Example',
      label: 'user',
      secret: secret,
    );
    expect(event.toString(), isNot(contains(secret)));
  });

  blocTest<AuthenticatorMutationBloc, AuthenticatorMutationState>(
    'emits progress then success when an account is removed',
    setUp: () =>
        when(() => repository.remove('account-1')).thenAnswer((_) async {}),
    build: () => AuthenticatorMutationBloc(repository),
    act: (bloc) =>
        bloc.add(const AuthenticatorMutationEvent.remove('account-1')),
    expect: () => [
      const AuthenticatorMutationState(
        status: AuthenticatorMutationStatus.inProgress,
      ),
      const AuthenticatorMutationState(
        status: AuthenticatorMutationStatus.success,
        message: 'Account moved to Trash.',
      ),
    ],
    verify: (_) => verify(() => repository.remove('account-1')).called(1),
  );

  blocTest<AuthenticatorMutationBloc, AuthenticatorMutationState>(
    'surfaces format errors from invalid enrollment data',
    setUp: () =>
        when(() => repository.addFromUri(any()))
            .thenThrow(const FormatException('Invalid QR code.')),
    build: () => AuthenticatorMutationBloc(repository),
    act: (bloc) =>
        bloc.add(const AuthenticatorMutationEvent.addFromUri('invalid')),
    expect: () => [
      const AuthenticatorMutationState(
        status: AuthenticatorMutationStatus.inProgress,
      ),
      const AuthenticatorMutationState(
        status: AuthenticatorMutationStatus.failure,
        message: 'Invalid QR code.',
      ),
    ],
  );
}
