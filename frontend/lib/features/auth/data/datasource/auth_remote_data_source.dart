import '../../../../core/network/api_client.dart';
import '../model/auth_session_model.dart';
import '../model/user_model.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._api);

  final ApiClient _api;

  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) async {
    final json = await _api.post(
      '/api/auth/login',
      body: {'email': email, 'password': password},
    );
    return AuthSessionModel.fromJson(json as Map<String, dynamic>);
  }

  Future<UserModel> currentUser() async {
    final json = await _api.get('/api/auth/me');
    return UserModel.fromJson(json['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _api.post('/api/auth/logout');
  }
}
