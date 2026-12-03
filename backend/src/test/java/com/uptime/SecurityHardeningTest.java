package com.uptime;

import com.uptime.common.exceptions.BusinessRuleException;
import com.uptime.common.exceptions.PaymentException;
import com.uptime.common.exceptions.UnauthorizedException;
import com.uptime.common.exceptions.ValidationException;
import com.uptime.modules.auth.AuthService;
import com.uptime.modules.job.repository.JobRepository;
import com.uptime.modules.payment.entity.Payment;
import com.uptime.modules.payment.repository.InvoiceRepository;
import com.uptime.modules.payment.repository.PaymentRepository;
import com.uptime.modules.payment.service.GSTService;
import com.uptime.modules.payment.service.PaymentService;
import com.uptime.modules.technician.entity.Technician;
import com.uptime.modules.technician.repository.*;
import com.uptime.modules.technician.service.TechnicianService;
import com.uptime.security.ProductionSafetyStartupGuard;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.mock.env.MockEnvironment;
import org.springframework.test.util.ReflectionTestUtils;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class SecurityHardeningTest {

    @Mock private PaymentRepository paymentRepository;
    @Mock private InvoiceRepository invoiceRepository;
    @Mock private JobRepository jobRepository;
    @Mock private TechnicianRepository technicianRepository;

    @Test
    void consumerAuthRejectsPrivilegedRoles() {
        assertEquals("OWNER", AuthService.normalizeConsumerRole("owner"));
        assertEquals("TECHNICIAN", AuthService.normalizeConsumerRole("TECHNICIAN"));
        assertEquals("OWNER", AuthService.normalizeConsumerRole(null));

        assertThrows(ValidationException.class, () -> AuthService.normalizeConsumerRole("ADMIN"));
        assertThrows(ValidationException.class, () -> AuthService.normalizeConsumerRole("SUPER_ADMIN"));
        assertThrows(ValidationException.class, () -> AuthService.normalizeConsumerRole("KYC_REVIEWER"));
    }

    @Test
    void paymentServiceFailsClosedInProdAndBlocksIdor() {
        PaymentService paymentService = new PaymentService(paymentRepository, invoiceRepository, jobRepository, new GSTService());
        MockEnvironment prodEnv = new MockEnvironment();
        prodEnv.setActiveProfiles("prod");
        ReflectionTestUtils.setField(paymentService, "environment", prodEnv);
        ReflectionTestUtils.setField(paymentService, "razorpayKeyId", "rzp_test_uptime_demo");
        ReflectionTestUtils.setField(paymentService, "razorpayKeySecret", "uptime_test_secret_key");
        ReflectionTestUtils.setField(paymentService, "razorpayWebhookSecret", "uptime_webhook_secret");

        // Prod must never silently fall back to order_test_
        assertThrows(PaymentException.class, () ->
                paymentService.createOrder(1L, null, new BigDecimal("500.00"), "SPARES_ORDER"));

        // Prod must reject unsigned / unconfigured webhooks
        assertThrows(PaymentException.class, () ->
                paymentService.handleWebhook("{\"event\":\"payment.captured\"}", null));

        // Cross-user IDOR on verifyPayment must throw 403 UnauthorizedException
        Payment otherUserPayment = Payment.builder()
                .transactionNumber("TXN-IDOR")
                .payerId(10L)
                .razorpayOrderId("order_Real123")
                .amount(new BigDecimal("1000.00"))
                .status("CREATED")
                .build();
        when(paymentRepository.findByRazorpayOrderId("order_Real123")).thenReturn(Optional.of(otherUserPayment));
        assertThrows(UnauthorizedException.class, () ->
                paymentService.verifyPayment(99L, "order_Real123", "pay_123", "sig_123"));
    }

    @Test
    void fatigueRestBreakCannotBypassActiveEightHourLock() {
        TechnicianService techService = new TechnicianService(
                technicianRepository, null, null, null, null, null, null, null, null, null);

        Technician lockedTech = Technician.builder()
                .id(42L)
                .userId(42L)
                .isFatigueRestricted(true)
                .fatigueResetAt(Instant.now().plus(6, ChronoUnit.HOURS))
                .fatigueScore(95)
                .build();
        when(technicianRepository.findByUserId(42L)).thenReturn(Optional.of(lockedTech));

        assertThrows(BusinessRuleException.class, () -> techService.recordFatigueRestBreak(42L, 45));
    }

    @Test
    void productionGuardBlocksDemoOtpProviderInProd() {
        assertThrows(IllegalStateException.class, () ->
                ProductionSafetyStartupGuard.verifyContext(
                        new String[]{"prod"},
                        new String[]{"demoOtpProvider", "securityConfig"}));
    }
}
