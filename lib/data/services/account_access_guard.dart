class AccountAccessGuard {
  bool _isUnlocked = false;
  int _epoch = 0;
  final List<void Function()> _lockListeners = [];

  void addLockListener(void Function() listener) =>
      _lockListeners.add(listener);

  bool get isUnlocked => _isUnlocked;
  int get epoch => _epoch;

  void unlock() => _isUnlocked = true;

  void lock() {
    _epoch++;
    _isUnlocked = false;
    for (final listener in _lockListeners) {
      listener();
    }
  }

  void requireUnlocked() {
    if (!_isUnlocked) {
      throw StateError('Account secrets are locked.');
    }
  }
}
