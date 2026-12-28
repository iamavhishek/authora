import 'package:material_ui/material_ui.dart';

/// Brief feedback at the bottom of the screen.
extension AppMessage on ScaffoldMessengerState {
  /// Replaces the message on screen instead of queueing behind it: after
  /// copying three codes only the last confirmation still matters.
  void showMessage(String message) => this
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
