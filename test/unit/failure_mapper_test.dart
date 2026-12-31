import 'dart:async';
import 'dart:io';

import 'package:echoclass/core/errors/app_exception.dart';
import 'package:echoclass/core/errors/failure_mapper.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FailureMapper', () {
    test('maps TimeoutException to timeout', () {
      final mapped = FailureMapper.map(TimeoutException('exceeded 30s'));
      expect(mapped.kind, AppFailureKind.timeout);
      expect(mapped.canRetrySamePhoto, isTrue);
    });

    test('maps SocketException to offline', () {
      final mapped = FailureMapper.map(const SocketException('No route'));
      expect(mapped.kind, AppFailureKind.offline);
      expect(mapped.canRetrySamePhoto, isTrue);
    });

    test('maps QuotaExceeded and 429 errors to rateLimited', () {
      expect(
        FailureMapper.map(QuotaExceeded('Quota exceeded')).kind,
        AppFailureKind.rateLimited,
      );
      expect(
        FailureMapper.map(ServerException('HTTP 429 RESOURCE_EXHAUSTED')).kind,
        AppFailureKind.rateLimited,
      );
    });

    test('maps ServiceApiNotEnabled and App Check 403', () {
      expect(
        FailureMapper.map(ServiceApiNotEnabled('projects/demo')).kind,
        AppFailureKind.serviceNotEnabled,
      );
      expect(
        FailureMapper.map(ServerException('App Check token rejected (403)'))
            .kind,
        AppFailureKind.appCheckFailed,
      );
    });

    test('maps FormatException and FirebaseAISdkException to invalidResponse',
        () {
      expect(
        FailureMapper.map(const FormatException('bad json')).kind,
        AppFailureKind.invalidResponse,
      );
      expect(
        FailureMapper.map(FirebaseAISdkException('unexpected format')).kind,
        AppFailureKind.invalidResponse,
      );
    });

    test('passes AppException through unchanged', () {
      const original = AppException(
        kind: AppFailureKind.unrecognisedObject,
        title: 'Nope',
        message: 'Try again',
      );
      expect(FailureMapper.map(original), same(original));
    });
  });
}
