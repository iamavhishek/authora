import 'dart:async';

import 'package:auth_app/data/repositories/account_transfer_repository.dart';
import 'package:auth_app/data/services/account_transfer_codec.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_bloc.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_event.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_state.dart';
import 'package:auth_app/presentation/transfer/bloc/query/transfer_query_bloc.dart';
import 'package:auth_app/presentation/transfer/bloc/query/transfer_query_event.dart';
import 'package:auth_app/presentation/transfer/bloc/query/transfer_query_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements AccountTransferRepository {}

/// Faithful in-memory staging, mirroring the real repository so the
/// query/mutation handoff can be tested with a mock.
void _wireStaging(_Repository repository) {
  AccountTransfer? staged;
  when(
    () => repository.stageBackup(any()),
  ).thenAnswer((i) => staged = i.positionalArguments[0] as AccountTransfer?);
  when(() => repository.takeStagedBackup()).thenAnswer((_) {
    final backup = staged;
    staged = null;
    return backup;
  });
  when(() => repository.clearStagedBackup()).thenAnswer((_) => staged = null);
}

void main() {
  final demo = const AccountTransferCodec().demo();
  setUpAll(() {
    registerFallbackValue(TransferFormat.json);
    registerFallbackValue(demo);
    registerFallbackValue(() => true);
  });

  test('preview exposes summaries only and never imports', () async {
    final repository = _Repository();
    _wireStaging(repository);
    when(
      () => repository.preview(isActive: any(named: 'isActive')),
    ).thenAnswer((_) async => demo);
    when(
      () => repository.import(any(), isActive: any(named: 'isActive')),
    ).thenAnswer((_) async => (added: 1, skipped: 0));
    final bloc = TransferQueryBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const TransferQueryEvent.preview());
    final preview = await bloc.stream.firstWhere(
      (s) => s.status == TransferQueryStatus.loaded,
    );
    expect(preview.preview.single.issuer, 'Example service');
    expect(preview.toString(), isNot(contains(demo.accounts.single.secret)));
    verifyNever(
      () => repository.import(any(), isActive: any(named: 'isActive')),
    );
  });

  test('clear discards the staged draft so confirmation is a no-op', () async {
    final repository = _Repository();
    _wireStaging(repository);
    when(
      () => repository.preview(isActive: any(named: 'isActive')),
    ).thenAnswer((_) async => demo);
    final query = TransferQueryBloc(repository);
    addTearDown(query.close);
    final mutation = TransferMutationBloc(repository);
    addTearDown(mutation.close);
    query.add(const TransferQueryEvent.preview());
    await query.stream.firstWhere(
      (s) => s.status == TransferQueryStatus.loaded,
    );
    query.add(const TransferQueryEvent.clear());
    await query.stream.firstWhere(
      (s) => s.status == TransferQueryStatus.initial,
    );
    mutation.add(const TransferMutationEvent.confirmImport());
    await mutation.stream.firstWhere(
      (s) => s.status == TransferMutationStatus.idle,
    );
    verifyNever(
      () => repository.import(any(), isActive: any(named: 'isActive')),
    );
  });

  test('close invalidates an in-flight preview', () async {
    final repository = _Repository();
    _wireStaging(repository);
    final completer = Completer<AccountTransfer?>();
    bool Function()? active;
    when(
      () => repository.preview(isActive: any(named: 'isActive')),
    ).thenAnswer((invocation) {
      active = invocation.namedArguments[#isActive] as bool Function();
      return completer.future;
    });
    final bloc = TransferQueryBloc(repository);
    bloc.add(const TransferQueryEvent.preview());
    await bloc.stream.firstWhere(
      (s) => s.status == TransferQueryStatus.loading,
    );
    final closing = bloc.close();
    expect(active!(), isFalse);
    completer.complete(null);
    await closing;
  });
}
