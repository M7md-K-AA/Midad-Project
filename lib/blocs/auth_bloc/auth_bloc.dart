import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/services/auth_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;

  AuthBloc(this._authService) : super(const AuthInitial()) {
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<ForgotPasswordRequested>(_onForgotPasswordRequested);
    on<VerifyResetCodeRequested>(_onVerifyResetCodeRequested);
    on<ResetPasswordRequested>(_onResetPasswordRequested);
    on<ChangePasswordRequested>(_onChangePasswordRequested);
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final loggedIn = await _authService.isLoggedIn();
      final user = _authService.getCachedUser();
      if (loggedIn && user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (error) {
      emit(_failure(error));
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final response = await _authService.login(
        LoginRequestModel(phone: event.phone, password: event.password),
      );
      final user = response.data?.user;
      if (user == null) {
        throw const FormatException('Login response has no user');
      }
      emit(AuthAuthenticated(user));
    } catch (error) {
      emit(_failure(error));
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final response = await _authService.register(
        RegisterRequestModel(
          name: event.name,
          phone: event.phone,
          password: event.password,
          passwordConfirmation: event.passwordConfirmation,
        ),
      );
      emit(AuthRegisterSuccess(response.message));
    } catch (error) {
      emit(_failure(error));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authService.logout();
    } catch (error) {
      emit(_failure(error));
    } finally {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onForgotPasswordRequested(
    ForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final message = await _authService.forgotPassword(
        ForgotPasswordRequestModel(phone: event.phone),
      );
      if (event.isResend) {
        emit(AuthOtpResent(message));
      } else {
        emit(AuthForgotPasswordSent(phone: event.phone, message: message));
      }
    } catch (error) {
      emit(_failure(error));
    }
  }

  Future<void> _onVerifyResetCodeRequested(
    VerifyResetCodeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final response = await _authService.verifyCode(
        VerifyResetCodeRequestModel(phone: event.phone, code: event.code),
      );
      final resetToken = response.data?.resetToken ?? '';
      if (resetToken.isEmpty) {
        throw const FormatException('Verification response has no reset token');
      }
      emit(
        AuthCodeVerified(
          phone: event.phone,
          resetToken: resetToken,
          message: response.message,
        ),
      );
    } catch (error) {
      emit(_failure(error));
    }
  }

  Future<void> _onResetPasswordRequested(
    ResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final message = await _authService.resetPassword(
        ResetPasswordRequestModel(
          phone: event.phone,
          resetToken: event.resetToken,
          password: event.password,
          passwordConfirmation: event.passwordConfirmation,
        ),
      );
      emit(AuthPasswordResetSuccess(message));
    } catch (error) {
      emit(_failure(error));
    }
  }

  Future<void> _onChangePasswordRequested(
    ChangePasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final message = await _authService.changePassword(
        ChangePasswordRequestModel(
          currentPassword: event.currentPassword,
          password: event.password,
          passwordConfirmation: event.passwordConfirmation,
        ),
      );
      emit(AuthPasswordChangedSuccess(message));
    } catch (error) {
      emit(_failure(error));
    }
  }

  AuthError _failure(Object error) => AuthError(
    error is ApiException ? error.message : AppStrings.somethingWentWrong.tr(),
  );
}
