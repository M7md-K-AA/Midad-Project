part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
}

class CheckAuthStatusEvent extends AuthEvent {
  const CheckAuthStatusEvent();

  @override
  List<Object?> get props => [];
}

class LoginRequested extends AuthEvent {
  final String phone;
  final String password;

  const LoginRequested({required this.phone, required this.password});

  @override
  List<Object?> get props => [phone, password];
}

class RegisterRequested extends AuthEvent {
  final String name;
  final String phone;
  final String password;
  final String passwordConfirmation;

  const RegisterRequested({
    required this.name,
    required this.phone,
    required this.password,
    required this.passwordConfirmation,
  });

  @override
  List<Object?> get props => [name, phone, password, passwordConfirmation];
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();

  @override
  List<Object?> get props => [];
}

class ForgotPasswordRequested extends AuthEvent {
  final String phone;
  final bool isResend;

  const ForgotPasswordRequested({required this.phone, this.isResend = false});

  @override
  List<Object?> get props => [phone, isResend];
}

class VerifyResetCodeRequested extends AuthEvent {
  final String phone;
  final String code;

  const VerifyResetCodeRequested({required this.phone, required this.code});

  @override
  List<Object?> get props => [phone, code];
}

class ResetPasswordRequested extends AuthEvent {
  final String phone;
  final String resetToken;
  final String password;
  final String passwordConfirmation;

  const ResetPasswordRequested({
    required this.phone,
    required this.resetToken,
    required this.password,
    required this.passwordConfirmation,
  });

  @override
  List<Object?> get props => [
    phone,
    resetToken,
    password,
    passwordConfirmation,
  ];
}

class ChangePasswordRequested extends AuthEvent {
  final String currentPassword;
  final String password;
  final String passwordConfirmation;

  const ChangePasswordRequested({
    required this.currentPassword,
    required this.password,
    required this.passwordConfirmation,
  });

  @override
  List<Object?> get props => [currentPassword, password, passwordConfirmation];
}
