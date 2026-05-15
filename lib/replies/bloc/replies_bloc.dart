// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forums_repository/forums_repository.dart';

part 'replies_event.dart';
part 'replies_state.dart';

class RepliesBloc extends Bloc<RepliesEvent, RepliesState> {
  RepliesBloc({
    required ForumsDbRepository repository,
    required String topicId,
  })  : _repo = repository,
        _topicId = topicId,
        super(const RepliesState()) {
    on<RepliesSubscribed>(_onSubscribed);
    on<_RepliesUpdated>(_onUpdated);
    on<_RepliesErrored>(_onErrored);
    on<ReplyPostRequested>(_onPost);
  }

  final ForumsDbRepository _repo;
  final String _topicId;
  StreamSubscription<List<Reply>>? _sub;

  Future<void> _onSubscribed(
    RepliesSubscribed event,
    Emitter<RepliesState> emit,
  ) async {
    emit(state.copyWith(status: RepliesStatus.loading));
    await _sub?.cancel();
    _sub = _repo.watchReplies(_topicId).listen(
          (replies) => add(_RepliesUpdated(replies)),
          onError: (Object e) => add(_RepliesErrored(e.toString())),
        );
  }

  void _onUpdated(_RepliesUpdated event, Emitter<RepliesState> emit) {
    emit(
      state.copyWith(
        status: RepliesStatus.ready,
        replies: event.replies,
        clearError: true,
      ),
    );
  }

  void _onErrored(_RepliesErrored event, Emitter<RepliesState> emit) {
    emit(state.copyWith(
      status: RepliesStatus.error,
      errorMessage: event.message,
    ));
  }

  Future<void> _onPost(
    ReplyPostRequested event,
    Emitter<RepliesState> emit,
  ) async {
    emit(state.copyWith(posting: true, clearError: true));
    try {
      await _repo.addReply(
        topicId: _topicId,
        body: event.body,
        author: event.author,
      );
      emit(state.copyWith(posting: false));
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
