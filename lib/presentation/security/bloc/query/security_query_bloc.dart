import 'dart:async';

import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SecurityQueryBloc extends Bloc<SecurityQueryEvent, SecurityQueryState> {
  SecurityQueryBloc(this._repository) : super(const SecurityQueryState()) {
    on<SecurityQueryLoad>((event, emit) async {
      emit(state.copyWith(status: SecurityQueryStatus.loading));
      await _load(emit);
    });
    on<SecurityQueryRefresh>((event, emit) => _load(emit));
  }
  final SecurityRepository _repository;
  Future<void> _load(Emitter<SecurityQueryState> emit) async {
    try {
      final settings = await _repository.loadSettings();
      // Only the values the critical load owns. The deferred preferences are
      // emitted after they load; re-emitting defaults here would flash hidden
      // codes visible (and reset sort/layout) on every refresh.
      emit(
        state.copyWith(
          status: SecurityQueryStatus.loaded,
          appLockEnabled: settings.appLockEnabled,
          vaultPasswordEnabled: settings.vaultPasswordEnabled,
          biometricUnlockEnabled: settings.biometricUnlockEnabled,
          appPinEnabled: settings.appPinEnabled,
          screenPrivacyEnabled: settings.screenPrivacyEnabled,
          hideCodes: settings.hideCodes,
          showAccountName: settings.showAccountName,
          themeMode: settings.themeMode,
          accentColor: settings.accentColor,
          deviceAccent: settings.deviceAccent,
          onboardingComplete: settings.onboardingComplete,
          localeCode: settings.localeCode,
          vaultOrphaned: settings.vaultOrphaned,
          errorMessage: null,
        ),
      );
      // Native screenshot protection is not needed to paint the first frame.
      unawaited(
        _repository
            .setScreenPrivacyEnabled(settings.screenPrivacyEnabled)
            .catchError((_) {}),
      );
      // Non-critical preferences arrive after the lock screen / home screen
      // is already interactive. A failure here must not replace the loaded
      // critical state with an error screen, and must keep the last known
      // values instead of falling back to defaults.
      try {
        final deferred = await _repository.loadDeferredSettings();
        emit(
          state.copyWith(
            showNextCode: deferred.showNextCode,
            copyWhenHiddenEnabled: deferred.copyWhenHiddenEnabled,
            tapToCopyEnabled: deferred.tapToCopyEnabled,
            onlineIconsEnabled: deferred.onlineIconsEnabled,
            accountSort: deferred.accountSort,
            gridViewEnabled: deferred.gridViewEnabled,
          ),
        );
      } catch (_) {
        // Keep the previous deferred preferences; they are non-essential.
      }
    } catch (_) {
      emit(
        state.copyWith(
          status: SecurityQueryStatus.error,
          errorMessage: 'Security settings could not be loaded.',
        ),
      );
    }
  }
}
