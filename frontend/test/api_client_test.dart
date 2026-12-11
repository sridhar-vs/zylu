import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:employee_app/core/error/failure.dart';
import 'package:employee_app/core/error/failure_mapper.dart';
import 'package:employee_app/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Map<String, dynamic> body) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

(ApiClient, Dio) _clientReturning(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final dio = Dio()..httpClientAdapter = _FakeAdapter(handler);
  return (ApiClient(baseUrl: 'http://api.test', dio: dio), dio);
}

void main() {
  group('ApiClient errors', () {
    test('sends field errors and the server message on 422', () async {
      final (client, _) = _clientReturning(
        (_) async => _json(422, {
          'error': 'Validation failed.',
          'fields': {'email': 'Email is already taken.'},
        }),
      );

      try {
        await client.post('/api/employees', body: const {});
        fail('expected an ApiException');
      } on ApiException catch (error) {
        expect(error.statusCode, 422);
        expect(error.message, 'Validation failed.');
        expect(error.fields, {'email': 'Email is already taken.'});
      }
    });

    test('calls onUnauthorized when a token request returns 401', () async {
      final (client, _) = _clientReturning(
        (_) async => _json(401, {'error': 'Invalid or expired token.'}),
      );
      var called = false;
      client.token = 'abc';
      client.onUnauthorized = () => called = true;

      await expectLater(
        client.get('/api/auth/me'),
        throwsA(isA<ApiException>()),
      );

      expect(called, isTrue);
    });

    test('uses a friendly fallback for a non-JSON 500', () async {
      final (client, _) = _clientReturning(
        (_) async => ResponseBody.fromString('boom', 500),
      );

      try {
        await client.get('/api/stats');
        fail('expected an ApiException');
      } on ApiException catch (error) {
        expect(error.statusCode, 500);
        expect(error.message, 'The server had a problem. Please try again.');
      }
    });

    test('maps a connection failure to a network ApiException', () async {
      final (client, _) = _clientReturning(
        (options) async => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      );

      try {
        await client.get('/api/employees');
        fail('expected an ApiException');
      } on ApiException catch (error) {
        expect(error.statusCode, isNull);
        expect(error.kind, ApiErrorKind.network);
        expect(error.message, contains('Cannot reach the server'));
      }
    });

    test('maps a timeout to a timeout ApiException', () async {
      final (client, _) = _clientReturning(
        (options) async => throw DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
        ),
      );

      try {
        await client.get('/api/employees');
        fail('expected an ApiException');
      } on ApiException catch (error) {
        expect(error.kind, ApiErrorKind.timeout);
        expect(error.message, contains('took too long'));
      }
    });

    test('returns decoded JSON on success', () async {
      final (client, _) = _clientReturning(
        (_) async => _json(200, {
          'data': [
            {'id': 1},
          ],
        }),
      );

      final json = await client.get('/api/employees');

      expect(json['data'], hasLength(1));
    });
  });

  group('Failure mapping', () {
    test('network exceptions become NetworkFailure', () {
      final failure = mapException(
        ApiException('offline', kind: ApiErrorKind.network),
      );

      expect(failure, isA<NetworkFailure>());
      expect(failure.message, 'offline');
    });

    test('server exceptions keep status and field errors', () {
      final failure = mapException(
        ApiException(
          'Validation failed.',
          statusCode: 422,
          fields: {'email': 'Taken.'},
        ),
      );

      expect(failure, isA<ServerFailure>());
      final server = failure as ServerFailure;
      expect(server.statusCode, 422);
      expect(server.fields, {'email': 'Taken.'});
    });

    test('unknown exceptions become UnexpectedFailure', () {
      expect(mapException(StateError('boom')), isA<UnexpectedFailure>());
    });
  });
}
