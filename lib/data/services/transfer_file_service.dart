import 'package:auth_app/data/services/opened_transfer_service.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/services/account_transfer_codec.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:file_picker/file_picker.dart';

class TransferFile {
  const TransferFile(this.content, this.format);
  final String content;
  final TransferFormat format;

  @override
  String toString() => 'TransferFile(redacted)';
}

class TransferFileService {
  TransferFileService(this.tracker, {this.openedFiles});
  final OpenedTransferService? openedFiles;
  final NativeInteractionTracker tracker;

  Future<TransferFile?> pick() => tracker.run(() async {
    if (openedFiles?.hasPending ?? false) return openedFiles!.take();
    final file = await FilePicker.pickFile(
      dialogTitle: 'Import Authora accounts',
      type: FileType.custom,
      allowedExtensions: ['authora', 'tokn', 'json', 'sql'],
    );
    if (file == null) return null;
    final format = switch (file.extension?.toLowerCase()) {
      'authora' || 'tokn' => TransferFormat.authora,
      'json' => TransferFormat.json,
      'sql' => TransferFormat.sql,
      _ => throw const FormatException(AccountTransferCodec.invalidFile),
    };
    final length = await file.length();
    if (length != null && length > AccountTransferCodec.maxBytes) {
      throw const FormatException('Import files must be smaller than 5 MB.');
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in file.readAsByteStream()) {
      if (bytes.length + chunk.length > AccountTransferCodec.maxBytes) {
        throw const FormatException('Import files must be smaller than 5 MB.');
      }
      bytes.add(chunk);
    }
    return TransferFile(utf8.decode(bytes.takeBytes()), format);
  });

  Future<bool> save(
    String content,
    TransferFormat format, {
    bool demo = false,
  }) => tracker.run(
    () async =>
        await FilePicker.saveFile(
          fileName:
              'authora-${demo ? 'import-demo' : 'export'}.${format.extension}',
          bytes: Uint8List.fromList(utf8.encode(content)),
          mimeType: format.mimeType,
          dialogTitle: demo ? 'Save import demo' : 'Save Authora export',
          type: FileType.custom,
          allowedExtensions: [format.extension],
        ) !=
        null,
  );
}
