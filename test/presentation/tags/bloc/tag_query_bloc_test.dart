import 'dart:async';

import 'package:auth_app/data/repositories/tag_repository.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements TagRepository {}

void main() {
  late _Repository repository;
  setUp(() => repository = _Repository());
  blocTest<TagQueryBloc, TagQueryState>(
    'loads and sorts tags without mutating repository results',
    setUp: () =>
        when(repository.loadTags)
            .thenAnswer((_) async => const ['Work', 'Personal']),
    build: () => TagQueryBloc(repository),
    act: (bloc) => bloc.add(const TagQueryEvent.load()),
    expect: () => [
      const TagQueryState(status: TagQueryStatus.loading),
      const TagQueryState(
        status: TagQueryStatus.loaded,
        tags: ['Personal', 'Work'],
      ),
    ],
  );

  blocTest<TagQueryBloc, TagQueryState>(
    'reports load failure and supports retry',
    build: () {
      when(repository.loadTags).thenThrow(StateError('locked'));
      return TagQueryBloc(repository);
    },
    act: (bloc) async {
      bloc.add(const TagQueryEvent.load());
      await bloc.stream.firstWhere((s) => s.status == TagQueryStatus.error);
      when(repository.loadTags).thenAnswer((_) async => ['Work']);
      bloc.add(const TagQueryEvent.refresh());
    },
    expect: () => [
      const TagQueryState(status: TagQueryStatus.loading),
      const TagQueryState(status: TagQueryStatus.error),
      const TagQueryState(status: TagQueryStatus.loading),
      const TagQueryState(status: TagQueryStatus.loaded, tags: ['Work']),
    ],
  );

  test(
    'clear invalidates a pending load so tags cannot return after lock',
    () async {
      final pending = Completer<List<String>>();
      when(repository.loadTags).thenAnswer((_) => pending.future);
      final bloc = TagQueryBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const TagQueryEvent.load());
      await bloc.stream.firstWhere((s) => s.status == TagQueryStatus.loading);
      bloc.add(const TagQueryEvent.clear());
      await bloc.stream.firstWhere((s) => s.status == TagQueryStatus.initial);
      pending.complete(['Private']);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, const TagQueryState());
    },
  );
}
