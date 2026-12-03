import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/models/owner_models.dart';
import '../network/dio_client.dart';

class AuthApiException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;

  const AuthApiException(this.message, {this.code, this.statusCode});

  @override
  String toString() => message;
}

class AuthSessionPayload {
  final String accessToken;
  final String refreshToken;
  final OwnerUser user;
  final bool isNewUser;

  const AuthSessionPayload({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    required this.isNewUser,
  });
}

abstract class OwnerAuthApi {
  Future<String> sendOtp({
    required String phone,
    String purpose = 'LOGIN',
  });

  Future<AuthSessionPayload> verifyOtp({
    required String phone,
    required String otp,
    required String industryPreference,
  });

  Future<AuthSessionPayload> signup({
    required String phone,
    required String otp,
    required String fullName,
    String? email,
    required String industryPreference,
  });

  Future<AuthSessionPayload> refreshToken(
    String refreshToken, {
    String fallbackPhone = '',
    String fallbackIndustry = 'INDUSTRIAL',
  });

  Future<void> logout(String? refreshToken);
}

class LiveOwnerAuthApi implements OwnerAuthApi {
  final Dio _dio;

  LiveOwnerAuthApi(this._dio);

  static String normalizePhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      return digits.substring(2);
    }
    return digits;
  }

  static bool isValidIndianMobile(String raw) {
    return RegExp(r'^[6-9]\d{9}$').hasMatch(normalizePhone(raw));
  }

  @override
  Future<String> sendOtp({
    required String phone,
    String purpose = 'LOGIN',
  }) async {
    final normalized = normalizePhone(phone);
    if (!isValidIndianMobile(normalized)) {
      throw const AuthApiException(
        'Enter a valid 10-digit Indian mobile number (starts with 6-9).',
        code: 'VALIDATION_ERROR',
      );
    }
    try {
      final res = await _dio.post(
        '/auth/send-otp',
        data: {'phone': normalized, 'purpose': purpose},
      );
      final body = res.data;
      if (body is Map<String, dynamic> && body['success'] == true) {
        return body['message']?.toString() ?? 'OTP sent successfully';
      }
      throw AuthApiException(_extractMessage(body, 'Failed to send OTP.'));
    } on DioException catch (e) {
      throw _mapDioError(e, 'Unable to reach UPTIME server to send OTP.');
    }
  }

  @override
  Future<AuthSessionPayload> verifyOtp({
    required String phone,
    required String otp,
    required String industryPreference,
  }) async {
    final normalized = normalizePhone(phone);
    final cleanOtp = otp.replaceAll(RegExp(r'[^0-9]'), '');
    if (!isValidIndianMobile(normalized)) {
      throw const AuthApiException('Enter a valid 10-digit Indian mobile number.');
    }
    if (cleanOtp.length != 6) {
      throw const AuthApiException('Enter the exact 6-digit OTP sent to your mobile.');
    }
    try {
      final res = await _dio.post(
        '/auth/verify-otp',
        data: {
          'phone': normalized,
          'otp': cleanOtp,
          'purpose': 'LOGIN',
          'userType': 'OWNER',
        },
      );
      return _parseAuthResponse(res.data, normalized, industryPreference);
    } on DioException catch (e) {
      throw _mapDioError(e, 'OTP verification failed. Please check the code and try again.');
    }
  }

  @override
  Future<AuthSessionPayload> signup({
    required String phone,
    required String otp,
    required String fullName,
    String? email,
    required String industryPreference,
  }) async {
    final normalized = normalizePhone(phone);
    final cleanOtp = otp.replaceAll(RegExp(r'[^0-9]'), '');
    if (fullName.trim().length < 2) {
      throw const AuthApiException('Enter your full name or company name.');
    }
    if (!isValidIndianMobile(normalized)) {
      throw const AuthApiException('Enter a valid 10-digit Indian mobile number.');
    }
    if (cleanOtp.length != 6) {
      throw const AuthApiException('Enter the exact 6-digit OTP sent to your mobile.');
    }
    try {
      final res = await _dio.post(
        '/auth/signup',
        data: {
          'phone': normalized,
          'otp': cleanOtp,
          'fullName': fullName.trim(),
          if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
          'userType': 'OWNER',
          'industryPreference': industryPreference,
        },
      );
      return _parseAuthResponse(res.data, normalized, industryPreference);
    } on DioException catch (e) {
      throw _mapDioError(e, 'Registration failed. Verify your OTP and try again.');
    }
  }

  @override
  Future<AuthSessionPayload> refreshToken(
    String refreshToken, {
    String fallbackPhone = '',
    String fallbackIndustry = 'INDUSTRIAL',
  }) async {
    if (refreshToken.trim().isEmpty) {
      throw const AuthApiException('Missing refresh token.');
    }
    try {
      final res = await _dio.post(
        '/auth/refresh-token',
        data: {'refreshToken': refreshToken.trim()},
        options: Options(extra: const {'skipAuthRefresh': true}),
      );
      return _parseAuthResponse(res.data, fallbackPhone, fallbackIndustry);
    } on DioException catch (e) {
      throw _mapDioError(e, 'Session expired. Please sign in again.');
    }
  }

  @override
  Future<void> logout(String? refreshToken) async {
    try {
      await _dio.post(
        '/auth/logout',
        data: refreshToken != null && refreshToken.isNotEmpty
            ? {'refreshToken': refreshToken}
            : null,
        options: Options(extra: const {'skipAuthRefresh': true}),
      );
    } catch (_) {
      // Clear local session regardless of network availability
    }
  }

  AuthSessionPayload _parseAuthResponse(
    dynamic body,
    String fallbackPhone,
    String fallbackIndustry,
  ) {
    if (body is! Map<String, dynamic> || body['success'] != true) {
      throw AuthApiException(_extractMessage(body, 'Authentication failed.'));
    }
    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const AuthApiException('Unexpected authentication response from server.');
    }
    final accessToken = data['accessToken']?.toString() ?? '';
    final refreshToken = data['refreshToken']?.toString() ?? '';
    if (accessToken.isEmpty) {
      throw const AuthApiException('Server did not return a valid session token.');
    }
    final userMap = data['user'] as Map<String, dynamic>? ?? const {};
    final user = OwnerUser(
      id: (userMap['id'] as num?)?.toInt() ?? 0,
      fullName: userMap['fullName']?.toString().isNotEmpty == true
          ? userMap['fullName'].toString()
          : 'UPTIME Owner',
      phone: userMap['phone']?.toString() ?? fallbackPhone,
      email: userMap['email']?.toString() ?? '',
      industryPreference:
          userMap['industryPreference']?.toString() ?? fallbackIndustry,
      city: 'Bengaluru, KA',
      referralCode: userMap['referralCode']?.toString() ?? '',
    );
    return AuthSessionPayload(
      accessToken: accessToken,
      refreshToken: refreshToken,
      user: user,
      isNewUser: data['newUser'] == true || data['isNewUser'] == true,
    );
  }

  String _extractMessage(dynamic body, String fallback) {
    if (body is Map<String, dynamic>) {
      final err = body['error'];
      if (err is Map<String, dynamic> && err['message'] != null) {
        return err['message'].toString();
      }
      if (body['message'] != null) {
        return body['message'].toString();
      }
    }
    return fallback;
  }

  AuthApiException _mapDioError(DioException e, String fallback) {
    final data = e.response?.data;
    final status = e.response?.statusCode;
    if (data is Map<String, dynamic>) {
      final err = data['error'];
      if (err is Map<String, dynamic>) {
        final msg = err['message']?.toString();
        final code = err['code']?.toString();
        if (msg != null && msg.isNotEmpty) {
          return AuthApiException(msg, code: code, statusCode: status);
        }
      }
      final msg = data['message']?.toString();
      if (msg != null && msg.isNotEmpty) {
        return AuthApiException(msg, statusCode: status);
      }
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const AuthApiException(
        'Server is waking up or slow to respond. Please tap again in a few seconds.',
        code: 'TIMEOUT',
      );
    }
    if (e.type == DioExceptionType.connectionError) {
      return const AuthApiException(
        'No internet connection or UPTIME backend unreachable.',
        code: 'NETWORK_ERROR',
      );
    }
    return AuthApiException(fallback, statusCode: status);
  }
}

final ownerAuthApiProvider = Provider<OwnerAuthApi>((ref) {
  return LiveOwnerAuthApi(ref.watch(dioClientProvider));
});
