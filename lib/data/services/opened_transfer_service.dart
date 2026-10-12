import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:auth_app/data/services/account_transfer_codec.dart';
import 'package:auth_app/data/services/transfer_file_service.dart';
import 'package:auth_app/domain/models/account_transfer.dart';

/// Holds only the encrypted file until onboarding and unlocking finish.
class OpenedTransferService {
  final _changes = ValueNotifier(0);
  void addListener(VoidCallback listener) => _changes.addListener(listener);
  void removeListener(VoidCallback listener) =>
      _changes.removeListener(listener);
  OpenedTransferService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('authly/file_open');
  final MethodChannel _channel;
  TransferFile? _file;
  FormatException? _error;
  bool get hasPending => _file != null || _error != null;

  Future<void> initialize() async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openFile') receive(call.arguments);
    });
    try {
      final pending = await _channel.invokeMethod<Object?>('getPending');
      if (pending != null) receive(pending);
    } on MissingPluginException {
      // File associations are supported on Android, iOS and macOS.
    }
  }

  void receive(Object? payload) {
    try {
      if (payload is! Map ||
          payload['name'] is! String ||
          !['.authora', '.tokn'].any(
            (extension) =>
                (payload['name'] as String).toLowerCase().endsWith(extension),
          ) ||
          payload['bytes'] is! Uint8List) {
        throw const FormatException(AccountTransferCodec.invalidFile);
      }
      final bytes = payload['bytes'] as Uint8List;
      if (bytes.length > AccountTransferCodec.maxBytes) {
        throw const FormatException('Import files must be smaller than 5 MB.');
      }
      _file = TransferFile(utf8.decode(bytes), TransferFormat.authora);
      _error = null;
    } on FormatException catch (error) {
      _file = null;
      _error = error;
    }
    _changes.value++;
  }

  TransferFile? take() {
    final file = _file;
    final error = _error;
    _file = null;
    _error = null;
    if (error != null) throw error;
    return file;
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
    _changes.dispose();
  }
}
