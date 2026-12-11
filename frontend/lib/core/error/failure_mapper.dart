import '../network/api_client.dart';
import 'failure.dart';

/// Converts infrastructure exceptions into domain failures.
Failure mapException(Object error) {
  if (error is ApiException) {
    final statusCode = error.statusCode;
    if (statusCode == null) {
      return NetworkFailure(error.message);
    }
    return ServerFailure(
      error.message,
      statusCode: statusCode,
      fields: error.fields,
    );
  }
  return const UnexpectedFailure();
}
