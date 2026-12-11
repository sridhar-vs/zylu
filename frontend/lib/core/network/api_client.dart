import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/api_config.dart';

/// Where an [ApiException] came from. Views use this to pick a friendlier
/// message or show the offline page.
enum ApiErrorKind { network, timeout, server, cancelled, unknown }

/// Infrastructure exception thrown by [ApiClient].
///
/// Data sources let this bubble up; repositories catch it and translate it
/// into a domain `Failure` with [mapException].
class ApiException implements Exception {
  ApiException(
    this.message, {
    this.statusCode,
    this.fields = const {},
    this.kind = ApiErrorKind.server,
  });

  final String message;
  final int? statusCode;
  final Map<String, String> fields;
  final ApiErrorKind kind;

  bool get isNetwork =>
      kind == ApiErrorKind.network || kind == ApiErrorKind.timeout;

  @override
  String toString() => message;
}

/// Thin Dio transport shared by all remote data sources.
class ApiClient {
  ApiClient({String? baseUrl, Dio? dio})
    : baseUrl = baseUrl ?? ApiConfig.baseUrl,
      _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = this.baseUrl
      ..connectTimeout = const Duration(seconds: 10)
      ..sendTimeout = const Duration(seconds: 20)
      ..receiveTimeout = const Duration(seconds: 20)
      ..responseType = ResponseType.json
      ..headers['Accept'] = 'application/json'
      ..validateStatus = (_) => true;
  }

  final String baseUrl;
  final Dio _dio;

  String? _token;
  void Function()? onUnauthorized;

  String? get token => _token;

  set token(String? value) {
    _token = value;
    if (value == null || value.isEmpty) {
      _dio.options.headers.remove('Authorization');
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $value';
    }
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _request(() => _dio.get(path, queryParameters: _cleanQuery(query)));

  Future<dynamic> post(String path, {Object? body}) =>
      _request(() => _dio.post(path, data: body));

  Future<dynamic> put(String path, {Object? body}) =>
      _request(() => _dio.put(path, data: body));

  Future<dynamic> delete(String path) => _request(() => _dio.delete(path));

  Future<dynamic> uploadPhoto(
    int employeeId,
    List<int> bytes,
    String filename,
  ) {
    final form = FormData.fromMap({
      'photo': MultipartFile.fromBytes(bytes, filename: filename),
    });
    return _request(
      () => _dio.post('/api/employees/$employeeId/photo', data: form),
    );
  }

  Future<dynamic> _request(Future<Response<dynamic>> Function() send) async {
    try {
      return _decode(await send());
    } on DioException catch (error) {
      throw _fromDio(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Something went wrong while talking to the server.',
        kind: ApiErrorKind.unknown,
      );
    }
  }

  ApiException _fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ApiException(
          'The server took too long to respond. Check your connection and try again.',
          kind: ApiErrorKind.timeout,
        );
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return ApiException(
          'Cannot reach the server. Check your network connection and make sure the API is running.',
          kind: ApiErrorKind.network,
        );
      case DioExceptionType.badCertificate:
        return ApiException(
          'The secure connection to the server could not be verified.',
          kind: ApiErrorKind.network,
        );
      case DioExceptionType.cancel:
        return ApiException(
          'The request was cancelled.',
          kind: ApiErrorKind.cancelled,
        );
      case DioExceptionType.badResponse:
        final response = error.response;
        if (response != null) return _decode(response);
        return ApiException(
          'The server returned an unexpected response.',
          statusCode: error.response?.statusCode,
        );
    }
  }

  dynamic _decode(Response<dynamic> response) {
    dynamic json = response.data;
    if (json is String && json.trim().isNotEmpty) {
      try {
        json = jsonDecode(json);
      } catch (_) {
        // A non-JSON response is handled as a generic failure below.
      }
    }

    final status = response.statusCode;
    if (status != null && status >= 200 && status < 300) {
      return json;
    }

    final message = json is Map && json['error'] is String
        ? json['error'] as String
        : _fallbackMessage(status);

    final fields = <String, String>{};
    if (json is Map && json['fields'] is Map) {
      (json['fields'] as Map).forEach((key, value) {
        fields['$key'] = '$value';
      });
    }

    if (status == 401 && _token != null) {
      onUnauthorized?.call();
    }

    throw ApiException(
      message,
      statusCode: status,
      fields: fields,
      kind: ApiErrorKind.server,
    );
  }

  String _fallbackMessage(int? status) {
    if (status == null) return 'The server returned an unexpected response.';
    if (status == 401) return 'Your session has expired. Please sign in again.';
    if (status == 403) return 'You do not have permission to do that.';
    if (status == 404) return 'The requested record was not found.';
    if (status == 422) return 'Please check the highlighted fields.';
    if (status >= 500) return 'The server had a problem. Please try again.';
    return 'Request failed ($status).';
  }

  Map<String, dynamic>? _cleanQuery(Map<String, dynamic>? query) {
    if (query == null) return null;

    final cleaned = <String, dynamic>{};
    query.forEach((key, value) {
      if (value == null) return;
      final text = value.toString();
      if (text.isEmpty) return;
      cleaned[key] = value;
    });
    return cleaned.isEmpty ? null : cleaned;
  }
}
