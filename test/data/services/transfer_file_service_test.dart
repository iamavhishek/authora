import 'dart:convert';
import 'dart:typed_data';

import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/services/account_transfer_codec.dart';
import 'package:authora/data/services/transfer_file_service.dart';
import 'package:authora/domain/models/account_transfer.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';

final class _File extends PlatformFile {
  _File(this.name, this.chunks, {this.reportedLength});
  @override
  final String name;
  final List<Uint8List> chunks;
  final int? reportedLength;
  @override
  Uri get uri => Uri.parse('file:///demo.json');
  @override
  Never get xFile => throw UnimplementedError();
  @override
  int? lengthSync() => reportedLength;
  @override
  Future<int?> length() async => reportedLength;
  @override
  Future<Uint8List> readAsBytes() async => throw UnimplementedError();
  @override
  Stream<Uint8List> readAsByteStream() => Stream.fromIterable(chunks);
}

class _Picker extends FilePickerPlatform {
  _Picker(this.tracker);
  final NativeInteractionTracker tracker;
  PlatformFile? file;
  String? savedName;
  Uint8List? savedBytes;
  String? savedMime;
  bool cancelSave = false;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    expect(tracker.isActive, isTrue);
    // Never filtered: Android has no MIME type for .authora, so a filter
    // would grey out the app's own backups.
    expect(type, FileType.any);
    expect(allowedExtensions, isNull);
    return file;
  }

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    expect(tracker.isActive, isTrue);
    savedName = fileName;
    savedBytes = bytes;
    savedMime = mimeType;
    return cancelSave ? null : Uri.parse('file:///chosen-file');
  }
}

void main() {
  test(
    'exports Authora backups and imports both encrypted extensions',
    () async {
      final previous = FilePickerPlatform.instance;
      addTearDown(() => FilePickerPlatform.instance = previous);
      final tracker = NativeInteractionTracker();
      addTearDown(tracker.dispose);
      final picker = _Picker(tracker);
      FilePickerPlatform.instance = picker;
      final service = TransferFileService(tracker);
      expect(await service.save('encrypted', TransferFormat.authora), isTrue);
      expect(picker.savedName, 'authora-export.authora');
      expect(picker.savedMime, 'application/vnd.authora.backup');
      for (final extension in ['authora', 'tokn']) {
        picker.file = _File('backup.$extension', [
          Uint8List.fromList(utf8.encode('encrypted')),
        ]);
        expect((await service.pick())!.format, TransferFormat.authora);
      }
    },
  );
  test(
    'imports UTF-8 streams using native suspension and extension filtering',
    () async {
      final previous = FilePickerPlatform.instance;
      addTearDown(() => FilePickerPlatform.instance = previous);
      final tracker = NativeInteractionTracker();
      final picker = _Picker(tracker)
        ..file = _File('demo.JSON', [
          Uint8List.fromList(utf8.encode('नाम')),
        ]);
      FilePickerPlatform.instance = picker;
      final result = await TransferFileService(tracker).pick();
      expect(result!.content, 'नाम');
      expect(result.format, TransferFormat.json);
      expect(tracker.isActive, isFalse);
    },
  );

  test('cancelled pick and save leave native tracking inactive', () async {
    final previous = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = previous);
    final tracker = NativeInteractionTracker();
    final picker = _Picker(tracker)..cancelSave = true;
    FilePickerPlatform.instance = picker;
    final service = TransferFileService(tracker);
    expect(await service.pick(), isNull);
    expect(await service.save('{}', TransferFormat.json), isFalse);
    expect(tracker.isActive, isFalse);
  });

  test(
    'rejects HTML imports and oversized data even with a false reported size',
    () async {
      final previous = FilePickerPlatform.instance;
      addTearDown(() => FilePickerPlatform.instance = previous);
      final tracker = NativeInteractionTracker();
      final picker = _Picker(tracker);
      FilePickerPlatform.instance = picker;
      final service = TransferFileService(tracker);
      picker.file = _File('backup.html', []);
      await expectLater(service.pick(), throwsFormatException);
      picker.file = _File(
        'backup.sql',
        [],
        reportedLength: AccountTransferCodec.maxBytes + 1,
      );
      await expectLater(service.pick(), throwsFormatException);
      picker.file = _File('backup.json', [
        Uint8List(AccountTransferCodec.maxBytes),
        Uint8List(1),
      ], reportedLength: 0);
      await expectLater(service.pick(), throwsFormatException);
      expect(tracker.isActive, isFalse);
    },
  );

  test('save provides actual bytes, MIME type and demo extension to the native dialog', () async {
    final previous = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = previous);
    final tracker = NativeInteractionTracker();
    final picker = _Picker(tracker);
    FilePickerPlatform.instance = picker;
    final service = TransferFileService(tracker);
    expect(
      await service.save('नमुना SQL', TransferFormat.sql, demo: true),
      isTrue,
    );
    expect(picker.savedName, 'authora-import-demo.sql');
    expect(picker.savedMime, 'application/sql');
    expect(utf8.decode(picker.savedBytes!), 'नमुना SQL');
    expect(tracker.isActive, isFalse);
  });
}
