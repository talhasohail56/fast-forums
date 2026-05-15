// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
part of 'topics_bloc.dart';

enum TopicsStatus { initial, loading, ready, error }

class TopicsState extends Equatable {
  const TopicsState({
    this.status = TopicsStatus.initial,
    this.topics = const [],
    this.posting = false,
    this.errorMessage,
    this.lastCreatedAt,
  });

  final TopicsStatus status;
  final List<Topic> topics;
  final bool posting;
  final String? errorMessage;
  final DateTime? lastCreatedAt;

  TopicsState copyWith({
    TopicsStatus? status,
    List<Topic>? topics,
    bool? posting,
    String? errorMessage,
    DateTime? lastCreatedAt,
    bool clearError = false,
  }) {
    return TopicsState(
      status: status ?? this.status,
      topics: topics ?? this.topics,
      posting: posting ?? this.posting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastCreatedAt: lastCreatedAt ?? this.lastCreatedAt,
    );
  }

  @override
  List<Object?> get props =>
      [status, topics, posting, errorMessage, lastCreatedAt];
}
