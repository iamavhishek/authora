import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/authenticator_repository.dart';
import '../../../../domain/models/auth_account.dart';
import '../../../../domain/models/auth_code.dart';

class AuthenticatorViewModel extends ChangeNotifier {
  AuthenticatorViewModel({required this._repository});
  final AuthenticatorRepository _repository;
  final List<AuthAccount> _accounts = [];
  Timer? _timer;
  DateTime _now = DateTime.now();
  String _query = '';
  bool isLoading = true;
  String? error;
  int get secondsRemaining => 30 - (_now.second % 30);
  double get progress => secondsRemaining / 30;
  List<AuthCode> get codes {
    final query = _query.toLowerCase();
    return _accounts
        .where(
          (a) =>
              query.isEmpty ||
              a.issuer.toLowerCase().contains(query) ||
              a.label.toLowerCase().contains(query),
        )
        .map((a) => _repository.codeFor(a, _now))
        .toList(growable: false);
  }

  Future<void> initialize() async {
    try {
      _accounts.addAll(await _repository.loadAccounts());
    } catch (_) {
      error = 'Could not open secure storage.';
    }
    isLoading = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _now = DateTime.now();
      notifyListeners();
    });
  }

  void search(String value) {
    _query = value.trim();
    notifyListeners();
  }

  Future<void> addFromUri(String uri) async {
    final account = _repository.accountFromUri(uri);
    if (_accounts.any(
      (a) => a.issuer == account.issuer && a.label == account.label,
    )) {
      throw const FormatException('That account already exists.');
    }
    _accounts.add(account);
    await _repository.saveAccounts(_accounts);
    notifyListeners();
  }

  Future<void> addManual({
    required String issuer,
    required String label,
    required String secret,
  }) => addFromUri(
    Uri(
      scheme: 'otpauth',
      host: 'totp',
      path: '$issuer:$label',
      queryParameters: {'secret': secret, 'issuer': issuer},
    ).toString(),
  );
  Future<void> remove(String id) async {
    _accounts.removeWhere((a) => a.id == id);
    await _repository.saveAccounts(_accounts);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
