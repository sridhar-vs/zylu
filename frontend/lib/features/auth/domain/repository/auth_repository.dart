import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entity/user.dart';

abstract interface class AuthRepository {
  /// Restores a cached session, returning `null` when there is no valid one.
  Future<Either<Failure, User?>> restoreSession();

  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  });

  /// Best-effort server logout; the local session is always cleared.
  Future<Either<Failure, Unit>> logout();

  /// Drops the token locally, e.g. after the API returned 401.
  Future<Either<Failure, Unit>> clearSession();
}
