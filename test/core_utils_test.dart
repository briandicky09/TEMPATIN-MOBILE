import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempatin_mobile/core/errors/app_exception.dart';
import 'package:tempatin_mobile/core/errors/error_mapper.dart';
import 'package:tempatin_mobile/core/utils/json_converters.dart';
import 'package:tempatin_mobile/core/utils/status_mapper.dart';
import 'package:tempatin_mobile/core/utils/validators.dart';
import 'package:tempatin_mobile/core/widgets/status_badge.dart';

void main() {
  group('AppValidators', () {
    test('requiredField trims whitespace', () {
      expect(AppValidators.requiredField(null), isNotNull);
      expect(AppValidators.requiredField('   '), isNotNull);
      expect(AppValidators.requiredField('Kosan A', label: 'Nama'), isNull);
    });

    test('email validates basic format', () {
      expect(AppValidators.email(''), isNotNull);
      expect(AppValidators.email('not-an-email'), isNotNull);
      expect(AppValidators.email('user@example.com'), isNull);
    });

    test('password enforces minLength', () {
      expect(AppValidators.password(''), isNotNull);
      expect(AppValidators.password('1234567'), isNotNull);
      expect(AppValidators.password('12345678'), isNull);
      expect(AppValidators.password('1234', minLength: 4), isNull);
    });

    test('phone rejects separator-only and too-short numbers', () {
      expect(AppValidators.phone(''), isNotNull);
      expect(AppValidators.phone('---------'), isNotNull);
      expect(AppValidators.phone('+() - () -'), isNotNull);
      expect(AppValidators.phone('08123456'), isNotNull);
      expect(AppValidators.phone('+62 812-3456-7890'), isNull);
      expect(AppValidators.phone('081234567890'), isNull);
    });
  });

  group('StatusMapper', () {
    test('maps domain statuses case-insensitively with expected tones', () {
      expect(StatusMapper.booking('PENDING').$2, StatusTone.warning);
      expect(StatusMapper.booking('confirmed').$2, StatusTone.success);
      expect(StatusMapper.booking('unknown'), ('unknown', StatusTone.neutral));
      expect(StatusMapper.invoice('paid').$2, StatusTone.success);
      expect(StatusMapper.invoice('expired').$2, StatusTone.danger);
      expect(StatusMapper.survey('approved').$2, StatusTone.info);
      expect(StatusMapper.maintenance('resolved').$2, StatusTone.success);
      expect(StatusMapper.room('available').$2, StatusTone.success);
      expect(StatusMapper.room('occupied').$2, StatusTone.danger);
    });
  });

  group('json_converters', () {
    test('parses numeric values, decimal strings, and invalid inputs safely', () {
      expect(doubleFromJson(12), 12.0);
      expect(doubleFromJson('12.5'), 12.5);
      expect(doubleFromJson('bad'), 0.0);
      expect(doubleFromJson(null), 0.0);

      expect(nullableDoubleFromJson(null), isNull);
      expect(nullableDoubleFromJson('3.25'), 3.25);
      expect(nullableDoubleFromJson('bad'), isNull);

      expect(intFromJson(42), 42);
      expect(intFromJson(42.9), 42);
      expect(intFromJson('42'), 42);
      expect(intFromJson('bad'), 0);
    });
  });

  group('ErrorMapper', () {
    RequestOptions opts() => RequestOptions(path: '/api/test');

    test('maps timeouts and network errors', () {
      expect(
        ErrorMapper.fromDio(
          DioException(requestOptions: opts(), type: DioExceptionType.connectionTimeout),
        ),
        isA<TimeoutException>(),
      );
      expect(
        ErrorMapper.fromDio(
          DioException(requestOptions: opts(), type: DioExceptionType.connectionError),
        ),
        isA<NetworkException>(),
      );
    });

    test('maps HTTP 401, 403, 404, 422 field errors, and 500', () {
      final r401 = Response<dynamic>(requestOptions: opts(), statusCode: 401);
      expect(
        ErrorMapper.fromDio(DioException.badResponse(statusCode: 401, requestOptions: opts(), response: r401)),
        isA<UnauthorizedException>(),
      );

      final r403 = Response<dynamic>(requestOptions: opts(), statusCode: 403);
      expect(
        ErrorMapper.fromDio(DioException.badResponse(statusCode: 403, requestOptions: opts(), response: r403)),
        isA<ForbiddenException>(),
      );

      final r404 = Response<dynamic>(requestOptions: opts(), statusCode: 404);
      expect(
        ErrorMapper.fromDio(DioException.badResponse(statusCode: 404, requestOptions: opts(), response: r404)),
        isA<NotFoundException>(),
      );

      final r422 = Response<dynamic>(
        requestOptions: opts(),
        statusCode: 422,
        data: {
          'message': 'Validation failed',
          'errors': {
            'email': ['Email sudah digunakan.'],
          },
        },
      );
      final mapped422 = ErrorMapper.fromDio(
        DioException.badResponse(statusCode: 422, requestOptions: opts(), response: r422),
      );
      expect(mapped422, isA<ValidationException>());
      expect((mapped422 as ValidationException).fieldErrors['email'], ['Email sudah digunakan.']);

      final r500 = Response<dynamic>(requestOptions: opts(), statusCode: 500);
      expect(
        ErrorMapper.fromDio(DioException.badResponse(statusCode: 500, requestOptions: opts(), response: r500)),
        isA<ServerException>(),
      );
    });
  });
}
