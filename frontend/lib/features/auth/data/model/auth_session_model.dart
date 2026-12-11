import 'user_model.dart';

/// Payload returned by `POST /api/auth/login`.
class AuthSessionModel {
  const AuthSessionModel({required this.token, required this.user});

  final String token;
  final UserModel user;

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) =>
      AuthSessionModel(
        token: json['token'] as String,
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      );
}
