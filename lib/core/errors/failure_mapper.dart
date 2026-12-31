import 'dart:async';
import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';

import 'app_exception.dart';

/// Maps SDK, platform, and parsing errors into user-facing [AppException]s.
abstract final class FailureMapper {
  static AppException map(Object error) {
    if (error is AppException) return error;

    if (error is TimeoutException) {
      return AppException(
        kind: AppFailureKind.timeout,
        title: 'Analysis timed out',
        message:
            'The AI service took longer than 30 seconds to respond. Your photo is still saved — tap Retry to try again.',
        technicalDetails: error.message,
      );
    }

    if (error is SocketException || error is HandshakeException) {
      return AppException(
        kind: AppFailureKind.offline,
        title: 'You are offline',
        message:
            'Connect to Wi-Fi or mobile data to run AI scans. Your photo is still saved.',
        technicalDetails: error.toString(),
      );
    }

    if (error is QuotaExceeded) {
      return AppException(
        kind: AppFailureKind.rateLimited,
        title: 'Too many requests',
        message:
            'The AI service is temporarily rate-limited. Wait a moment and tap Retry using the same photo.',
        technicalDetails: error.message,
      );
    }

    if (error is ServiceApiNotEnabled) {
      return AppException(
        kind: AppFailureKind.serviceNotEnabled,
        title: 'AI service not enabled',
        message:
            'Firebase AI Logic is not enabled for this project yet. Enable it in Firebase Console and try again.',
        technicalDetails: error.message,
      );
    }

    if (error is InvalidApiKey) {
      return AppException(
        kind: AppFailureKind.appCheckFailed,
        title: 'Service authorization failed',
        message:
            'The app could not authorize with Firebase AI. Verify your app configuration and App Check setup.',
        technicalDetails: error.message,
      );
    }

    if (error is FirebaseAISdkException || error is FormatException) {
      return AppException(
        kind: AppFailureKind.invalidResponse,
        title: 'Could not read AI response',
        message:
            'The AI returned an incomplete or invalid answer. Your photo is still saved — tap Retry to scan it again.',
        technicalDetails: error.toString(),
      );
    }

    if (error is FirebaseAIException) {
      final lower = error.message.toLowerCase();
      if (_looksRateLimited(lower)) {
        return AppException(
          kind: AppFailureKind.rateLimited,
          title: 'Too many requests',
          message:
              'The AI service is temporarily rate-limited. Wait a moment and tap Retry using the same photo.',
          technicalDetails: error.message,
        );
      }
      if (_looksAppCheckOrPermission(lower)) {
        return AppException(
          kind: AppFailureKind.appCheckFailed,
          title: 'App verification required',
          message:
              'Firebase App Check rejected this request. In debug builds, register the debug token in Firebase Console.',
          technicalDetails: error.message,
        );
      }
      if (_looksTimeout(lower)) {
        return AppException(
          kind: AppFailureKind.timeout,
          title: 'Analysis timed out',
          message:
              'The AI service took too long to respond. Your photo is still saved — tap Retry to try again.',
          technicalDetails: error.message,
        );
      }
      if (_looksOffline(lower)) {
        return AppException(
          kind: AppFailureKind.offline,
          title: 'You are offline',
          message:
              'Connect to Wi-Fi or mobile data to run AI scans. Your photo is still saved.',
          technicalDetails: error.message,
        );
      }
      return AppException(
        kind: AppFailureKind.unknown,
        title: 'Scan failed',
        message:
            'Something went wrong while analyzing this photo. Your photo is still saved — tap Retry to try again.',
        technicalDetails: error.message,
      );
    }

    final text = error.toString().toLowerCase();
    if (_looksOffline(text)) {
      return AppException(
        kind: AppFailureKind.offline,
        title: 'You are offline',
        message:
            'Connect to Wi-Fi or mobile data to run AI scans. Your photo is still saved.',
        technicalDetails: error.toString(),
      );
    }
    if (_looksTimeout(text)) {
      return AppException(
        kind: AppFailureKind.timeout,
        title: 'Analysis timed out',
        message:
            'The AI service took too long to respond. Your photo is still saved — tap Retry to try again.',
        technicalDetails: error.toString(),
      );
    }
    if (_looksRateLimited(text)) {
      return AppException(
        kind: AppFailureKind.rateLimited,
        title: 'Too many requests',
        message:
            'The AI service is temporarily rate-limited. Wait a moment and tap Retry using the same photo.',
        technicalDetails: error.toString(),
      );
    }

    return AppException(
      kind: AppFailureKind.unknown,
      title: 'Scan failed',
      message:
          'Something went wrong while analyzing this photo. Your photo is still saved — tap Retry to try again.',
      technicalDetails: error.toString(),
    );
  }

  static bool _looksRateLimited(String text) =>
      text.contains('429') ||
      text.contains('resource_exhausted') ||
      text.contains('rate limit') ||
      text.contains('quota');

  static bool _looksAppCheckOrPermission(String text) =>
      text.contains('app check') ||
      text.contains('appcheck') ||
      text.contains('403') ||
      text.contains('permission_denied') ||
      text.contains('unauthenticated');

  static bool _looksTimeout(String text) =>
      text.contains('deadline_exceeded') || text.contains('timed out');

  static bool _looksOffline(String text) =>
      text.contains('socketexception') ||
      text.contains('failed host lookup') ||
      text.contains('network is unreachable') ||
      text.contains('connection refused') ||
      text.contains('no address associated with hostname') ||
      text.contains('clientexception');
}
