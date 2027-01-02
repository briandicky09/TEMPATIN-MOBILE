import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tempatin_mobile/core/config/env.dart';
import 'package:tempatin_mobile/core/network/auth_interceptor.dart';
import 'package:tempatin_mobile/core/storage/secure_storage.dart';

class _FakeSecureStorage implements SecureStorageService {
  _FakeSecureStorage({this.token});

  String? token;
  bool cleared = false;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String value) async {
    token = value;
  }

  @override
  Future<void> clearToken() async {
    token = null;
    cleared = true;
  }
}

class _CapturingErrorHandler extends ErrorInterceptorHandler {
  bool nextCalled = false;

  @override
  void next(DioException err) {
    nextCalled = true;
  }
}

void main() {
  group('AppEnv.isAllowedBaseUrl', () {
    test('allows https in both dev and prod', () {
      expect(
        AppEnv.isAllowedBaseUrl('https://api.tempatin.id/api/v1', isProd: true),
        isTrue,
      );
      expect(
        AppEnv.isAllowedBaseUrl('https://api.tempatin.id/api/v1', isProd: false),
        isTrue,
      );
    });

    test('allows loopback http only in non-prod', () {
      expect(
        AppEnv.isAllowedBaseUrl('http://127.0.0.1:8000/api/v1', isProd: false),
        isTrue,
      );
      expect(
        AppEnv.isAllowedBaseUrl('http://localhost:8000/api/v1', isProd: false),
        isTrue,
      );
      expect(
        AppEnv.isAllowedBaseUrl('http://10.0.2.2:8000/api/v1', isProd: false),
        isTrue,
      );
      expect(
        AppEnv.isAllowedBaseUrl('http://127.0.0.1:8000/api/v1', isProd: true),
        isFalse,
      );
      expect(
        AppEnv.isAllowedBaseUrl('http://example.com/api/v1', isProd: false),
        isFalse,
      );
    });

    test('rejects malformed and empty URLs', () {
      expect(AppEnv.isAllowedBaseUrl('', isProd: true), isFalse);
      expect(AppEnv.isAllowedBaseUrl('ftp://api.tempatin.id', isProd: false), isFalse);
      expect(AppEnv.isAllowedBaseUrl('not-a-url', isProd: false), isFalse);
    });
  });

  group('AuthInterceptor', () {
    test('clears token and triggers callback on authenticated 401', () async {
      final storage = _FakeSecureStorage(token: 'valid-token');
      var unauthorizedCalls = 0;
      final interceptor = AuthInterceptor(
        storage: storage,
        onUnauthorized: () => unauthorizedCalls++,
      );

      final options = RequestOptions(
        path: '/bookings',
        headers: {'Authorization': 'Bearer valid-token'},
      );
      final err = DioException(
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 401),
      );
      final handler = _CapturingErrorHandler();

      await interceptor.onError(err, handler);

      expect(storage.cleared, isTrue);
      expect(unauthorizedCalls, 1);
      expect(handler.nextCalled, isTrue);
    });

    test('does not clear token or logout on 401 from /auth/login or unauthenticated request', () async {
      final storage = _FakeSecureStorage(token: 'existing-token');
      var unauthorizedCalls = 0;
      final interceptor = AuthInterceptor(
        storage: storage,
        onUnauthorized: () => unauthorizedCalls++,
      );

      final loginOptions = RequestOptions(
        path: '/auth/login',
        headers: {'Authorization': 'Bearer existing-token'},
      );
      await interceptor.onError(
        DioException(
          requestOptions: loginOptions,
          response: Response(requestOptions: loginOptions, statusCode: 401),
        ),
        _CapturingErrorHandler(),
      );

      final publicOptions = RequestOptions(path: '/kos');
      await interceptor.onError(
        DioException(
          requestOptions: publicOptions,
          response: Response(requestOptions: publicOptions, statusCode: 401),
        ),
        _CapturingErrorHandler(),
      );

      expect(storage.cleared, isFalse);
      expect(unauthorizedCalls, 0);
    });
  });
}
