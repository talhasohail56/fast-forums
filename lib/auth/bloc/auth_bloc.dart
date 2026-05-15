// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forums_repository/forums_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState()) {
    on<AuthSubscriptionRequested>(_onSubscriptionRequested);
    on<_AuthUserChanged>(_onUserChanged);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthSignOutRequested>(_onSignOut);
  }

  final AuthRepository _authRepository;
  StreamSubscription<ForumUser>? _userSub;

  Future<void> _onSubscriptionRequested(
    AuthSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _userSub?.cancel();
    _userSub = _authRepository.user.listen((u) => add(_AuthUserChanged(u)));
  }

  void _onUserChanged(_AuthUserChanged event, Emitter<AuthState> emit) {
    emit(
      state.copyWith(
        status: event.user.isNotEmpty
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated,
        user: event.user,
        busy: false,
        clearError: true,
      ),
    );
  }

  Future<void> _onSignIn(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(busy: true, clearError: true));
    try {
      await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );
    } on AuthFailure catch (e) {
      emit(state.copyWith(busy: false, errorMessage: e.message));
    }
  }

  Future<void> _onSignUp(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(busy: true, clearError: true));
    try {
      await _authRepository.signUp(
        email: event.email,
        password: event.password,
        displayName: event.displayName,
      );
    } on AuthFailure catch (e) {
      emit(state.copyWith(busy: false, errorMessage: e.message));
    }
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.signOut();
  }

  @override
  Future<void> close() {
    _userSub?.cancel();
    return super.close();
  }
}
