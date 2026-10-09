import 'dart:async';

import 'package:auth_app/data/repositories/account_transfer_repository.dart';
import 'package:auth_app/data/services/account_transfer_codec.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_bloc.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_event.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_state.dart';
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

  test('confirm imports the staged draft and reports counts', () async {
    final repository = _Repository();
    AccountTransfer? staged = demo;
    when(() => repository.takeStagedBackup()).thenAnswer((_) {
      final backup = staged;
      staged = null;
      return backup;
    });
    when(
      () => repository.import(any(), isActive: any(named: 'isActive')),
    ).thenAnswer((_) async => (added: 1, skipped: 0));
    final bloc = TransferMutationBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const TransferMutationEvent.confirmImport());
    final success = await bloc.stream.firstWhere(
      (s) => s.status == TransferMutationStatus.success,
    );
    expect(success.didImport, isTrue);
    expect(success.added, 1);
    expect(success.toString(), isNot(contains(demo.accounts.single.secret)));
  });

  test('confirm without a staged draft is a no-op', () async {
    final repository = _Repository();
    final bloc = TransferMutationBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const TransferMutationEvent.confirmImport());
    await bloc.stream.firstWhere(
      (s) => s.status == TransferMutationStatus.idle,
    );
    verifyNever(
      () => repository.import(any(), isActive: any(named: 'isActive')),
    );
  });

  test('late export after reset cannot show success', () async {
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
    final bloc = TransferMutationBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const TransferMutationEvent.export(TransferFormat.json));
    await bloc.stream.firstWhere(
      (s) => s.status == TransferMutationStatus.inProgress,
    );
    expect(active!(), isTrue);
    bloc.add(const TransferMutationEvent.reset());
    await bloc.stream.firstWhere(
      (s) => s.status == TransferMutationStatus.idle,
    );
    expect(active!(), isFalse);
    completer.complete(true);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.status, TransferMutationStatus.idle);
  });

  test('close invalidates an in-flight export', () async {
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
    final bloc = TransferMutationBloc(repository);
    bloc.add(const TransferMutationEvent.export(TransferFormat.json));
    await bloc.stream.firstWhere(
      (s) => s.status == TransferMutationStatus.inProgress,
    );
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
    final bloc = TransferMutationBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const TransferMutationEvent.export(TransferFormat.json));
    await bloc.stream.firstWhere(
      (s) => s.status == TransferMutationStatus.inProgress,
    );
    bloc.add(const TransferMutationEvent.export(TransferFormat.sql));
    await Future<void>.delayed(Duration.zero);
    completer.complete(true);
    await bloc.stream.firstWhere(
      (s) => s.status == TransferMutationStatus.success,
    );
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
      AccountTransfer? staged = demo;
      when(() => repository.takeStagedBackup()).thenAnswer((_) {
        final backup = staged;
        staged = null;
        return backup;
      });
      when(
        () => repository.import(any(), isActive: any(named: 'isActive')),
      ).thenThrow(StateError('secret key should not reach UI'));
      final bloc = TransferMutationBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const TransferMutationEvent.confirmImport());
      final error = await bloc.stream.firstWhere(
        (s) => s.status == TransferMutationStatus.failure,
      );
      expect(error.message, isNot(contains('secret key')));
      bloc.add(const TransferMutationEvent.confirmImport());
      await bloc.stream.firstWhere(
        (s) => s.status == TransferMutationStatus.idle,
      );
      verify(
        () => repository.import(any(), isActive: any(named: 'isActive')),
      ).called(1);
    },
  );
}
