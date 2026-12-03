package com.uptime.modules.payment.controller;

import com.uptime.common.constants.ApiRoutes;
import com.uptime.common.constants.ErrorCodes;
import com.uptime.common.exceptions.ValidationException;
import com.uptime.common.response.ApiResponse;
import com.uptime.modules.payment.entity.Invoice;
import com.uptime.modules.payment.entity.Payment;
import com.uptime.modules.payment.service.PaymentService;
import com.uptime.security.CurrentUser;
import com.uptime.security.CustomUserDetails;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.Map;

@RestController
@RequestMapping(ApiRoutes.PAYMENTS)
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService paymentService;

    @GetMapping("/config")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getConfig() {
        return ResponseEntity.ok(ApiResponse.success(paymentService.getCheckoutConfig()));
    }

    @PostMapping("/create-order")
    public ResponseEntity<ApiResponse<Payment>> createOrder(
            @CurrentUser CustomUserDetails currentUser,
            @RequestBody Map<String, Object> body) {
        Long jobId = body.get("jobId") instanceof Number n ? n.longValue() : null;
        BigDecimal amount;
        try {
            Object rawAmount = body.get("amount");
            if (rawAmount == null || rawAmount.toString().isBlank()) {
                throw new ValidationException(ErrorCodes.VALIDATION_ERROR, "Payment amount is required");
            }
            amount = new BigDecimal(rawAmount.toString().trim());
        } catch (NumberFormatException ex) {
            throw new ValidationException(ErrorCodes.VALIDATION_ERROR, "Invalid payment amount format");
        }
        String purpose = body.get("purpose") != null ? body.get("purpose").toString() : "JOB_ESCROW";
        return ResponseEntity.ok(ApiResponse.success(
                paymentService.createOrder(currentUser.getId(), jobId, amount, purpose)));
    }

    @PostMapping("/verify")
    public ResponseEntity<ApiResponse<Payment>> verifyPayment(
            @CurrentUser CustomUserDetails currentUser,
            @RequestBody Map<String, String> body) {
        return ResponseEntity.ok(ApiResponse.success(paymentService.verifyPayment(
                currentUser.getId(),
                body.get("razorpayOrderId"),
                body.get("razorpayPaymentId"),
                body.get("razorpaySignature")
        )));
    }

    @PostMapping("/webhook")
    public ResponseEntity<ApiResponse<Map<String, Object>>> handleWebhook(
            @RequestBody String rawBody,
            @RequestHeader(value = "X-Razorpay-Signature", required = false) String signature) {
        return ResponseEntity.ok(ApiResponse.success(paymentService.handleWebhook(rawBody, signature)));
    }

    @GetMapping("/invoice/{jobId}")
    public ResponseEntity<ApiResponse<Invoice>> getInvoice(
            @PathVariable Long jobId,
            @CurrentUser CustomUserDetails currentUser) {
        return ResponseEntity.ok(ApiResponse.success(
                paymentService.getOrCreateInvoiceForJob(jobId, currentUser.getId(), currentUser.getRole())));
    }
}
