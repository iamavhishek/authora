import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/generated_code.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_state.dart';

class AuthenticatorQueryBloc
    extends Bloc<AuthenticatorQueryEvent, AuthenticatorQueryState> {
  AuthenticatorQueryBloc(this._repository)
    : super(const AuthenticatorQueryState()) {
    on<AuthenticatorQueryLoad>(_onLoad);
    on<AuthenticatorQueryRefresh>(_onRefresh);
    on<AuthenticatorQueryClear>(_onClear);
    on<AuthenticatorQueryTick>(_onTick);
    on<AuthenticatorQuerySearch>(_onSearch);
    on<AuthenticatorQuerySubmitPin>(_onSubmitPin);
    on<AuthenticatorQueryClearPin>(_onClearPin);
    on<AuthenticatorQueryHotpRevealed>(_onHotpRevealed);
  }

  final AuthenticatorRepository _repository;
  List<AuthenticatorAccount> _accounts = const [];
  // Foreground-session-only legacy PINs. Never persisted, never logged.
  final Map<String, String> _sessionPins = {};
  // Last explicitly generated HOTP codes, keyed by account id.
  final Map<String, GeneratedCode> _lastHotp = {};
  Timer? _ticker;
  int _accessEpoch = 0;

  Future<void> _onLoad(
    AuthenticatorQueryLoad event,
    Emitter<AuthenticatorQueryState> emit,
  ) async {
    emit(state.copyWith(status: AuthenticatorQueryStatus.loading));
    try {
      final accessEpoch = _accessEpoch;
      final accounts = await _repository.loadAccounts();
      if (accessEpoch != _accessEpoch) return;
      _accounts = accounts;
      _ticker ??= Timer.periodic(
        const Duration(seconds: 1),
        (_) => add(AuthenticatorQueryEvent.tick(DateTime.now())),
      );
      _emitCodes(emit, DateTime.now());
    } catch (_) {
      emit(
        state.copyWith(
          status: AuthenticatorQueryStatus.error,
          errorMessage: 'Could not open secure storage.',
        ),
      );
    }
  }

  Future<void> _onRefresh(
    AuthenticatorQueryRefresh event,
    Emitter<AuthenticatorQueryState> emit,
  ) async {
    try {
      final accessEpoch = _accessEpoch;
      final accounts = await _repository.loadAccounts();
      if (accessEpoch != _accessEpoch) return;
      _accounts = accounts;
      // Drop HOTP entries whose accounts vanished (deleted); keep the rest
      // so a refresh never advances or replaces a revealed code.
      _lastHotp.removeWhere(
        (id, code) {
          final account = _accounts.where((a) => a.id == id).firstOrNull;
          final config = account?.config;
          return config is! HotpConfig ||
              config.counter != (code.counter ?? -2) + 1;
        },
      );
      _emitCodes(emit, DateTime.now());
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Could not refresh accounts.'));
    }
  }

  void _onClear(
    AuthenticatorQueryClear event,
    Emitter<AuthenticatorQueryState> emit,
  ) {
    _accessEpoch++;
    _ticker?.cancel();
    _ticker = null;
    _accounts = const [];
    _wipeSessionSecrets();
    _lastHotp.clear();
    emit(const AuthenticatorQueryState());
  }

  void _onTick(
    AuthenticatorQueryTick event,
    Emitter<AuthenticatorQueryState> emit,
  ) => _emitCodes(emit, event.now);

  void _onSearch(
    AuthenticatorQuerySearch event,
    Emitter<AuthenticatorQueryState> emit,
  ) {
    emit(state.copyWith(query: event.query.trim()));
    _emitCodes(emit, DateTime.now());
  }

  void _onSubmitPin(
    AuthenticatorQuerySubmitPin event,
    Emitter<AuthenticatorQueryState> emit,
  ) {
    final account = _accounts
        .where((item) => item.id == event.accountId)
        .firstOrNull;
    if (account == null) return;
    // Validate before holding: a wrong PIN must not be cached.
    try {
      _repository.codeFor(account, DateTime.now(), pin: event.pin);
    } catch (_) {
      emit(state.copyWith(errorMessage: 'That PIN is not correct.'));
      return;
    }
    _sessionPins[event.accountId] = event.pin;
    _emitCodes(emit, DateTime.now());
  }

  void _onClearPin(
    AuthenticatorQueryClearPin event,
    Emitter<AuthenticatorQueryState> emit,
  ) {
    _sessionPins.remove(event.accountId);
    _emitCodes(emit, DateTime.now());
  }

  void _onHotpRevealed(
    AuthenticatorQueryHotpRevealed event,
    Emitter<AuthenticatorQueryState> emit,
  ) {
    if (!_accounts.any(
      (a) => a.id == event.code.accountId && a.kind == 'hotp',
    )) {
      return;
    }
    _lastHotp[event.code.accountId] = event.code;
    _emitCodes(emit, DateTime.now());
  }

  void _emitCodes(Emitter<AuthenticatorQueryState> emit, DateTime now) {
    final query = state.query.toLowerCase();
    final codes = <GeneratedCode>[];
    for (final account in _accounts) {
      if (query.isNotEmpty &&
          !account.issuer.toLowerCase().contains(query) &&
          !account.label.toLowerCase().contains(query)) {
        continue;
      }
      final revealed = _lastHotp[account.id];
      if (revealed != null && account.kind == 'hotp') {
        codes.add(revealed);
        continue;
      }
      if (account.kind == 'hotp') {
        codes.add(
          GeneratedCode(
            accountId: account.id,
            issuer: account.issuer,
            label: account.label,
            kind: account.kind,
            code: '',
          ),
        );
        continue;
      }
      try {
        codes.add(
          _repository.codeFor(
            account,
            now,
            pin: _sessionPins[account.id],
          ),
        );
      } catch (_) {
        // A single unreadable account must not blank the whole list.
        continue;
      }
    }
    emit(
      state.copyWith(
        status: AuthenticatorQueryStatus.loaded,
        codes: codes,
        errorMessage: null,
      ),
    );
  }

  void _wipeSessionSecrets() {
    // Strings are immutable; dropping references is the practical wipe.
    _sessionPins.clear();
  }

  @override
  Future<void> close() {
    _accessEpoch++;
    _accounts = const [];
    _ticker?.cancel();
    _ticker = null;
    _wipeSessionSecrets();
    _lastHotp.clear();
    return super.close();
  }
}
