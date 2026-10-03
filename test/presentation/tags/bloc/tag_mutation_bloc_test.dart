import 'dart:async';

import 'package:auth_app/data/repositories/tag_repository.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_event.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements TagRepository {}

void main() {
  late _Repository repository;
  setUp(() => repository = _Repository());
  blocTest<TagMutationBloc, TagMutationState>(
    'creates a tag through the tag repository',
    setUp: () =>
        when(() => repository.createTag('Work'))
            .thenAnswer((_) async => 'Work'),
    build: () => TagMutationBloc(repository),
    act: (bloc) => bloc.add(const TagMutationEvent.create('Work')),
    expect: () => [
      const TagMutationState(status: TagMutationStatus.inProgress),
      const TagMutationState(
        status: TagMutationStatus.success,
        createdTag: 'Work',
      ),
    ],
  );
  blocTest<TagMutationBloc, TagMutationState>(
    'assigns account tags separately from credential mutations',
    setUp: () =>
        when(() => repository.assignTags('id', ['Work']))
            .thenAnswer((_) async {}),
    build: () => TagMutationBloc(repository),
    act: (bloc) => bloc.add(
      const TagMutationEvent.assign(accountId: 'id', tags: ['Work']),
    ),
    expect: () => [
      const TagMutationState(status: TagMutationStatus.inProgress),
      const TagMutationState(
        status: TagMutationStatus.success,
        accountId: 'id',
      ),
    ],
    verify: (_) =>
        verify(() => repository.assignTags('id', ['Work'])).called(1),
  );
  blocTest<TagMutationBloc, TagMutationState>(
    'failed creation emits a safe failure state',
    setUp: () =>
        when(() => repository.createTag('Work'))
            .thenThrow(StateError('locked')),
    build: () => TagMutationBloc(repository),
    act: (bloc) => bloc.add(const TagMutationEvent.create('Work')),
    expect: () => [
      const TagMutationState(status: TagMutationStatus.inProgress),
      const TagMutationState(status: TagMutationStatus.failure),
    ],
  );
  test(
    'reset suppresses the completion of an earlier session operation',
    () async {
      final pending = Completer<String>();
      when(() => repository.createTag('Work'))
          .thenAnswer((_) => pending.future);
      final bloc = TagMutationBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const TagMutationEvent.create('Work'));
      await bloc.stream.firstWhere(
        (s) => s.status == TagMutationStatus.inProgress,
      );
      bloc.add(const TagMutationEvent.reset());
      await bloc.stream.firstWhere(
        (s) => s.status == TagMutationStatus.initial,
      );
      pending.complete('Work');
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, const TagMutationState());
    },
  );
}
