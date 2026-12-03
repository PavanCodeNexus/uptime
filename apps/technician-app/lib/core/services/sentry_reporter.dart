import 'dart:async';
import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';

class SentryReporter {
  static String? _storeUrl;
  static String? _publicKey;
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 6),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  static bool get isEnabled => _storeUrl != null && _storeUrl!.isNotEmpty;

  static String _scrubPii(String input) {
    return input
        .replaceAll(RegExp(r'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+'), '[JWT_REDACTED]')
        .replaceAll(RegExp(r'\b(?:\+?91[\s-]?)?[6-9]\d{9}\b'), '[PHONE_REDACTED]')
        .replaceAll(RegExp(r'\b\d{4}[\s-]?\d{4}[\s-]?\d{4}\b'), '[AADHAAR_REDACTED]');
  }

  static void init({String? dsn}) {
    final raw = (dsn ?? AppConfig.sentryDsn).trim();
    if (raw.isEmpty) return;
    final parsed = _parseDsn(raw);
    if (parsed == null) return;
    _storeUrl = parsed.$1;
    _publicKey = parsed.$2;

    final previousFlutterError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      previousFlutterError?.call(details);
      unawaited(captureException(details.exception, details.stack, tag: 'flutter_error'));
    };

    final previousPlatformError = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      unawaited(captureException(error, stack, tag: 'platform_dispatcher'));
      return previousPlatformError?.call(error, stack) ?? false;
    };
  }

  static Future<void> captureException(
    Object error,
    StackTrace? stack, {
    String tag = 'handled',
  }) async {
    final url = _storeUrl;
    final key = _publicKey;
    if (url == null || url.isEmpty || key == null || key.isEmpty) return;
    final env = AppConfig.isProd ? 'production' : (AppConfig.isStaging ? 'staging' : 'development');
    try {
      await _dio.post(
        url,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'X-Sentry-Auth': 'Sentry sentry_version=7, sentry_key=$key, sentry_client=uptime-technician-app/1.0.0',
          },
        ),
        data: {
          'timestamp': DateTime.now().toUtc().toIso8601String(),
          'platform': 'other',
          'level': 'error',
          'logger': 'uptime-technician-app',
          'environment': env,
          'release': 'uptime-technician-app@1.0.0',
          'tags': {'app': 'uptime-technician-app', 'mechanism': tag},
          'exception': {
            'values': [
              {
                'type': error.runtimeType.toString(),
                'value': _scrubPii(error.toString()),
              }
            ]
          },
          'extra': {
            if (stack != null) 'stacktrace': _scrubPii(stack.toString().split('\n').take(25).join('\n')),
          },
        },
      );
    } catch (_) {
      // Telemetry failures must never crash the mobile app
    }
  }

  static (String, String)? _parseDsn(String dsn) {
    try {
      final uri = Uri.parse(dsn);
      if (uri.scheme != 'https') return null;
      final publicKey = uri.userInfo.split(':').first;
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      if (publicKey.isEmpty || segments.isEmpty) return null;
      final projectId = segments.last;
      final portPart = uri.hasPort ? ':${uri.port}' : '';
      return ('https://${uri.host}$portPart/api/$projectId/store/', publicKey);
    } catch (_) {
      return null;
    }
  }
}
