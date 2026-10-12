import 'dart:convert';

import 'package:auth_app/data/services/opened_transfer_service.dart';
import 'package:auth_app/data/services/transfer_file_service.dart';
import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('test/file_open');

  test('legacy .tokn backups still open in Authora', () {
    final opened = OpenedTransferService(channel: channel);
    addTearDown(opened.dispose);
    opened.receive({
      'name': 'backup.TOKN',
      'bytes': Uint8List.fromList(utf8.encode('legacy')),
    });
    expect(opened.take()!.format, TransferFormat.authora);
  });
  Map<String, Object> payload(
    String content, {
    String name = 'backup.authora',
  }) => {'name': name, 'bytes': Uint8List.fromList(utf8.encode(content))};

  test(
    'cold start retains encrypted file and bypasses the picker once',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => payload('encrypted envelope'),
      );
      final opened = OpenedTransferService(channel: channel);
      final tracker = NativeInteractionTracker();
      addTearDown(opened.dispose);
      addTearDown(tracker.dispose);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await opened.initialize();
      expect(opened.hasPending, isTrue);
      final file = await TransferFileService(
        tracker,
        openedFiles: opened,
      ).pick();
      expect(file!.format, TransferFormat.authora);
      expect(file.content, 'encrypted envelope');
      expect(opened.hasPending, isFalse);
      expect(opened.take(), isNull);
    },
  );

  test('warm native delivery queues a file', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    final opened = OpenedTransferService(channel: channel);
    addTearDown(opened.dispose);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await opened.initialize();
    await messenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec().encodeMethodCall(
        MethodCall('openFile', payload('warm')),
      ),
      (_) {},
    );
    expect(opened.take()!.content, 'warm');
  });

  test(
    'rejects wrong extension, unreadable files, invalid UTF8 and oversize data',
    () {
      final opened = OpenedTransferService(channel: channel);
      addTearDown(opened.dispose);
      for (final invalid in <Object>[
        payload('x', name: 'file.json'),
        {'name': 'file.authora'},
        {
          'name': 'file.authora',
          'bytes': Uint8List.fromList([255]),
        },
        {'name': 'file.authora', 'bytes': Uint8List(5 * 1024 * 1024 + 1)},
      ]) {
        opened.receive(invalid);
        expect(opened.hasPending, isTrue);
        expect(opened.take, throwsFormatException);
        expect(opened.hasPending, isFalse);
      }
    },
  );
}
