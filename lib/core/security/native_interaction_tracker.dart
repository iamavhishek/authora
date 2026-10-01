import 'package:flutter/foundation.dart';

class NativeInteractionTracker {
  final _CompletionNotifier _completionNotifier = _CompletionNotifier();
  int _depth = 0;
  bool _disposed = false;

  void addListener(VoidCallback listener) =>
      _completionNotifier.addListener(listener);

  void removeListener(VoidCallback listener) =>
      _completionNotifier.removeListener(listener);

  void dispose() {
    _disposed = true;
    _completionNotifier.dispose();
  }

  bool get isActive => _depth > 0;

  Future<T> run<T>(Future<T> Function() interaction) async {
    _depth++;
    try {
      return await interaction();
    } finally {
      _depth--;
      if (!isActive && !_disposed) _completionNotifier.completed();
    }
  }
}

class _CompletionNotifier extends ChangeNotifier {
  void completed() => notifyListeners();
}
