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
      emit(
        state.copyWith(
          status: SecurityQueryStatus.loaded,
          appLockEnabled: settings.appLockEnabled,
          vaultPasswordEnabled: settings.vaultPasswordEnabled,
          biometricUnlockEnabled: settings.biometricUnlockEnabled,
          appPinEnabled: settings.appPinEnabled,
          screenPrivacyEnabled: settings.screenPrivacyEnabled,
          hideCodes: settings.hideCodes,
          copyWhenHiddenEnabled: settings.copyWhenHiddenEnabled,
          showNextCode: settings.showNextCode,
          tapToCopyEnabled: settings.tapToCopyEnabled,
          onlineIconsEnabled: settings.onlineIconsEnabled,
          showAccountName: settings.showAccountName,
          accountSort: settings.accountSort,
          gridViewEnabled: settings.gridViewEnabled,
          themeMode: settings.themeMode,
          accentColor: settings.accentColor,
          deviceAccent: settings.deviceAccent,
          onboardingComplete: settings.onboardingComplete,
          localeCode: settings.localeCode,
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
      // critical state with an error screen.
      try {
        final deferred = await _repository.loadDeferredSettings();
        emit(
          state.copyWith(
            hideCodes: deferred.hideCodes,
            showNextCode: deferred.showNextCode,
            copyWhenHiddenEnabled: deferred.copyWhenHiddenEnabled,
            tapToCopyEnabled: deferred.tapToCopyEnabled,
            onlineIconsEnabled: deferred.onlineIconsEnabled,
            showAccountName: deferred.showAccountName,
            accountSort: deferred.accountSort,
            gridViewEnabled: deferred.gridViewEnabled,
          ),
        );
      } catch (_) {
        // Keep the critical settings; deferred preferences are non-essential.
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
