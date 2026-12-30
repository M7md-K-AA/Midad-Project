part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();

  @override
  List<Object?> get props => [];
}

class AuthLoading extends AuthState {
  const AuthLoading();

  @override
  List<Object?> get props => [];
}

class AuthAuthenticated extends AuthState {
  final UserModel user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();

  @override
  List<Object?> get props => [];
}

class AuthRegisterSuccess extends AuthState {
  final String message;

  const AuthRegisterSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthForgotPasswordSent extends AuthState {
  final String phone;
  final String message;

  const AuthForgotPasswordSent({required this.phone, required this.message});

  @override
  List<Object?> get props => [phone, message];
}

class AuthOtpResent extends AuthState {
  final String message;

  const AuthOtpResent(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthCodeVerified extends AuthState {
  final String phone;
  final String resetToken;
  final String message;

  const AuthCodeVerified({
    required this.phone,
    required this.resetToken,
    required this.message,
  });

  @override
  List<Object?> get props => [phone, resetToken, message];
}

class AuthPasswordResetSuccess extends AuthState {
  final String message;

  const AuthPasswordResetSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthPasswordChangedSuccess extends AuthState {
  final String message;

  const AuthPasswordChangedSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
