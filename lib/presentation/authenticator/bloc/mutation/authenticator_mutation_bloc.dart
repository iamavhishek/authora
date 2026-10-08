import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/services/enrollment_parser.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:auth_app/domain/models/tag_names.dart';

class AuthenticatorMutationBloc
    extends Bloc<AuthenticatorMutationEvent, AuthenticatorMutationState> {
  AuthenticatorMutationBloc(
    this._repository, {
    Future<bool> Function()? deviceAuthenticate,
  }) : _deviceAuthenticate = deviceAuthenticate ?? (() async => false),
       super(const AuthenticatorMutationState()) {
    on<AuthenticatorMutationAddFromUri>(_onAddFromUri);
    on<AuthenticatorMutationAddManualTotp>(_onAddManualTotp);
    on<AuthenticatorMutationAddManual>(_onAddManual);
    on<AuthenticatorMutationAddManualHotp>(_onAddManualHotp);
    on<AuthenticatorMutationAddManualSteam>(_onAddManualSteam);
    on<AuthenticatorMutationAddManualMotp>(_onAddManualMotp);
    on<AuthenticatorMutationAdvanceHotp>(_onAdvanceHotp);
    on<AuthenticatorMutationUpdateHotpCounter>(_onUpdateHotpCounter);
    on<AuthenticatorMutationReplaceCredential>(_onReplaceCredential);
    on<AuthenticatorMutationSetStoredPin>(_onSetStoredPin);
    on<AuthenticatorMutationClearStoredPin>(_onClearStoredPin);
    on<AuthenticatorMutationRemove>(_onRemove);
    on<AuthenticatorMutationUpdateDetails>(
      (event, emit) => _mutate(
        emit,
        () => _repository.updateDetails(
          id: event.id,
          issuer: event.issuer,
          label: event.label,
          tags: event.tags,
          notes: event.notes,
          iconSlug: event.iconSlug,
        ),
      ),
    );
    on<AuthenticatorMutationRestore>(_onRestore);
    on<AuthenticatorMutationPermanentlyDelete>(_onPermanentlyDelete);
    on<AuthenticatorMutationPreviewEnrollment>(_onPreviewEnrollment);
    on<AuthenticatorMutationConfirmPreview>(_onConfirmPreview);
    on<AuthenticatorMutationDismissPreview>(_onDismissPreview);
    on<AuthenticatorMutationReset>(_onReset);
  }

  final AuthenticatorRepository _repository;
  final Future<bool> Function() _deviceAuthenticate;
  int _operationId = 0;
  int _session = 0;
  bool _busy = false;
  // Pending enrollment draft (contains the secret). Held only in memory
  // until the user confirms the review screen; never emitted in state.
  EnrollmentDraft? _pendingDraft;

  Future<void> _onAddFromUri(
    AuthenticatorMutationAddFromUri event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.addFromUri(event.uri, confirmWeak: event.confirmWeak),
  );

  Future<void> _onAddManualTotp(
    AuthenticatorMutationAddManualTotp event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.addManualTotp(
      issuer: event.issuer,
      label: event.label,
      secret: event.secret,
      algorithm: event.algorithm,
      digits: event.digits,
      periodSeconds: event.periodSeconds,
      confirmWeak: event.confirmWeak,
    ),
  );

  Future<void> _onAddManual(
    AuthenticatorMutationAddManual event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.addManualTotp(
      issuer: event.issuer,
      label: event.label,
      secret: event.secret,
    ),
  );

  Future<void> _onAddManualHotp(
    AuthenticatorMutationAddManualHotp event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.addManualHotp(
      issuer: event.issuer,
      label: event.label,
      secret: event.secret,
      counter: event.counter,
      algorithm: event.algorithm,
      digits: event.digits,
      confirmWeak: event.confirmWeak,
    ),
  );

  Future<void> _onAddManualSteam(
    AuthenticatorMutationAddManualSteam event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.addManualSteam(
      issuer: event.issuer,
      label: event.label,
      sharedSecret: event.sharedSecret,
    ),
  );

  Future<void> _onAddManualMotp(
    AuthenticatorMutationAddManualMotp event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.addManualMotp(
      issuer: event.issuer,
      label: event.label,
      initSecret: event.initSecret,
      pin: event.pin,
    ),
  );

  void _onDismissPreview(
    AuthenticatorMutationDismissPreview event,
    Emitter<AuthenticatorMutationState> emit,
  ) {
    _pendingDraft = null;
    emit(state.copyWith(preview: null, weakWarning: null));
  }

  void _onReset(
    AuthenticatorMutationReset event,
    Emitter<AuthenticatorMutationState> emit,
  ) {
    _session++;
    _pendingDraft = null;
    emit(const AuthenticatorMutationState());
  }

  Future<void> _onPreviewEnrollment(
    AuthenticatorMutationPreviewEnrollment event,
    Emitter<AuthenticatorMutationState> emit,
  ) async {
    if (_busy) return;
    emit(
      state.copyWith(
        status: AuthenticatorMutationStatus.inProgress,
        message: null,
        preview: null,
        weakWarning: null,
      ),
    );
    try {
      _pendingDraft = null;
      final (preview, draft) = _repository.preview(event.uri);
      _pendingDraft = EnrollmentDraft(
        account: draft.account.copyWith(
          tags: TagNames.normalize(event.tags),
          notes: event.notes.trim(),
        ),
        secretStrength: draft.secretStrength,
        legacyMessage: draft.legacyMessage,
        requiresWeakConfirmation: draft.requiresWeakConfirmation,
      );
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.idle,
          preview: preview,
        ),
      );
    } on EnrollmentFailure catch (error) {
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: error.message,
        ),
      );
    } on FormatException catch (error) {
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: 'That code could not be read.',
        ),
      );
    }
  }

  Future<void> _onConfirmPreview(
    AuthenticatorMutationConfirmPreview event,
    Emitter<AuthenticatorMutationState> emit,
  ) async {
    if (_busy) return;
    final draft = _pendingDraft;
    _pendingDraft = null;
    if (draft == null) {
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: 'Nothing to import.',
        ),
      );
      return;
    }
    if (draft.requiresWeakConfirmation && !event.confirmWeak) {
      _pendingDraft = draft;
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          weakWarning:
              draft.secretStrength?.message ??
              'This key is weaker than recommended.',
        ),
      );
      return;
    }
    await _mutate(emit, () => _repository.addDraft(draft));
  }

  Future<void> _onAdvanceHotp(
    AuthenticatorMutationAdvanceHotp event,
    Emitter<AuthenticatorMutationState> emit,
  ) async {
    if (_busy) return;
    _busy = true;
    final session = _session;
    emit(state.copyWith(status: AuthenticatorMutationStatus.inProgress));
    try {
      final code = await _repository.advanceHotp(event.id);
      if (session != _session) return;
      _operationId++;
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.success,
          message: 'Code generated for counter ${code.counter}.',
          hotpCode: code,
          operationId: _operationId,
        ),
      );
    } on FormatException catch (error) {
      if (session != _session) return;
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: error.message,
        ),
      );
    } catch (_) {
      if (session != _session) return;
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: 'The code could not be generated.',
        ),
      );
    } finally {
      _busy = false;
    }
  }

  Future<void> _onUpdateHotpCounter(
    AuthenticatorMutationUpdateHotpCounter event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () async {
      final session = _session;
      if (event.allowBackward && !await _deviceAuthenticate()) {
        throw const FormatException(
          'Authenticate to move the counter backwards.',
        );
      }
      if (session != _session) {
        throw const FormatException('Authentication session expired.');
      }
      await _repository.updateHotpCounter(
        event.id,
        event.counter,
        allowBackward: event.allowBackward,
      );
    },
    successMessage: 'Counter updated.',
  );

  Future<void> _onReplaceCredential(
    AuthenticatorMutationReplaceCredential event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () async {
      final session = _session;
      if (!await _deviceAuthenticate()) {
        throw const FormatException('Authenticate to replace this credential.');
      }
      if (session != _session) {
        throw const FormatException('Authentication session expired.');
      }
      await _repository.replaceCredential(
        event.id,
        secret: event.secret,
        config: event.config,
      );
    },
    successMessage: 'Account updated.',
  );

  Future<void> _onSetStoredPin(
    AuthenticatorMutationSetStoredPin event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () async {
      final session = _session;
      if (!await _deviceAuthenticate()) {
        throw const FormatException('Authenticate to save the PIN.');
      }
      if (session != _session) {
        throw const FormatException('Authentication session expired.');
      }
      await _repository.setStoredPin(event.id, event.pin);
    },
    successMessage: 'PIN saved in the encrypted vault.',
  );

  Future<void> _onClearStoredPin(
    AuthenticatorMutationClearStoredPin event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.clearStoredPin(event.id),
    successMessage: 'Stored PIN removed.',
  );

  Future<void> _onRemove(
    AuthenticatorMutationRemove event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.remove(event.id),
    successMessage: 'Account moved to Trash.',
  );

  Future<void> _onRestore(
    AuthenticatorMutationRestore event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.restore(event.id),
    successMessage: 'Account restored.',
  );

  Future<void> _onPermanentlyDelete(
    AuthenticatorMutationPermanentlyDelete event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.permanentlyDelete(event.id),
    successMessage: 'Account permanently deleted.',
  );

  Future<void> _mutate(
    Emitter<AuthenticatorMutationState> emit,
    Future<void> Function() action, {
    String successMessage = 'Changes saved.',
  }) async {
    if (_busy) return;
    _busy = true;
    final session = _session;
    emit(
      state.copyWith(
        status: AuthenticatorMutationStatus.inProgress,
        message: null,
        hotpCode: null,
        preview: null,
        weakWarning: null,
      ),
    );
    try {
      await action();
      if (session != _session) return;
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.success,
          message: successMessage,
          hotpCode: null,
        ),
      );
    } on EnrollmentFailure catch (error) {
      if (session != _session) return;
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: error.message,
          weakWarning: error.kind == EnrollmentFailureKind.weakSecret
              ? error.message
              : null,
        ),
      );
    } on FormatException catch (error) {
      if (session != _session) return;
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: error.message,
        ),
      );
    } catch (_) {
      if (session != _session) return;
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: 'The change could not be saved.',
        ),
      );
    } finally {
      _busy = false;
    }
  }

  @override
  Future<void> close() {
    _session++;
    _pendingDraft = null;
    return super.close();
  }
}
