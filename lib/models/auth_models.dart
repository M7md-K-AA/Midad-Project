import 'package:equatable/equatable.dart';
import 'json_parsers.dart';
import 'user_model.dart';

/// Response payload for `POST /api/auth/login` and `POST /api/auth/register`.
/// - Login returns `{ user, token }`
/// - Register returns `{ user }` (no token)
class AuthResponseModel extends Equatable {
  final UserModel user;
  final String? token;

  const AuthResponseModel({
    required this.user,
    this.token,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;
    return AuthResponseModel(
      user: UserModel.fromJson(userMap),
      token: JsonParsers.asStringOrNull(json['token']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      if (token != null) 'token': token,
    };
  }

  @override
  List<Object?> get props => [user, token];
}

/// Request payload for `POST /api/auth/register`.
/// Matches Laravel `RegisterRequest`: `name`, `phone`, `password` (min:8), `password_confirmation`.
class RegisterRequestModel extends Equatable {
  final String name;
  final String phone;
  final String password;
  final String passwordConfirmation;

  const RegisterRequestModel({
    required this.name,
    required this.phone,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name.trim(),
      'phone': phone.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }

  @override
  List<Object?> get props => [name, phone, password, passwordConfirmation];
}

/// Request payload for `POST /api/auth/login`.
class LoginRequestModel extends Equatable {
  final String phone;
  final String password;

  const LoginRequestModel({
    required this.phone,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone.trim(),
      'password': password,
    };
  }

  @override
  List<Object?> get props => [phone, password];
}

/// Request payload for `PATCH /api/auth/change-password`.
class ChangePasswordRequestModel extends Equatable {
  final String currentPassword;
  final String password;
  final String passwordConfirmation;

  const ChangePasswordRequestModel({
    required this.currentPassword,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() {
    return {
      'current_password': currentPassword,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }

  @override
  List<Object?> get props => [currentPassword, password, passwordConfirmation];
}

/// Request payload for `POST /api/auth/forgot-password`.
class ForgotPasswordRequestModel extends Equatable {
  final String phone;

  const ForgotPasswordRequestModel({required this.phone});

  Map<String, dynamic> toJson() => {'phone': phone.trim()};

  @override
  List<Object?> get props => [phone];
}

/// Request payload for `POST /api/auth/verify-code`.
class VerifyResetCodeRequestModel extends Equatable {
  final String phone;
  final String code;

  const VerifyResetCodeRequestModel({
    required this.phone,
    required this.code,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone.trim(),
      'code': code.trim(),
    };
  }

  @override
  List<Object?> get props => [phone, code];
}

/// Response payload for `POST /api/auth/verify-code`: `{ "reset_token": "..." }`.
class VerifyResetCodeResponseModel extends Equatable {
  final String resetToken;

  const VerifyResetCodeResponseModel({required this.resetToken});

  factory VerifyResetCodeResponseModel.fromJson(Map<String, dynamic> json) {
    return VerifyResetCodeResponseModel(
      resetToken: JsonParsers.asString(json['reset_token']),
    );
  }

  Map<String, dynamic> toJson() => {'reset_token': resetToken};

  @override
  List<Object?> get props => [resetToken];
}

/// Request payload for `POST /api/auth/reset-password`.
class ResetPasswordRequestModel extends Equatable {
  final String phone;
  final String resetToken;
  final String password;
  final String passwordConfirmation;

  const ResetPasswordRequestModel({
    required this.phone,
    required this.resetToken,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone.trim(),
      'reset_token': resetToken,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }

  @override
  List<Object?> get props => [phone, resetToken, password, passwordConfirmation];
}
