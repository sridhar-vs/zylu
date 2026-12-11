import 'package:fpdart/fpdart.dart';

import '../error/failure.dart';

/// A single business action.
///
/// Every use case takes a [Params] object and resolves to either a domain
/// [Failure] or a value of type [Result].
abstract interface class UseCase<Result, Params> {
  Future<Either<Failure, Result>> call(Params params);
}

/// Marker params for use cases that need no input.
final class NoParams {
  const NoParams();
}
