import 'package:equatable/equatable.dart';

import '../../domain/entity/user.dart';

enum AuthStatus { checking, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    required this.status,
    this.user,
    this.submitting = false,
    this.error,
  });

  const AuthState.checking() : this(status: AuthStatus.checking);

  final AuthStatus status;
  final User? user;
  final bool submitting;
  final String? error;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    bool? submitting,
    String? error,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : user ?? this.user,
      submitting: submitting ?? this.submitting,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, user, submitting, error];
}
