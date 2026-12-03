import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/models/tech_models.dart';
import '../network/dio_client.dart';

class TechAuthApiException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;

  const TechAuthApiException(this.message, {this.code, this.statusCode});

  @override
  String toString() => message;
}

class TechAuthSessionPayload {
  final String accessToken;
  final String refreshToken;
  final TechnicianProfile profile;
  final bool isNewUser;

  const TechAuthSessionPayload({
    required this.accessToken,
    required this.refreshToken,
    required this.profile,
    required this.isNewUser,
  });
}

abstract class TechAuthApi {
  Future<String> sendOtp({
    required String phone,
    String purpose = 'LOGIN',
  });

  Future<TechAuthSessionPayload> verifyOtp({
    required String phone,
    required String otp,
    String industryPreference = 'INDUSTRIAL',
  });

  Future<TechAuthSessionPayload> signup({
    required String phone,
    required String otp,
    required String fullName,
    String? email,
    required String industryPreference,
    String? selectedSpecialty,
  });

  Future<TechAuthSessionPayload> refreshToken(
    String refreshToken, {
    String fallbackPhone = '',
    String fallbackIndustry = 'INDUSTRIAL',
  });

  Future<void> logout(String? refreshToken);
}

class LiveTechAuthApi implements TechAuthApi {
  final Dio _dio;

  LiveTechAuthApi(this._dio);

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
      throw const TechAuthApiException(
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
      throw TechAuthApiException(_extractMessage(body, 'Failed to send OTP.'));
    } on DioException catch (e) {
      throw _mapDioError(e, 'Unable to reach UPTIME server to send OTP.');
    }
  }

  @override
  Future<TechAuthSessionPayload> verifyOtp({
    required String phone,
    required String otp,
    String industryPreference = 'INDUSTRIAL',
  }) async {
    final normalized = normalizePhone(phone);
    final cleanOtp = otp.replaceAll(RegExp(r'[^0-9]'), '');
    if (!isValidIndianMobile(normalized)) {
      throw const TechAuthApiException('Enter a valid 10-digit Indian mobile number.');
    }
    if (cleanOtp.length != 6) {
      throw const TechAuthApiException('Enter the exact 6-digit OTP sent to your mobile.');
    }
    try {
      final res = await _dio.post(
        '/auth/verify-otp',
        data: {
          'phone': normalized,
          'otp': cleanOtp,
          'purpose': 'LOGIN',
          'userType': 'TECHNICIAN',
        },
      );
      return _parseAuthResponse(res.data, normalized, industryPreference);
    } on DioException catch (e) {
      throw _mapDioError(e, 'OTP verification failed. Please check the code and try again.');
    }
  }

  @override
  Future<TechAuthSessionPayload> signup({
    required String phone,
    required String otp,
    required String fullName,
    String? email,
    required String industryPreference,
    String? selectedSpecialty,
  }) async {
    final normalized = normalizePhone(phone);
    final cleanOtp = otp.replaceAll(RegExp(r'[^0-9]'), '');
    if (fullName.trim().length < 2) {
      throw const TechAuthApiException('Enter your full name to register as a specialist.');
    }
    if (!isValidIndianMobile(normalized)) {
      throw const TechAuthApiException('Enter a valid 10-digit Indian mobile number.');
    }
    if (cleanOtp.length != 6) {
      throw const TechAuthApiException('Enter the exact 6-digit OTP sent to your mobile.');
    }
    try {
      final specialty = selectedSpecialty?.trim();
      final res = await _dio.post(
        '/auth/signup',
        data: {
          'phone': normalized,
          'otp': cleanOtp,
          'fullName': fullName.trim(),
          if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
          'userType': 'TECHNICIAN',
          'industryPreference': industryPreference,
        },
        options: Options(extra: const {'skipAuthRefresh': true}),
      );
      final session = _parseAuthResponse(
        res.data,
        normalized,
        industryPreference,
        selectedSpecialty: specialty,
      );

      // Persist chosen A-Z specialty to Technician skills table when provided
      if (specialty != null && specialty.isNotEmpty) {
        try {
          await _dio.post(
            '/technicians/me/skills',
            data: {
              'industry': industryPreference.toUpperCase() == 'AUTOMOBILE'
                  ? 'AUTOMOTIVE'
                  : industryPreference.toUpperCase(),
              'category': specialty,
              'skillName': specialty,
              'proficiency': 'INTERMEDIATE',
            },
            options: Options(
              headers: {'Authorization': 'Bearer ${session.accessToken}'},
              extra: const {'skipAuthRefresh': true},
            ),
          );
        } catch (_) {
          // Non-blocking: local profile still records selected specialty for KYC follow-up
        }
      }
      return session;
    } on DioException catch (e) {
      throw _mapDioError(e, 'Specialist registration failed. Verify your OTP and try again.');
    }
  }

  @override
  Future<TechAuthSessionPayload> refreshToken(
    String refreshToken, {
    String fallbackPhone = '',
    String fallbackIndustry = 'INDUSTRIAL',
  }) async {
    if (refreshToken.trim().isEmpty) {
      throw const TechAuthApiException('Missing refresh token.');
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
      // Always allow local sign-out
    }
  }

  TechAuthSessionPayload _parseAuthResponse(
    dynamic body,
    String fallbackPhone,
    String fallbackIndustry, {
    String? selectedSpecialty,
  }) {
    if (body is! Map<String, dynamic> || body['success'] != true) {
      throw TechAuthApiException(_extractMessage(body, 'Authentication failed.'));
    }
    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const TechAuthApiException('Unexpected authentication response from server.');
    }
    final accessToken = data['accessToken']?.toString() ?? '';
    final refreshToken = data['refreshToken']?.toString() ?? '';
    if (accessToken.isEmpty) {
      throw const TechAuthApiException('Server did not return a valid session token.');
    }
    final userMap = data['user'] as Map<String, dynamic>? ?? const {};
    final fullName = userMap['fullName']?.toString().isNotEmpty == true
        ? userMap['fullName'].toString()
        : 'UPTIME Specialist';
    final industry = userMap['industryPreference']?.toString() ?? fallbackIndustry;
    final phone = userMap['phone']?.toString() ?? fallbackPhone;
    final id = (userMap['id'] as num?)?.toInt() ?? 201;

    final isNewUser = data['newUser'] == true || data['isNewUser'] == true;
    final profile = TechnicianProfile(
      id: id,
      fullName: fullName,
      phone: phone,
      industryType: industry,
      verificationLevel: (userMap['verificationLevel'] as num?)?.toInt() ?? (isNewUser ? 0 : 2),
      isProvisional: userMap['isProvisional'] == true,
      provisionalCompletedJobs: (userMap['provisionalCompletedJobs'] as num?)?.toInt() ?? 0,
      verificationStatus: userMap['verificationStatus']?.toString() ?? (isNewUser ? 'PENDING' : 'VERIFIED'),
      isOnline: !isNewUser,
      isAvailable: !isNewUser,
      isFatigueRestricted: userMap['isFatigueRestricted'] == true,
      fatigueScore: (userMap['fatigueScore'] as num?)?.toInt() ?? (isNewUser ? 0 : 28),
      consecutiveJobsCount: (userMap['consecutiveJobsCount'] as num?)?.toInt() ?? 0,
      hoursWorkedToday: (userMap['hoursWorkedToday'] as num?)?.toDouble() ?? 0.0,
      ratingAvg: (userMap['ratingAvg'] as num?)?.toDouble() ?? (isNewUser ? 5.0 : 4.9),
      jobsCompleted: (userMap['jobsCompleted'] as num?)?.toInt() ?? 0,
      todayEarningsInr: (userMap['todayEarningsInr'] as num?)?.toInt() ?? 0,
      weeklyEarningsInr: (userMap['weeklyEarningsInr'] as num?)?.toInt() ?? 0,
      walletBalanceInr: (userMap['walletBalanceInr'] as num?)?.toInt() ?? 0,
      upiId: userMap['upiId']?.toString() ?? '',
      aadhaarLast4: userMap['aadhaarLast4']?.toString() ?? '',
      livenessVerified: userMap['livenessVerified'] == true,
      upiPennyDropVerified: userMap['upiPennyDropVerified'] == true,
      selectedTradeCode: (selectedSpecialty != null && selectedSpecialty.isNotEmpty)
          ? selectedSpecialty
          : (industry == 'AUTOMOBILE'
              ? 'AUTO_EV_HV'
              : (industry == 'ELECTRONICS' ? 'ELEC_HVAC_FGAS' : 'CNC_SPINDLE_TECH')),
      selectedTrack: 'LICENSED_TRACK_A',
      mcqPassed: !isNewUser,
      videoProofUploaded: !isNewUser,
      referenceVerified: !isNewUser,
    );

    return TechAuthSessionPayload(
      accessToken: accessToken,
      refreshToken: refreshToken,
      profile: profile,
      isNewUser: isNewUser,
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

  TechAuthApiException _mapDioError(DioException e, String fallback) {
    final data = e.response?.data;
    final status = e.response?.statusCode;
    if (data is Map<String, dynamic>) {
      final err = data['error'];
      if (err is Map<String, dynamic>) {
        final msg = err['message']?.toString();
        final code = err['code']?.toString();
        if (msg != null && msg.isNotEmpty) {
          return TechAuthApiException(msg, code: code, statusCode: status);
        }
      }
      final msg = data['message']?.toString();
      if (msg != null && msg.isNotEmpty) {
        return TechAuthApiException(msg, statusCode: status);
      }
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const TechAuthApiException(
        'Server is waking up or slow to respond. Please tap again in a few seconds.',
        code: 'TIMEOUT',
      );
    }
    if (e.type == DioExceptionType.connectionError) {
      return const TechAuthApiException(
        'No internet connection or UPTIME backend unreachable.',
        code: 'NETWORK_ERROR',
      );
    }
    return TechAuthApiException(fallback, statusCode: status);
  }
}

final techAuthApiProvider = Provider<TechAuthApi>((ref) {
  return LiveTechAuthApi(ref.watch(techDioClientProvider));
});
