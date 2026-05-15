// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
part of 'topics_bloc.dart';

sealed class TopicsEvent extends Equatable {
  const TopicsEvent();
  @override
  List<Object?> get props => [];
}

class TopicsSubscribed extends TopicsEvent {
  const TopicsSubscribed();
}

class _TopicsUpdated extends TopicsEvent {
  const _TopicsUpdated(this.topics);
  final List<Topic> topics;
  @override
  List<Object?> get props => [topics];
}

class _TopicsErrored extends TopicsEvent {
  const _TopicsErrored(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class TopicCreateRequested extends TopicsEvent {
  const TopicCreateRequested({
    required this.title,
    required this.body,
    required this.author,
  });
  final String title;
  final String body;
  final ForumUser author;
  @override
  List<Object?> get props => [title, body, author];
}
