// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
part of 'replies_bloc.dart';

enum RepliesStatus { initial, loading, ready, error }

class RepliesState extends Equatable {
  const RepliesState({
    this.status = RepliesStatus.initial,
    this.replies = const [],
    this.posting = false,
    this.errorMessage,
  });

  final RepliesStatus status;
  final List<Reply> replies;
  final bool posting;
  final String? errorMessage;

  RepliesState copyWith({
    RepliesStatus? status,
    List<Reply>? replies,
    bool? posting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RepliesState(
      status: status ?? this.status,
      replies: replies ?? this.replies,
      posting: posting ?? this.posting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, replies, posting, errorMessage];
}
