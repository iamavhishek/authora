import 'dart:io';
import 'dart:ui' as ui;

import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/data/repositories/tag_repository.dart';
import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/account_payload_database.dart';
import 'package:auth_app/data/services/account_payload_storage.dart';
import 'package:auth_app/data/services/account_vault_cipher.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/data/services/security_service.dart';
import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:auth_app/ui/features/add_account/views/add_account_sheet.dart';
import 'package:auth_app/ui/features/home/views/account_details_sheet.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr/qr.dart';

import '../test/support/qr_stress_fixture.dart';

Future<void> waitUntil(WidgetTester tester, bool Function() ready) async {
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (!ready()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Scanner/import did not become ready within 15 seconds.');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<File> qrFile(Directory directory, String uri) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  AccountQrPainter(QrImage(QrCode(payload: QrPayload.fromString(uri))))
      .paint(canvas, const Size(800, 800));
  final picture = recorder.endRecording();
  final image = await picture.toImage(800, 800);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  final file = File('${directory.path}/synthetic-qr.png');
  await file.writeAsBytes(bytes!.buffer.asUint8List());
  return file;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('100 native QR decodes and camera reopen/import cycles', (
    tester,
  ) async {
    final directory = await Directory.systemTemp.createTemp('tokn-qr-stress-');
    addTearDown(() => directory.delete(recursive: true));
    final name = 'tokn_qr_stress_${DateTime.now().microsecondsSinceEpoch}';
    final database = AccountPayloadDatabase(driftDatabase(name: name));
    addTearDown(() async {
      await database.delete(database.encryptedVaultRecords).go();
      await database.close();
    });
    final tracker = NativeInteractionTracker();
    addTearDown(tracker.dispose);
    final keys = stressStorage({});
    final settings = stressStorage({});
    final guard = AccountAccessGuard()..unlock();
    final store = SecureAccountStore(
      guard,
      payloadStorage: DriftAccountPayloadStorage(
        legacy: settings,
        database: database,
      ),
      vaultCipher: AccountVaultCipher(
        nativeInteractionTracker: tracker,
        deviceStorage: keys,
        protectedStorage: keys,
      ),
    );
    await store.setVaultPassword('Stress123!');
    final repository = AuthenticatorRepository(store: store);
    final mutation = AuthenticatorMutationBloc(repository);
    final query = SecurityQueryBloc(
      SecurityRepository(
        SecurityService(storage: settings, nativeInteractionTracker: tracker),
      ),
    );
    final tagQuery = TagQueryBloc(TagRepository(repository));
    final tagMutation = TagMutationBloc(TagRepository(repository));
    addTearDown(mutation.close);
    addTearDown(query.close);
    addTearDown(tagQuery.close);
    addTearDown(tagMutation.close);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: FilledButton(
                key: const ValueKey('stress-open-scanner'),
                onPressed: () {
                  mutation.add(const AuthenticatorMutationEvent.reset());
                  context.push('/scan');
                },
                child: const Text('Open test scanner'),
              ),
            ),
          ),
        ),
        GoRoute(path: '/scan', builder: (_, _) => const AddAccountSheet.scan()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: mutation),
          BlocProvider.value(value: query),
          BlocProvider.value(value: tagQuery),
          BlocProvider.value(value: tagMutation),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final stopwatch = Stopwatch()..start();
    for (var index = 0; index < 100; index++) {
      await tester.tap(
        find.byKey(const ValueKey('stress-open-scanner')),
        pointer: 10000 + index,
      );
      await waitUntil(
        tester,
        () => find.byType(MobileScanner).evaluate().isNotEmpty,
      );
      final scanner = tester.widget<MobileScanner>(find.byType(MobileScanner));
      final controller = scanner.controller!;
      await waitUntil(
        tester,
        () => controller.value.isRunning || controller.value.error != null,
      );
      expect(
        controller.value.error,
        isNull,
        reason: 'Camera cycle ${index + 1}',
      );
      expect(controller.value.isRunning, isTrue);
      if (index == 19 || index == 39 || index == 99) {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          controller.value.isRunning,
          isFalse,
          reason: 'Camera must stop when inactive',
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await waitUntil(tester, () => controller.value.isRunning);
      }
      final uri = stressQrUri(index);
      final file = await qrFile(directory, uri);
      final capture = await controller.analyzeImage(file.path);
      expect(capture, isNotNull, reason: 'Native QR decode ${index + 1}');
      expect(capture!.barcodes.map((b) => b.rawValue), contains(uri));
      // Use the actual scanner detection callback with native-decoded data.
      scanner.onDetect!(capture);
      await waitUntil(tester, () => mutation.state.preview != null);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Import'), pointer: 20000 + index);
      await waitUntil(
        tester,
        () => find
            .byKey(const ValueKey('stress-open-scanner'))
            .evaluate()
            .isNotEmpty,
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(await repository.loadAccounts(), hasLength(index + 1));
      expect(tester.takeException(), isNull, reason: 'QR import ${index + 1}');
      if ([20, 40, 100].contains(index + 1)) {
        debugPrint(
          'QR STRESS: ${index + 1} native decodes, camera cycles and imports passed in ${stopwatch.elapsedMilliseconds}ms',
        );
      }
    }
    final accounts = await repository.loadAccounts();
    expect(accounts.map((a) => a.secret).toSet(), hasLength(100));
    final payload = await database.readValue(
      DriftAccountPayloadStorage.accountsKey,
    );
    expect(payload, startsWith(AccountVaultCipher.prefix));
    for (final account in accounts) {
      expect(payload, isNot(contains(account.secret)));
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 300));
    await database.delete(database.encryptedVaultRecords).go();
  }, timeout: const Timeout(Duration(minutes: 10)));
}
