import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';

class TokenMemoryStore {
  String? accessToken;
  String? refreshToken;
  Future<bool> Function()? onRefreshTokens;
  void Function()? onAuthExpired;

  static bool isJwtExpired(String? token, {Duration skew = const Duration(seconds: 30)}) {
    if (token == null || token.isEmpty) return true;
    final parts = token.split('.');
    if (parts.length != 3) {
      // Non-JWT opaque/test tokens are not locally treated as expired
      return false;
    }
    try {
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (payload is! Map<String, dynamic>) return false;
      final exp = payload['exp'];
      if (exp is! num) return false;
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true);
      return DateTime.now().toUtc().isAfter(expiry.subtract(skew));
    } catch (_) {
      return false;
    }
  }
}

final tokenStoreProvider = Provider<TokenMemoryStore>((ref) => TokenMemoryStore());

final dioClientProvider = Provider<Dio>((ref) {
  final tokenStore = ref.watch(tokenStoreProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiUrl,
      connectTimeout: const Duration(seconds: 45),
      receiveTimeout: const Duration(seconds: 45),
      sendTimeout: const Duration(seconds: 30),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  Future<bool>? refreshInFlight;

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = tokenStore.accessToken;
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (err, handler) async {
        final status = err.response?.statusCode;
        final opts = err.requestOptions;
        final skipRefresh = opts.extra['skipAuthRefresh'] == true ||
            opts.extra['_retriedAfterRefresh'] == true ||
            opts.path.contains('/auth/refresh-token') ||
            opts.path.contains('/auth/verify-otp') ||
            opts.path.contains('/auth/signup') ||
            opts.path.contains('/auth/logout');

        if (status == 401 &&
            !skipRefresh &&
            tokenStore.refreshToken != null &&
            tokenStore.refreshToken!.isNotEmpty &&
            tokenStore.onRefreshTokens != null) {
          try {
            refreshInFlight ??= tokenStore.onRefreshTokens!();
            final refreshed = await refreshInFlight!;
            refreshInFlight = null;
            if (refreshed && tokenStore.accessToken != null && tokenStore.accessToken!.isNotEmpty) {
              opts.headers['Authorization'] = 'Bearer ${tokenStore.accessToken}';
              opts.extra['_retriedAfterRefresh'] = true;
              final retryRes = await dio.fetch<dynamic>(opts);
              handler.resolve(retryRes);
              return;
            }
          } catch (_) {
            refreshInFlight = null;
          }
          tokenStore.onAuthExpired?.call();
        }
        handler.next(err);
      },
    ),
  );

  return dio;
});
