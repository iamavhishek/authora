import 'dart:async';

import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/services/enrollment_parser.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/enrollment_preview.dart';
import 'package:auth_app/domain/models/generated_code.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:auth_app/domain/models/secret_strength.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthenticatorRepository extends Mock
    implements AuthenticatorRepository {}

const _preview = EnrollmentPreview(
  issuer: 'Example',
  label: 'user@example.com',
  kind: 'totp',
  algorithm: 'SHA1',
  digits: 6,
  periodSeconds: 30,
  requiresWeakConfirmation: false,
);
const _draftAccount = AuthenticatorAccount(
  id: 'draft-1',
  issuer: 'Example',
  label: 'user@example.com',
  secret: 'JBSWY3DPEHPK3PXP',
  config: TotpConfig(
    algorithm: HashAlgorithm.sha1,
    digits: 6,
    periodSeconds: 30,
  ),
);

void main() {
  setUpAll(() {
    registerFallbackValue(
      const EnrollmentDraft(account: _draftAccount),
    );
  });

  late _MockAuthenticatorRepository repository;

  setUp(() => repository = _MockAuthenticatorRepository());

  test(
    'manual enrollment retains tags and notes through preview confirmation',
    () async {
      when(
        () => repository.preview('uri'),
      ).thenReturn((_preview, const EnrollmentDraft(account: _draftAccount)));
      when(() => repository.addDraft(any())).thenAnswer((_) async {});
      final bloc = AuthenticatorMutationBloc(repository);
      addTearDown(bloc.close);
      final previewReady = bloc.stream.firstWhere(
        (state) => state.preview != null,
      );
      bloc.add(
        const AuthenticatorMutationEvent.previewEnrollment(
          'uri',
          tags: [' Work ', 'work', 'Personal'],
          notes: 'Private note',
        ),
      );
      await previewReady;
      final saved = bloc.stream.firstWhere(
        (state) => state.status == AuthenticatorMutationStatus.success,
      );
      bloc.add(const AuthenticatorMutationEvent.confirmPreview());
      await saved;
      final draft =
          verify(() => repository.addDraft(captureAny())).captured.single
              as EnrollmentDraft;
      expect(draft.account.tags, ['Work', 'Personal']);
      expect(draft.account.notes, 'Private note');
      expect(draft.account.secret, _draftAccount.secret);
    },
  );

  test('reset suppresses completion from an earlier session', () async {
    final completion = Completer<void>();
    when(() => repository.remove('account-1'))
        .thenAnswer((_) => completion.future);
    final bloc = AuthenticatorMutationBloc(repository);
    bloc.add(const AuthenticatorMutationEvent.remove('account-1'));
    await bloc.stream.firstWhere(
      (state) => state.status == AuthenticatorMutationStatus.inProgress,
    );
    bloc.add(const AuthenticatorMutationEvent.reset());
    await bloc.stream.firstWhere(
      (state) => state.status == AuthenticatorMutationStatus.idle,
    );
    completion.complete();
    await bloc.close();
    expect(bloc.state, const AuthenticatorMutationState());
  });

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

  blocTest<AuthenticatorMutationBloc, AuthenticatorMutationState>(
    'preview exposes safe metadata without persisting',
    setUp: () => when(() => repository.preview(any())).thenReturn((
      _preview,
      const EnrollmentDraft(account: _draftAccount),
    )),
    build: () => AuthenticatorMutationBloc(repository),
    act: (bloc) => bloc.add(
      const AuthenticatorMutationEvent.previewEnrollment('otpauth://totp/x'),
    ),
    expect: () => [
      const AuthenticatorMutationState(
        status: AuthenticatorMutationStatus.inProgress,
      ),
      const AuthenticatorMutationState(
        preview: _preview,
      ),
    ],
    verify: (_) => verifyNever(() => repository.addDraft(any())),
  );

  blocTest<AuthenticatorMutationBloc, AuthenticatorMutationState>(
    'weak preview requires explicit confirmation before import',
    setUp: () {
      const weakPreview = EnrollmentPreview(
        issuer: 'Example',
        label: 'user@example.com',
        kind: 'totp',
        requiresWeakConfirmation: true,
        strengthMessage: 'weak',
      );
      when(() => repository.preview(any())).thenReturn((
        weakPreview,
        const EnrollmentDraft(
          account: _draftAccount,
          secretStrength: SecretStrength(
            kind: SecretStrengthKind.weak,
            decodedBytes: 5,
            decodedBits: 40,
            message: 'weak',
          ),
          requiresWeakConfirmation: true,
        ),
      ));
      when(
        () => repository.addDraft(any()),
      ).thenAnswer((_) async {});
    },
    build: () => AuthenticatorMutationBloc(repository),
    act: (bloc) async {
      bloc.add(
        const AuthenticatorMutationEvent.previewEnrollment('otpauth://totp/x'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const AuthenticatorMutationEvent.confirmPreview());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(
        const AuthenticatorMutationEvent.confirmPreview(confirmWeak: true),
      );
    },
    expect: () => [
      const AuthenticatorMutationState(
        status: AuthenticatorMutationStatus.inProgress,
      ),
      isA<AuthenticatorMutationState>(),
      isA<AuthenticatorMutationState>(),
      const AuthenticatorMutationState(
        status: AuthenticatorMutationStatus.inProgress,
      ),
      const AuthenticatorMutationState(
        status: AuthenticatorMutationStatus.success,
        message: 'Changes saved.',
      ),
    ],
    verify: (_) => verify(() => repository.addDraft(any())).called(1),
  );

  blocTest<AuthenticatorMutationBloc, AuthenticatorMutationState>(
    'advance emits the one-shot HOTP code with an operation id',
    setUp: () =>
        when(
          () => repository.advanceHotp(any()),
        ).thenAnswer(
          (_) async => const GeneratedCode(
            accountId: 'hotp-1',
            issuer: 'Example',
            label: 'user@example.com',
            kind: 'hotp',
            code: '969429',
            counter: 7,
          ),
        ),
    build: () => AuthenticatorMutationBloc(repository),
    act: (bloc) =>
        bloc.add(const AuthenticatorMutationEvent.advanceHotp('hotp-1')),
    expect: () => [
      const AuthenticatorMutationState(
        status: AuthenticatorMutationStatus.inProgress,
      ),
      const AuthenticatorMutationState(
        status: AuthenticatorMutationStatus.success,
        message: 'Code generated for counter 7.',
        hotpCode: GeneratedCode(
          accountId: 'hotp-1',
          issuer: 'Example',
          label: 'user@example.com',
          kind: 'hotp',
          code: '969429',
          counter: 7,
        ),
        operationId: 1,
      ),
    ],
  );
}
