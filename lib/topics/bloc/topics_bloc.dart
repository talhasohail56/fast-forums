// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forums_repository/forums_repository.dart';

part 'topics_event.dart';
part 'topics_state.dart';

class TopicsBloc extends Bloc<TopicsEvent, TopicsState> {
  TopicsBloc({required ForumsDbRepository repository})
      : _repo = repository,
        super(const TopicsState()) {
    on<TopicsSubscribed>(_onSubscribed);
    on<_TopicsUpdated>(_onUpdated);
    on<_TopicsErrored>(_onErrored);
    on<TopicCreateRequested>(_onCreate);
  }

  final ForumsDbRepository _repo;
  StreamSubscription<List<Topic>>? _sub;

  Future<void> _onSubscribed(
    TopicsSubscribed event,
    Emitter<TopicsState> emit,
  ) async {
    emit(state.copyWith(status: TopicsStatus.loading));
    await _sub?.cancel();
    _sub = _repo.watchTopics().listen(
          (topics) => add(_TopicsUpdated(topics)),
          onError: (Object e) => add(_TopicsErrored(e.toString())),
        );
  }

  void _onUpdated(_TopicsUpdated event, Emitter<TopicsState> emit) {
    emit(
      state.copyWith(
        status: TopicsStatus.ready,
        topics: event.topics,
        clearError: true,
      ),
    );
  }

  void _onErrored(_TopicsErrored event, Emitter<TopicsState> emit) {
    emit(
      state.copyWith(
        status: TopicsStatus.error,
        errorMessage: event.message,
      ),
    );
  }

  Future<void> _onCreate(
    TopicCreateRequested event,
    Emitter<TopicsState> emit,
  ) async {
    emit(state.copyWith(posting: true, clearError: true));
    try {
      await _repo.createTopic(
        title: event.title,
        body: event.body,
        author: event.author,
      );
      emit(state.copyWith(posting: false, lastCreatedAt: DateTime.now()));
    } on ForumsDbFailure catch (e) {
      emit(state.copyWith(posting: false, errorMessage: e.message));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
