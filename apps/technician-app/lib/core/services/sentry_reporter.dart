import 'dart:async';
import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';

class SentryReporter {
  static String? _storeUrl;
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 6),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  static bool get isEnabled => _storeUrl != null && _storeUrl!.isNotEmpty;

  static void init({String? dsn}) {
    final raw = (dsn ?? AppConfig.sentryDsn).trim();
    if (raw.isEmpty) return;
    final parsed = _parseStoreUrl(raw);
    if (parsed == null) return;
    _storeUrl = parsed;

    final previousFlutterError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      previousFlutterError?.call(details);
      unawaited(captureException(details.exception, details.stack, tag: 'flutter_error'));
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      unawaited(captureException(error, stack, tag: 'platform_dispatcher'));
      return false;
    };
  }

  static Future<void> captureException(
    Object error,
    StackTrace? stack, {
    String tag = 'handled',
  }) async {
    final url = _storeUrl;
    if (url == null || url.isEmpty) return;
    try {
      await _dio.post(
        url,
        data: {
          'timestamp': DateTime.now().toUtc().toIso8601String(),
          'platform': 'other',
          'level': 'error',
          'logger': 'uptime-technician-app',
          'environment': AppConfig.isProd ? 'production' : 'development',
          'release': 'uptime-technician-app@1.0.0',
          'tags': {'app': 'uptime-technician-app', 'mechanism': tag},
          'exception': {
            'values': [
              {
                'type': error.runtimeType.toString(),
                'value': error.toString(),
              }
            ]
          },
          'extra': {
            if (stack != null) 'stacktrace': stack.toString().split('\n').take(25).join('\n'),
          },
        },
      );
    } catch (_) {
      // Telemetry failures must never crash the mobile app
    }
  }

  static String? _parseStoreUrl(String dsn) {
    try {
      final uri = Uri.parse(dsn);
      final publicKey = uri.userInfo.split(':').first;
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      if (publicKey.isEmpty || segments.isEmpty) return null;
      final projectId = segments.last;
      final portPart = uri.hasPort ? ':${uri.port}' : '';
      return '${uri.scheme}://${uri.host}$portPart/api/$projectId/store/?sentry_key=${Uri.encodeComponent(publicKey)}&sentry_version=7';
    } catch (_) {
      return null;
    }
  }
}
