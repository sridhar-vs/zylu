/// Domain-level error type.
///
/// Repositories translate infrastructure exceptions (HTTP, storage, parsing)
/// into a [Failure] and return it inside `Either<Failure, T>`.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The API answered, but with an error status or invalid payload.
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode, this.fields = const {}});

  final int? statusCode;

  /// Field-level validation errors keyed by API field name.
  final Map<String, String> fields;
}

/// The device could not reach the API (socket, timeout, DNS).
final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Anything we did not anticipate.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = 'Something went wrong. Please try again.',
  ]);
}
