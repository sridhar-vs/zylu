import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entity/user.dart';
import '../../domain/repository/auth_repository.dart';
import '../datasource/auth_local_data_source.dart';
import '../datasource/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._remote, this._local);

  final ApiClient _api;
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<Either<Failure, User?>> restoreSession() async {
    final token = _local.readToken();
    if (token == null) return const Right(null);

    _api.token = token;
    try {
      final user = await _remote.currentUser();
      return Right(user);
    } catch (error) {
      _api.token = null;
      await _local.clear();
      return Left(mapException(error));
    }
  }

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _remote.login(email: email, password: password);
      _api.token = session.token;
      await _local.saveToken(session.token);
      return Right(session.user);
    } catch (error) {
      return Left(mapException(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _remote.logout();
    } catch (_) {
      // Local sign-out must succeed even if the API call fails.
    }
    return clearSession();
  }

  @override
  Future<Either<Failure, Unit>> clearSession() async {
    _api.token = null;
    await _local.clear();
    return const Right(unit);
  }
}
