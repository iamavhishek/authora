import 'package:flutter/foundation.dart';

import '../../../../data/services/security_service.dart';

class SecurityViewModel extends ChangeNotifier {
  SecurityViewModel(this._service);

  final SecurityService _service;
  bool isLoading = true;
  bool isLocked = false;
  bool appLockEnabled = false;
  bool isAuthenticating = false;
  String? error;

  Future<void> initialize() async {
    try {
      await _service.enableScreenProtection();
    } catch (_) {
      error = 'Screen privacy is not available on this device.';
    }
    try {
      appLockEnabled = await _service.isAppLockEnabled();
      isLocked = appLockEnabled;
    } catch (_) {
      error = 'App lock settings could not be loaded.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
    if (isLocked) await unlock();
  }

  Future<void> unlock() async {
    if (!isLocked || isAuthenticating) return;
    isAuthenticating = true;
    error = null;
    notifyListeners();
    final authenticated = await _service.authenticate();
    isAuthenticating = false;
    if (authenticated) {
      isLocked = false;
    } else {
      error = 'Authentication was not completed.';
    }
    notifyListeners();
  }

  Future<bool> setAppLockEnabled(bool enabled) async {
    error = null;
    if (enabled) {
      final available = await _service.canAuthenticate();
      if (!available) {
        error = 'Set up a device PIN, fingerprint, or Face ID first.';
        notifyListeners();
        return false;
      }
      isLocked = true;
      final authenticated = await _service.authenticate();
      isLocked = false;
      if (!authenticated) {
        error = 'Authenticate to enable app lock.';
        notifyListeners();
        return false;
      }
    }
    await _service.setAppLockEnabled(enabled);
    appLockEnabled = enabled;
    notifyListeners();
    return true;
  }

  void lock() {
    if (!appLockEnabled || isAuthenticating) return;
    isLocked = true;
    error = null;
    notifyListeners();
  }
}
