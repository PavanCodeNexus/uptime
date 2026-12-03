import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/models/owner_models.dart';
import '../config/app_config.dart';
import '../network/dio_client.dart';

class PaymentFlowException implements Exception {
  final String message;

  const PaymentFlowException(this.message);

  @override
  String toString() => message;
}

class VerifiedPaymentResult {
  final String orderId;
  final String paymentId;
  final String status;
  final String checkoutMode;
  final double amountInr;

  const VerifiedPaymentResult({
    required this.orderId,
    required this.paymentId,
    required this.status,
    required this.checkoutMode,
    required this.amountInr,
  });
}

abstract class OwnerPaymentService {
  Future<VerifiedPaymentResult> payWithRazorpay({
    required double amountInr,
    required String description,
    required String purpose,
    required OwnerUser user,
    int? jobId,
  });
}

const _kPendingOwnerRzpKey = 'uptime_owner_pending_rzp_verify';
const _kPendingRzpTtlMs = 30 * 60 * 1000;

class LiveOwnerPaymentService implements OwnerPaymentService {
  final Dio _dio;

  LiveOwnerPaymentService(this._dio);

  Future<Map<String, dynamic>?> _readPendingProof({
    required double amountInr,
    required String purpose,
    int? jobId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kPendingOwnerRzpKey);
      if (raw == null || raw.isEmpty) return null;
      final parsed = jsonDecode(raw);
      if (parsed is! Map<String, dynamic>) {
        await prefs.remove(_kPendingOwnerRzpKey);
        return null;
      }
      final createdAtMs = (parsed['createdAtMs'] as num?)?.toInt() ?? 0;
      if (DateTime.now().millisecondsSinceEpoch - createdAtMs > _kPendingRzpTtlMs) {
        await prefs.remove(_kPendingOwnerRzpKey);
        return null;
      }
      final savedOrderId = parsed['orderId']?.toString() ?? '';
      final savedPaymentId = parsed['paymentId']?.toString() ?? '';
      final savedSig = parsed['signature']?.toString() ?? '';
      final savedAmount = (parsed['amountInr'] as num?)?.toDouble() ?? -1;
      final savedPurpose = parsed['purpose']?.toString() ?? '';
      final savedJobId = (parsed['jobId'] as num?)?.toInt();
      if (savedOrderId.isEmpty || savedPaymentId.isEmpty || savedSig.isEmpty) {
        await prefs.remove(_kPendingOwnerRzpKey);
        return null;
      }
      if (savedPurpose == purpose &&
          (savedAmount - amountInr).abs() < 0.01 &&
          savedJobId == jobId) {
        return parsed;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _savePendingProof({
    required String orderId,
    required String paymentId,
    required String signature,
    required double amountInr,
    required String purpose,
    required String checkoutMode,
    int? jobId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kPendingOwnerRzpKey,
        jsonEncode({
          'orderId': orderId,
          'paymentId': paymentId,
          'signature': signature,
          'amountInr': amountInr,
          'purpose': purpose,
          'jobId': jobId,
          'checkoutMode': checkoutMode,
          'createdAtMs': DateTime.now().millisecondsSinceEpoch,
        }),
      );
    } catch (_) {
      // Ignore persistence errors
    }
  }

  Future<void> _clearPendingProof() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kPendingOwnerRzpKey);
    } catch (_) {
      // Ignore cleanup errors
    }
  }

  bool _isTerminalVerifyError(DioException e) {
    final status = e.response?.statusCode;
    return status != null && status >= 400 && status < 500 && status != 408 && status != 429;
  }

  Future<VerifiedPaymentResult> _verifyOnServer({
    required String orderId,
    required String paymentId,
    required String signature,
    required String checkoutMode,
    required double amountInr,
  }) async {
    final verifyRes = await _dio.post(
      '/payments/verify',
      data: {
        'razorpayOrderId': orderId,
        'razorpayPaymentId': paymentId,
        'razorpaySignature': signature,
      },
    );
    final verifyBody = verifyRes.data;
    if (verifyBody is! Map<String, dynamic> || verifyBody['success'] != true) {
      throw PaymentFlowException(_extractError(verifyBody, 'Payment signature verification failed.'));
    }
    final verified = verifyBody['data'] as Map<String, dynamic>? ?? const {};
    await _clearPendingProof();
    return VerifiedPaymentResult(
      orderId: orderId,
      paymentId: verified['razorpayPaymentId']?.toString() ?? paymentId,
      status: verified['status']?.toString() ?? 'ESCROW_HELD',
      checkoutMode: checkoutMode,
      amountInr: amountInr,
    );
  }

  @override
  Future<VerifiedPaymentResult> payWithRazorpay({
    required double amountInr,
    required String description,
    required String purpose,
    required OwnerUser user,
    int? jobId,
  }) async {
    if (amountInr < 1.0) {
      throw const PaymentFlowException('Payment amount must be at least ₹1.');
    }

    // 0. Recover any previously captured Razorpay payment proof before creating a duplicate order
    final pending = await _readPendingProof(
      amountInr: amountInr,
      purpose: purpose,
      jobId: jobId,
    );
    if (pending != null) {
      try {
        return await _verifyOnServer(
          orderId: pending['orderId'].toString(),
          paymentId: pending['paymentId'].toString(),
          signature: pending['signature'].toString(),
          checkoutMode: pending['checkoutMode']?.toString() ?? 'RAZORPAY_TEST',
          amountInr: amountInr,
        );
      } on DioException catch (e) {
        if (_isTerminalVerifyError(e)) {
          await _clearPendingProof();
        } else {
          throw const PaymentFlowException(
            'Your previous payment succeeded at Razorpay, but server verification timed out. Tap Pay again to verify safely without paying twice.',
          );
        }
      } on PaymentFlowException {
        await _clearPendingProof();
      }
    }

    // 1. Create signed Razorpay Order on Render backend
    late final Map<String, dynamic> orderData;
    try {
      final res = await _dio.post(
        '/payments/create-order',
        data: {
          if (jobId != null) 'jobId': jobId,
          'amount': amountInr.toStringAsFixed(2),
          'purpose': purpose,
        },
      );
      final body = res.data;
      if (body is! Map<String, dynamic> || body['success'] != true || body['data'] is! Map<String, dynamic>) {
        throw PaymentFlowException(_extractError(body, 'Could not initialize Razorpay order.'));
      }
      orderData = body['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw PaymentFlowException(_extractDioError(e, 'Unable to reach UPTIME payment server.'));
    }

    final orderId = orderData['razorpayOrderId']?.toString() ?? '';
    if (orderId.isEmpty) {
      throw const PaymentFlowException('Payment server did not return a valid order ID.');
    }

    final serverKeyId = orderData['razorpayKeyId']?.toString() ?? '';
    final envKeyId = AppConfig.razorpayKey;
    final keyId = serverKeyId.startsWith('rzp_')
        ? serverKeyId
        : (envKeyId.startsWith('rzp_') && envKeyId != 'rzp_test_uptime_demo' ? envKeyId : '');
    final checkoutMode = orderData['checkoutMode']?.toString() ?? 'FALLBACK_TEST';

    final isRealRazorpayOrder = !orderId.startsWith('order_test_') && keyId.startsWith('rzp_') && !kIsWeb;

    if (!isRealRazorpayOrder && AppConfig.isProd) {
      throw const PaymentFlowException(
        'Live Razorpay payment gateway is temporarily unavailable. Please retry in a moment.',
      );
    }

    String paymentId = 'pay_test_${orderId.substring(orderId.length > 8 ? orderId.length - 8 : 0)}';
    String signature = 'sig_verified';

    // 2. Open native Razorpay Android/iOS Checkout SDK when real Razorpay order + key are active
    if (isRealRazorpayOrder) {
      final nativeResult = await _openNativeRazorpaySheet(
        keyId: keyId,
        orderId: orderId,
        amountPaise: (amountInr * 100).round(),
        description: description,
        user: user,
        onLateSuccess: (lateResp) {
          final latePayId = lateResp.paymentId ?? '';
          final lateSig = lateResp.signature ?? '';
          if (latePayId.isNotEmpty && lateSig.isNotEmpty) {
            _savePendingProof(
              orderId: lateResp.orderId?.isNotEmpty == true ? lateResp.orderId! : orderId,
              paymentId: latePayId,
              signature: lateSig,
              amountInr: amountInr,
              purpose: purpose,
              checkoutMode: checkoutMode,
              jobId: jobId,
            );
          }
        },
      );
      paymentId = nativeResult.paymentId ?? '';
      signature = nativeResult.signature ?? '';
      if (paymentId.isNotEmpty && signature.isNotEmpty) {
        await _savePendingProof(
          orderId: nativeResult.orderId?.isNotEmpty == true ? nativeResult.orderId! : orderId,
          paymentId: paymentId,
          signature: signature,
          amountInr: amountInr,
          purpose: purpose,
          checkoutMode: checkoutMode,
          jobId: jobId,
        );
      }
    }

    // 3. Verify HMAC-SHA256 payment signature on Render backend
    try {
      return await _verifyOnServer(
        orderId: orderId,
        paymentId: paymentId,
        signature: signature,
        checkoutMode: checkoutMode,
        amountInr: amountInr,
      );
    } on DioException catch (e) {
      if (_isTerminalVerifyError(e)) {
        await _clearPendingProof();
        throw PaymentFlowException(_extractDioError(e, 'Payment verification failed on server.'));
      }
      throw const PaymentFlowException(
        'Payment succeeded at Razorpay, but verification was interrupted. Tap Pay again to verify safely without paying twice.',
      );
    } on PaymentFlowException {
      await _clearPendingProof();
      rethrow;
    }
  }

  Future<PaymentSuccessResponse> _openNativeRazorpaySheet({
    required String keyId,
    required String orderId,
    required int amountPaise,
    required String description,
    required OwnerUser user,
    required void Function(PaymentSuccessResponse response) onLateSuccess,
  }) async {
    final razorpay = Razorpay();
    final completer = Completer<PaymentSuccessResponse>();
    bool timedOut = false;

    void cleanup() {
      razorpay.clear();
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
      cleanup();
      if (timedOut || completer.isCompleted) {
        // Preserve late UPI completion so retry verifies immediately without charging twice
        onLateSuccess(response);
        return;
      }
      completer.complete(response);
    });

    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
      cleanup();
      if (!timedOut && !completer.isCompleted) {
        final msg = (response.message != null && response.message!.trim().isNotEmpty)
            ? response.message!.trim()
            : 'Payment was cancelled or failed.';
        completer.completeError(PaymentFlowException(msg));
      }
    });

    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse response) {
      cleanup();
      if (!timedOut && !completer.isCompleted) {
        final name = response.walletName ?? 'external wallet';
        completer.completeError(
          PaymentFlowException('Selected $name. Please complete checkout via UPI, Card, or NetBanking inside Razorpay.'),
        );
      }
    });

    final cleanPhone = user.phone.replaceAll(RegExp(r'[^0-9]'), '');
    final contact = cleanPhone.length >= 10
        ? '+91${cleanPhone.substring(cleanPhone.length - 10)}'
        : cleanPhone;

    final options = {
      'key': keyId,
      'amount': amountPaise,
      'currency': 'INR',
      'name': 'UPTIME Escrow',
      'description': description,
      'order_id': orderId,
      'retry': {'enabled': true, 'max_count': 2},
      'prefill': {
        'contact': contact,
        'email': user.email.isNotEmpty ? user.email : 'owner@uptime.in',
        'name': user.fullName,
      },
      'theme': {'color': '#0D9488'},
    };

    try {
      razorpay.open(options);
    } catch (e) {
      cleanup();
      throw PaymentFlowException('Unable to open Razorpay Checkout: $e');
    }

    return completer.future.timeout(
      const Duration(minutes: 3),
      onTimeout: () {
        // Do NOT call razorpay.clear() here: native Checkout may still be open for UPI approval.
        // Keep listeners attached so any late EVENT_PAYMENT_SUCCESS is captured for recovery.
        timedOut = true;
        throw const PaymentFlowException(
          'Payment is still awaiting confirmation. If your UPI app succeeds, tap Pay again to verify without being charged twice.',
        );
      },
    );
  }

  String _extractError(dynamic body, String fallback) {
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

  String _extractDioError(DioException e, String fallback) {
    final data = e.response?.data;
    final extracted = _extractError(data, '');
    if (extracted.isNotEmpty) return extracted;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Payment server is waking up. Please tap again in a few seconds.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'No internet connection. Please connect and retry payment.';
    }
    return fallback;
  }
}

final ownerPaymentServiceProvider = Provider<OwnerPaymentService>((ref) {
  return LiveOwnerPaymentService(ref.watch(dioClientProvider));
});
