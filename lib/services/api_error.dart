import 'package:dio/dio.dart';

class ApiFailure implements Exception {
  const ApiFailure(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  factory ApiFailure.fromDio(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const ApiFailure('The request timed out. Please try again.');
    }
    if (error.type == DioExceptionType.connectionError) {
      return const ApiFailure(
        'Cannot reach the API. Check the server and base URL.',
      );
    }

    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map) {
      final code = data['code']?.toString();
      final message =
          data['message']?.toString() ??
          data['title']?.toString() ??
          data['detail']?.toString();
      if (message != null && message.trim().isNotEmpty) {
        return ApiFailure(message.trim(), statusCode: statusCode, code: code);
      }
      final errors = data['errors'];
      if (errors is Map) {
        final values = errors.values.expand(
          (value) => value is List ? value : [value],
        );
        final joined = values.whereType<String>().join(' ');
        if (joined.isNotEmpty) {
          return ApiFailure(joined, statusCode: statusCode);
        }
      }
    }

    if (statusCode == 401) {
      return const ApiFailure('Your session is unauthorized.', statusCode: 401);
    }
    if (statusCode == 403) {
      return const ApiFailure(
        'You do not have permission for this action.',
        statusCode: 403,
      );
    }
    if (statusCode == 404) {
      return const ApiFailure(
        'The requested resource was not found.',
        statusCode: 404,
      );
    }
    if (statusCode == 409) {
      return const ApiFailure(
        'The request conflicts with existing data.',
        statusCode: 409,
      );
    }
    if (statusCode != null && statusCode >= 500) {
      return const ApiFailure('The server encountered an error.');
    }
    return const ApiFailure('The request could not be completed.');
  }

  @override
  String toString() => message;
}
