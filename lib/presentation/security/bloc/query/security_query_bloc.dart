import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';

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
      await _repository.setScreenPrivacyEnabled(settings.screenPrivacyEnabled);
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
