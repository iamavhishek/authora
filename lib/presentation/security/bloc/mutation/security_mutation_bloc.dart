import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SecurityMutationBloc
    extends Bloc<SecurityMutationEvent, SecurityMutationState> {
  SecurityMutationBloc(this._repository)
    : super(const SecurityMutationState()) {
    on<SecurityMutationCreateVaultPassword>(_onCreateVaultPassword);
    on<SecurityMutationSetAppLock>(_onSetAppLock);
    on<SecurityMutationSetBiometrics>(_onSetBiometrics);
    on<SecurityMutationSetScreenPrivacy>(_onSetScreenPrivacy);
    on<SecurityMutationSetCodesHidden>(_onSetCodesHidden);
    on<SecurityMutationSetNextCodeShown>(_onSetNextCodeShown);
    on<SecurityMutationSetOnlineIcons>((event, emit) async {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.onlineIcons,
        ),
      );
      await _save(
        emit,
        () => _repository.setOnlineIconsEnabled(event.enabled),
        null,
        SecurityMutationOperation.onlineIcons,
      );
    });
    on<SecurityMutationSetCopyWhenHidden>((event, emit) async {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.copyWhenHidden,
        ),
      );
      if (event.enabled &&
          !await _confirmAuthentication(
            emit,
            'Authenticate to enable copying hidden codes.',
            SecurityMutationOperation.copyWhenHidden,
          )) {
        return;
      }
      await _save(
        emit,
        () => _repository.setCopyWhenHiddenEnabled(event.enabled),
        null,
        SecurityMutationOperation.copyWhenHidden,
      );
    });
    on<SecurityMutationSetTapToCopy>((event, emit) async {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.tapToCopy,
        ),
      );
      if (event.enabled &&
          !await _confirmAuthentication(
            emit,
            'Authenticate to enable tap to copy.',
            SecurityMutationOperation.tapToCopy,
          )) {
        return;
      }
      await _save(
        emit,
        () => _repository.setTapToCopyEnabled(event.enabled),
        null,
        SecurityMutationOperation.tapToCopy,
      );
    });
    on<SecurityMutationSetThemeMode>((event, emit) async {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.theme,
        ),
      );
      await _save(
        emit,
        () => _repository.setThemeMode(event.mode),
        null,
        SecurityMutationOperation.theme,
      );
    });
    on<SecurityMutationSetAccountNameShown>((event, emit) async {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.accountName,
        ),
      );
      if (event.shown &&
          !await _confirmAuthentication(
            emit,
            'Authenticate to show account names.',
            SecurityMutationOperation.accountName,
          )) {
        return;
      }
      await _save(
        emit,
        () => _repository.setAccountNameShown(event.shown),
        null,
        SecurityMutationOperation.accountName,
      );
    });
    on<SecurityMutationSetAccountSort>((event, emit) async {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.accountSort,
        ),
      );
      await _save(
        emit,
        () => _repository.setAccountSort(event.sort),
        null,
        SecurityMutationOperation.accountSort,
      );
    });
    on<SecurityMutationSetGridView>((event, emit) async {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.gridView,
        ),
      );
      await _save(
        emit,
        () => _repository.setGridViewEnabled(event.enabled),
        null,
        SecurityMutationOperation.gridView,
      );
    });
    on<SecurityMutationSetAccentColor>((event, emit) async {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.accent,
        ),
      );
      await _save(
        emit,
        () => _repository.setAccentColor(event.color),
        null,
        SecurityMutationOperation.accent,
      );
    });
    on<SecurityMutationSetLocaleCode>((event, emit) async {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.locale,
        ),
      );
      await _save(
        emit,
        () => _repository.setLocaleCode(event.code),
        null,
        SecurityMutationOperation.locale,
      );
    });
    on<SecurityMutationReset>(
      (event, emit) => emit(const SecurityMutationState()),
    );
  }
  final SecurityRepository _repository;

  Future<void> _onCreateVaultPassword(
    SecurityMutationCreateVaultPassword event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(
      state.copyWith(
        status: SecurityMutationStatus.inProgress,
        operation: SecurityMutationOperation.vaultSetup,
        message: null,
      ),
    );
    try {
      final created = await _repository.setupVaultPassword(
        event.requestPassword,
      );
      if (!created) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.idle,
            operation: SecurityMutationOperation.vaultSetup,
            message: null,
          ),
        );
        return;
      }
      if (!await _repository.isVaultReady()) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            operation: SecurityMutationOperation.vaultSetup,
            message: 'Security settings could not be updated.',
          ),
        );
        return;
      }
      await _repository.setOnboardingComplete();
      emit(
        state.copyWith(
          status: SecurityMutationStatus.success,
          operation: SecurityMutationOperation.vaultSetup,
          message: 'Onboarding complete',
        ),
      );
    } catch (error) {
      debugPrint('Security settings could not be updated: $error');
      emit(
        state.copyWith(
          status: SecurityMutationStatus.failure,
          operation: SecurityMutationOperation.vaultSetup,
          message: 'Security settings could not be updated.',
        ),
      );
    }
  }

  Future<void> _onSetAppLock(
    SecurityMutationSetAppLock event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(
      state.copyWith(
        status: SecurityMutationStatus.inProgress,
        operation: SecurityMutationOperation.appLock,
      ),
    );
    if (!await _confirmAuthentication(
      emit,
      event.enabled
          ? 'Authenticate to enable app lock.'
          : 'Authenticate to disable app lock.',
      SecurityMutationOperation.appLock,
      needsProtectionCheck: true,
      authenticate: () => _repository.authenticateAppLockChange(event.enabled),
    )) {
      return;
    }
    await _save(
      emit,
      () => _repository.setAppLockEnabled(event.enabled),
      event.enabled ? 'App lock enabled' : 'App lock disabled',
      SecurityMutationOperation.appLock,
    );
  }

  Future<void> _onSetBiometrics(
    SecurityMutationSetBiometrics event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(
      state.copyWith(
        status: SecurityMutationStatus.inProgress,
        operation: SecurityMutationOperation.biometrics,
      ),
    );
    try {
      final switched = event.enabled
          ? await _repository.switchToBiometrics()
          : await _repository.disableBiometrics();
      if (!switched) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            operation: SecurityMutationOperation.biometrics,
            message: 'Biometric authentication could not be updated.',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: SecurityMutationStatus.success,
          operation: SecurityMutationOperation.biometrics,
        ),
      );
    } catch (error) {
      debugPrint('Security settings could not be updated: $error');
      emit(
        state.copyWith(
          status: SecurityMutationStatus.failure,
          operation: SecurityMutationOperation.biometrics,
          message: 'Security settings could not be updated.',
        ),
      );
    }
  }

  Future<void> _onSetScreenPrivacy(
    SecurityMutationSetScreenPrivacy event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(
      state.copyWith(
        status: SecurityMutationStatus.inProgress,
        operation: SecurityMutationOperation.screenPrivacy,
      ),
    );
    if (!event.enabled &&
        !await _confirmAuthentication(
          emit,
          'Authenticate to disable screen privacy.',
          SecurityMutationOperation.screenPrivacy,
        )) {
      return;
    }
    await _save(
      emit,
      () => _repository.setScreenPrivacyEnabled(event.enabled),
      event.enabled ? 'Screen privacy enabled' : 'Screen privacy disabled',
      SecurityMutationOperation.screenPrivacy,
    );
  }

  Future<void> _onSetCodesHidden(
    SecurityMutationSetCodesHidden event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(
      state.copyWith(
        status: SecurityMutationStatus.inProgress,
        operation: SecurityMutationOperation.codesHidden,
      ),
    );
    if (!event.hidden &&
        !await _confirmAuthentication(
          emit,
          'Authenticate to show verification codes.',
          SecurityMutationOperation.codesHidden,
        )) {
      return;
    }
    await _save(
      emit,
      () => _repository.setCodesHidden(event.hidden),
      event.hidden ? 'Verification codes hidden' : 'Verification codes visible',
      SecurityMutationOperation.codesHidden,
    );
  }

  Future<void> _onSetNextCodeShown(
    SecurityMutationSetNextCodeShown event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(
      state.copyWith(
        status: SecurityMutationStatus.inProgress,
        operation: SecurityMutationOperation.nextCode,
      ),
    );
    if (event.shown &&
        !await _confirmAuthentication(
          emit,
          'Authenticate to show the next code.',
          SecurityMutationOperation.nextCode,
        )) {
      return;
    }
    await _save(
      emit,
      () => _repository.setNextCodeShown(event.shown),
      event.shown ? 'Next code preview enabled' : 'Next code preview disabled',
      SecurityMutationOperation.nextCode,
    );
  }

  /// Runs the capability check and the OS/app challenge for a sensitive
  /// preference. Always leaves the bloc in a terminal state: a thrown platform
  /// exception, a missing capability or a refusal all emit the existing
  /// failure message and return false.
  Future<bool> _confirmAuthentication(
    Emitter<SecurityMutationState> emit,
    String failureMessage,
    SecurityMutationOperation operation, {
    bool needsProtectionCheck = false,
    Future<bool> Function()? authenticate,
  }) async {
    try {
      final available = needsProtectionCheck
          ? await _repository.canProtectApp()
          : await _repository.canAuthenticate();
      if (!available) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            operation: operation,
            message: 'Set up a screen lock or biometrics first.',
          ),
        );
        return false;
      }
      if (!await (authenticate ?? _repository.authenticate)()) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            operation: operation,
            message: failureMessage,
          ),
        );
        return false;
      }
      return true;
    } catch (error) {
      debugPrint('Security authentication failed: $error');
      emit(
        state.copyWith(
          status: SecurityMutationStatus.failure,
          operation: operation,
          message: failureMessage,
        ),
      );
      return false;
    }
  }

  Future<void> _save(
    Emitter<SecurityMutationState> emit,
    Future<void> Function() action,
    String? successMessage,
    SecurityMutationOperation operation,
  ) async {
    try {
      await action();
      emit(
        state.copyWith(
          status: SecurityMutationStatus.success,
          operation: operation,
          message: successMessage,
        ),
      );
    } catch (error) {
      // Surfaced in console runs; the UI keeps the generic message so
      // platform error details never leak into snackbars.
      debugPrint('Security settings could not be updated: $error');
      emit(
        state.copyWith(
          status: SecurityMutationStatus.failure,
          operation: operation,
          message: 'Security settings could not be updated.',
        ),
      );
    }
  }
}
