import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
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

class LiveOwnerPaymentService implements OwnerPaymentService {
  final Dio _dio;

  LiveOwnerPaymentService(this._dio);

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
      );
      paymentId = nativeResult.paymentId ?? '';
      signature = nativeResult.signature ?? '';
    }

    // 3. Verify HMAC-SHA256 payment signature on Render backend
    try {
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
      return VerifiedPaymentResult(
        orderId: orderId,
        paymentId: verified['razorpayPaymentId']?.toString() ?? paymentId,
        status: verified['status']?.toString() ?? 'ESCROW_HELD',
        checkoutMode: checkoutMode,
        amountInr: amountInr,
      );
    } on DioException catch (e) {
      throw PaymentFlowException(_extractDioError(e, 'Payment verification failed on server.'));
    }
  }

  Future<PaymentSuccessResponse> _openNativeRazorpaySheet({
    required String keyId,
    required String orderId,
    required int amountPaise,
    required String description,
    required OwnerUser user,
  }) async {
    final razorpay = Razorpay();
    final completer = Completer<PaymentSuccessResponse>();

    void cleanup() {
      razorpay.clear();
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
      cleanup();
      if (!completer.isCompleted) {
        completer.complete(response);
      }
    });

    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
      cleanup();
      if (!completer.isCompleted) {
        final msg = (response.message != null && response.message!.trim().isNotEmpty)
            ? response.message!.trim()
            : 'Payment was cancelled or failed.';
        completer.completeError(PaymentFlowException(msg));
      }
    });

    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse response) {
      cleanup();
      if (!completer.isCompleted) {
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
        cleanup();
        throw const PaymentFlowException('Payment session timed out. Please retry if no amount was debited.');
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
