package com.uptime;

import com.uptime.common.exceptions.PaymentException;
import com.uptime.modules.job.repository.JobRepository;
import com.uptime.modules.payment.entity.Payment;
import com.uptime.modules.payment.repository.InvoiceRepository;
import com.uptime.modules.payment.repository.PaymentRepository;
import com.uptime.modules.payment.service.GSTService;
import com.uptime.modules.payment.service.PaymentService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.util.ReflectionTestUtils;

import java.math.BigDecimal;
import java.util.Map;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PaymentServiceTest {

    @Mock
    private PaymentRepository paymentRepository;

    @Mock
    private InvoiceRepository invoiceRepository;

    @Mock
    private JobRepository jobRepository;

    private PaymentService paymentService;

    @BeforeEach
    void setUp() {
        paymentService = new PaymentService(paymentRepository, invoiceRepository, jobRepository, new GSTService());
        ReflectionTestUtils.setField(paymentService, "razorpayKeyId", "rzp_test_uptime_demo");
        ReflectionTestUtils.setField(paymentService, "razorpayKeySecret", "uptime_test_secret_key");
        ReflectionTestUtils.setField(paymentService, "razorpayWebhookSecret", "uptime_webhook_secret");
    }

    @Test
    void createOrderWorksWithoutJobIdAndSafelyIgnoresUnknownJobId() {
        when(jobRepository.existsById(99999L)).thenReturn(false);
        when(paymentRepository.save(any(Payment.class))).thenAnswer(inv -> inv.getArgument(0));

        Payment cartOrder = paymentService.createOrder(1L, null, new BigDecimal("2499.00"), "SPARES_ORDER");
        assertNull(cartOrder.getJobId());
        assertNotNull(cartOrder.getRazorpayOrderId());
        assertEquals("FALLBACK_TEST", cartOrder.getCheckoutMode());

        Payment missingJobOrder = paymentService.createOrder(1L, 99999L, new BigDecimal("199.00"), "VIDEO_CONSULT");
        assertNull(missingJobOrder.getJobId());
        assertEquals("CREATED", missingJobOrder.getStatus());
    }

    @Test
    void verifyPaymentEnforcesHmacSha256SignatureWhenLiveKeyConfigured() {
        ReflectionTestUtils.setField(paymentService, "razorpayKeyId", "rzp_test_RealKey1234567");
        ReflectionTestUtils.setField(paymentService, "razorpayKeySecret", "real_secret_key_987654321");

        Payment stored = Payment.builder()
                .transactionNumber("TXN-TEST0001")
                .payerId(1L)
                .razorpayOrderId("order_RealRzpOrder123")
                .amount(new BigDecimal("1200.00"))
                .currency("INR")
                .status("CREATED")
                .build();

        when(paymentRepository.findByRazorpayOrderId("order_RealRzpOrder123")).thenReturn(Optional.of(stored));
        when(paymentRepository.save(any(Payment.class))).thenAnswer(inv -> inv.getArgument(0));

        // Forged signature MUST be rejected!
        assertThrows(PaymentException.class, () ->
                paymentService.verifyPayment("order_RealRzpOrder123", "pay_RealPay123", "forged_signature"));

        // Valid HMAC-SHA256 signature succeeds and moves status to ESCROW_HELD
        String validSig = paymentService.hmacSha256Hex("order_RealRzpOrder123|pay_RealPay123", "real_secret_key_987654321");
        Payment verified = paymentService.verifyPayment("order_RealRzpOrder123", "pay_RealPay123", validSig);
        assertEquals("ESCROW_HELD", verified.getStatus());
        assertEquals("pay_RealPay123", verified.getRazorpayPaymentId());
    }

    @Test
    void checkoutConfigExposesOnlyPublicKeyAndMode() {
        ReflectionTestUtils.setField(paymentService, "razorpayKeyId", "rzp_test_RealKey1234567");
        ReflectionTestUtils.setField(paymentService, "razorpayKeySecret", "real_secret_key_987654321");

        Map<String, Object> cfg = paymentService.getCheckoutConfig();
        assertEquals(true, cfg.get("configured"));
        assertEquals("RAZORPAY_TEST", cfg.get("mode"));
        assertEquals("rzp_test_RealKey1234567", cfg.get("keyId"));
        assertFalse(cfg.containsKey("keySecret"));
    }
}
