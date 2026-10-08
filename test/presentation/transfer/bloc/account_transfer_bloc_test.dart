import 'dart:async';

import 'package:auth_app/data/repositories/account_transfer_repository.dart';
import 'package:auth_app/data/services/account_transfer_codec.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:auth_app/presentation/transfer/bloc/account_transfer_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements AccountTransferRepository {}

void main() {
  final demo = const AccountTransferCodec().demo();
  setUpAll(() {
    registerFallbackValue(TransferFormat.json);
    registerFallbackValue(demo);
    registerFallbackValue(() => true);
  });

  test(
    'preview exposes summaries only and imports only on confirmation',
    () async {
      final repository = _Repository();
      when(() => repository.preview(isActive: any(named: 'isActive')))
          .thenAnswer((_) async => demo);
      when(() => repository.import(any(), isActive: any(named: 'isActive')))
          .thenAnswer((_) async => (added: 1, skipped: 0));
      final bloc = AccountTransferBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const PreviewImport());
      final preview = await bloc.stream.firstWhere(
        (s) => s.status == TransferStatus.preview,
      );
      expect(preview.preview.single.issuer, 'Example service');
      expect(preview.toString(), isNot(contains(demo.accounts.single.secret)));
      verifyNever(
        () => repository.import(any(), isActive: any(named: 'isActive')),
      );
      bloc.add(const ConfirmImport());
      final success = await bloc.stream.firstWhere((s) => s.didImport);
      expect(success.added, 1);
      expect(success.preview, isEmpty);
    },
  );

  test('cancel discards the private import draft', () async {
    final repository = _Repository();
    when(() => repository.preview(isActive: any(named: 'isActive')))
        .thenAnswer((_) async => demo);
    final bloc = AccountTransferBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const PreviewImport());
    await bloc.stream.firstWhere((s) => s.status == TransferStatus.preview);
    bloc.add(const CancelTransfer());
    await bloc.stream.firstWhere((s) => s.status == TransferStatus.idle);
    bloc.add(const ConfirmImport());
    await bloc.stream.firstWhere((s) => s.status == TransferStatus.idle);
    verifyNever(
      () => repository.import(any(), isActive: any(named: 'isActive')),
    );
  });

  test('late export after cancellation cannot show success', () async {
    final repository = _Repository();
    final completer = Completer<bool>();
    bool Function()? active;
    when(
      () => repository.export(
        any(),
        demo: any(named: 'demo'),
        isActive: any(named: 'isActive'),
      ),
    ).thenAnswer((invocation) {
      active = invocation.namedArguments[#isActive] as bool Function();
      return completer.future;
    });
    final bloc = AccountTransferBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const ExportAccounts(TransferFormat.json));
    await bloc.stream.firstWhere((s) => s.status == TransferStatus.busy);
    expect(active!(), isTrue);
    bloc.add(const CancelTransfer());
    await bloc.stream.firstWhere((s) => s.status == TransferStatus.idle);
    expect(active!(), isFalse);
    completer.complete(true);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.status, TransferStatus.idle);
  });

  test('close invalidates an in-flight native operation', () async {
    final repository = _Repository();
    final completer = Completer<bool>();
    bool Function()? active;
    when(
      () => repository.export(
        any(),
        demo: any(named: 'demo'),
        isActive: any(named: 'isActive'),
      ),
    ).thenAnswer((invocation) {
      active = invocation.namedArguments[#isActive] as bool Function();
      return completer.future;
    });
    final bloc = AccountTransferBloc(repository);
    bloc.add(const ExportAccounts(TransferFormat.json));
    await bloc.stream.firstWhere((s) => s.status == TransferStatus.busy);
    final closing = bloc.close();
    expect(active!(), isFalse);
    completer.complete(false);
    await closing;
  });

  test('duplicate export events are ignored while busy', () async {
    final repository = _Repository();
    final completer = Completer<bool>();
    when(
      () => repository.export(
        any(),
        demo: any(named: 'demo'),
        isActive: any(named: 'isActive'),
      ),
    ).thenAnswer((_) => completer.future);
    final bloc = AccountTransferBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const ExportAccounts(TransferFormat.json));
    await bloc.stream.firstWhere((s) => s.status == TransferStatus.busy);
    bloc.add(const ExportAccounts(TransferFormat.sql));
    await Future<void>.delayed(Duration.zero);
    completer.complete(true);
    await bloc.stream.firstWhere((s) => s.status == TransferStatus.success);
    verify(
      () => repository.export(
        any(),
        demo: any(named: 'demo'),
        isActive: any(named: 'isActive'),
      ),
    ).called(1);
  });

  test(
    'unexpected errors are redacted and a failed confirmation clears the draft',
    () async {
      final repository = _Repository();
      when(() => repository.preview(isActive: any(named: 'isActive')))
          .thenAnswer((_) async => demo);
      when(() => repository.import(any(), isActive: any(named: 'isActive')))
          .thenThrow(StateError('secret key should not reach UI'));
      final bloc = AccountTransferBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const PreviewImport());
      await bloc.stream.firstWhere((s) => s.status == TransferStatus.preview);
      bloc.add(const ConfirmImport());
      final error = await bloc.stream.firstWhere(
        (s) => s.status == TransferStatus.error,
      );
      expect(error.message, isNot(contains('secret key')));
      expect(error.preview, isEmpty);
      bloc.add(const ConfirmImport());
      await bloc.stream.firstWhere((s) => s.status == TransferStatus.idle);
      verify(() => repository.import(any(), isActive: any(named: 'isActive')))
          .called(1);
    },
  );
}
