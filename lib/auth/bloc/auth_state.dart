// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user = ForumUser.empty,
    this.busy = false,
    this.errorMessage,
  });

  final AuthStatus status;
  final ForumUser user;
  final bool busy;
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    ForumUser? user,
    bool? busy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      busy: busy ?? this.busy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, user, busy, errorMessage];
}
