import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempatin_mobile/core/errors/app_exception.dart';
import 'package:tempatin_mobile/core/errors/error_mapper.dart';

DioException _dioError(
  DioExceptionType type, {
  int? statusCode,
  dynamic data,
}) {
  final options = RequestOptions(path: '/api/v1/test');
  return DioException(
    requestOptions: options,
    type: type,
    response: statusCode == null
        ? null
        : Response<dynamic>(
            requestOptions: options,
            statusCode: statusCode,
            data: data,
          ),
  );
}

void main() {
  group('ErrorMapper.fromDio', () {
    test('maps timeout errors to TimeoutException', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.transformTimeout,
      ]) {
        expect(ErrorMapper.fromDio(_dioError(type)), isA<TimeoutException>());
      }
    });

    test('maps connection, certificate, and unknown errors to NetworkException',
        () {
      for (final type in [
        DioExceptionType.connectionError,
        DioExceptionType.badCertificate,
        DioExceptionType.unknown,
      ]) {
        expect(ErrorMapper.fromDio(_dioError(type)), isA<NetworkException>());
      }
    });

    test('maps cancel error to UnknownAppException', () {
      final ex = ErrorMapper.fromDio(_dioError(DioExceptionType.cancel));
      expect(ex, isA<UnknownAppException>());
      expect(ex.message, 'Permintaan dibatalkan.');
    });

    test('maps 401, 403, and 404 responses preserving server message', () {
      final e401 = ErrorMapper.fromDio(_dioError(
        DioExceptionType.badResponse,
        statusCode: 401,
        data: {'message': 'Token kedaluwarsa.'},
      ));
      expect(e401, isA<UnauthorizedException>());
      expect(e401.statusCode, 401);
      expect(e401.message, 'Token kedaluwarsa.');

      final e403 = ErrorMapper.fromDio(_dioError(
        DioExceptionType.badResponse,
        statusCode: 403,
      ));
      expect(e403, isA<ForbiddenException>());
      expect(e403.statusCode, 403);

      final e404 = ErrorMapper.fromDio(_dioError(
        DioExceptionType.badResponse,
        statusCode: 404,
      ));
      expect(e404, isA<NotFoundException>());
      expect(e404.statusCode, 404);
    });

    test('maps 422 response with list field errors and ignores non-list entries',
        () {
      final ex = ErrorMapper.fromDio(_dioError(
        DioExceptionType.badResponse,
        statusCode: 422,
        data: {
          'message': 'Data tidak valid.',
          'errors': {
            'email': ['Email sudah digunakan.', 'Format salah.'],
            'ignored': 'bukan list',
          },
        },
      ));
      expect(ex, isA<ValidationException>());
      final v = ex as ValidationException;
      expect(v.statusCode, 422);
      expect(v.message, 'Data tidak valid.');
      expect(v.firstErrorFor('email'), 'Email sudah digunakan.');
      expect(v.firstErrorFor('ignored'), isNull);
      expect(v.firstErrorFor('missing'), isNull);
    });

    test('maps other HTTP status codes to ServerException', () {
      final ex = ErrorMapper.fromDio(_dioError(
        DioExceptionType.badResponse,
        statusCode: 503,
        data: 'Service Unavailable',
      ));
      expect(ex, isA<ServerException>());
      expect(ex.statusCode, 503);
      expect(ex.toString(), ex.message);
    });
  });
}
