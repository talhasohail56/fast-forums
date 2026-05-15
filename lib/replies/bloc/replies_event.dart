// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
part of 'replies_bloc.dart';

sealed class RepliesEvent extends Equatable {
  const RepliesEvent();
  @override
  List<Object?> get props => [];
}

class RepliesSubscribed extends RepliesEvent {
  const RepliesSubscribed();
}

class _RepliesUpdated extends RepliesEvent {
  const _RepliesUpdated(this.replies);
  final List<Reply> replies;
  @override
  List<Object?> get props => [replies];
}

class _RepliesErrored extends RepliesEvent {
  const _RepliesErrored(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class ReplyPostRequested extends RepliesEvent {
  const ReplyPostRequested({required this.body, required this.author});
  final String body;
  final ForumUser author;
  @override
  List<Object?> get props => [body, author];
}
