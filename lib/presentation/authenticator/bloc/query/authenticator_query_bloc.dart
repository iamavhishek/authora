import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/domain/models/auth_account.dart';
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
  }

  final AuthenticatorRepository _repository;
  List<AuthAccount> _accounts = const [];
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

  void _emitCodes(Emitter<AuthenticatorQueryState> emit, DateTime now) {
    final query = state.query.toLowerCase();
    final accounts = _accounts.where(
      (account) =>
          query.isEmpty ||
          account.issuer.toLowerCase().contains(query) ||
          account.label.toLowerCase().contains(query),
    );
    final seconds = 30 - (now.second % 30);
    emit(
      state.copyWith(
        status: AuthenticatorQueryStatus.loaded,
        codes: accounts
            .map((account) => _repository.codeFor(account, now))
            .toList(growable: false),
        secondsRemaining: seconds,
        progress: seconds / 30,
        errorMessage: null,
      ),
    );
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    _ticker = null;
    return super.close();
  }
}
