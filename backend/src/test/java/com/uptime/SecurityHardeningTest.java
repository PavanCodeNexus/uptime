package com.uptime;

import com.uptime.common.exceptions.BusinessRuleException;
import com.uptime.common.exceptions.PaymentException;
import com.uptime.common.exceptions.UnauthorizedException;
import com.uptime.common.exceptions.ValidationException;
import com.uptime.modules.auth.AuthService;
import com.uptime.modules.job.entity.Job;
import com.uptime.modules.job.repository.JobRepository;
import com.uptime.modules.matching.service.MatchingService;
import com.uptime.modules.matching.service.ScoringEngine;
import com.uptime.modules.payment.entity.Payment;
import com.uptime.modules.payment.repository.InvoiceRepository;
import com.uptime.modules.payment.repository.PaymentRepository;
import com.uptime.modules.payment.service.GSTService;
import com.uptime.modules.payment.service.PaymentService;
import com.uptime.modules.technician.entity.Technician;
import com.uptime.modules.technician.entity.TechnicianSkill;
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
import java.util.List;
import java.util.Map;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class SecurityHardeningTest {

    @Mock private PaymentRepository paymentRepository;
    @Mock private InvoiceRepository invoiceRepository;
    @Mock private JobRepository jobRepository;
    @Mock private TechnicianRepository technicianRepository;
    @Mock private TechnicianSkillRepository technicianSkillRepository;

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

    @Test
    void matchingIncludesCrossIndustrySkilledTechnicianAndExcludesUnrelated() {
        MatchingService matchingService = new MatchingService(
                technicianRepository, technicianSkillRepository, jobRepository, new ScoringEngine());

        Job industrialJob = Job.builder()
                .id(501L)
                .ownerId(10L)
                .industry("INDUSTRIAL")
                .problemCategory("CNC Spindle")
                .urgency("HIGH")
                .ownerLat(new BigDecimal("13.0285"))
                .ownerLng(new BigDecimal("77.5196"))
                .build();

        Technician crossSkilledTech = Technician.builder()
                .id(77L)
                .userId(77L)
                .industryType("AUTOMOTIVE")
                .verificationLevel(3)
                .isProvisional(false)
                .isFatigueRestricted(false)
                .currentLat(new BigDecimal("13.0300"))
                .currentLng(new BigDecimal("77.5200"))
                .serviceRadiusKm(15)
                .ratingAvg(new BigDecimal("4.9"))
                .experienceYears(8)
                .responseTimeAvgSec(20)
                .fatigueScore(15)
                .build();

        Technician unrelatedTech = Technician.builder()
                .id(88L)
                .userId(88L)
                .industryType("ELECTRONICS")
                .verificationLevel(2)
                .isProvisional(false)
                .isFatigueRestricted(false)
                .currentLat(new BigDecimal("13.0290"))
                .currentLng(new BigDecimal("77.5198"))
                .serviceRadiusKm(15)
                .ratingAvg(new BigDecimal("4.8"))
                .experienceYears(5)
                .responseTimeAvgSec(20)
                .fatigueScore(10)
                .build();

        when(jobRepository.findById(501L)).thenReturn(Optional.of(industrialJob));
        when(technicianRepository.findAvailableEligibleTechnicians())
                .thenReturn(List.of(crossSkilledTech, unrelatedTech));
        when(technicianSkillRepository.findByTechnicianIdAndIndustry(77L, "INDUSTRIAL"))
                .thenReturn(List.of(TechnicianSkill.builder()
                        .technicianId(77L)
                        .industry("INDUSTRIAL")
                        .category("CNC Spindle")
                        .skillName("CNC Spindle")
                        .isCertified(true)
                        .build()));
        when(technicianSkillRepository.findByTechnicianIdAndIndustry(88L, "INDUSTRIAL"))
                .thenReturn(List.of());

        List<Map<String, Object>> candidates = matchingService.findRankedCandidates(501L, 10L, "OWNER");
        assertEquals(1, candidates.size());
        assertEquals(77L, ((Number) candidates.get(0).get("technicianId")).longValue());
        assertEquals("40/60", candidates.get(0).get("weightProfile"));
    }

    @Test
    void technicianOnActiveJobCannotMarkAvailable() {
        TechnicianService techService = new TechnicianService(
                technicianRepository, null, null, null, null, null, null, null, null, null);
        Technician busyTech = Technician.builder()
                .id(55L)
                .userId(55L)
                .isFatigueRestricted(false)
                .isOnJob(true)
                .isOnline(true)
                .isAvailable(false)
                .build();
        when(technicianRepository.findByUserId(55L)).thenReturn(Optional.of(busyTech));

        assertThrows(BusinessRuleException.class, () -> techService.updateAvailability(55L, true, true));
    }

    @Test
    void arrivalOtpControllerRejectsMissingOrInvalidGpsCoordinates() {
        com.uptime.modules.job.controller.JobController controller =
                new com.uptime.modules.job.controller.JobController(null);
        com.uptime.security.CustomUserDetails techUser = com.uptime.security.CustomUserDetails.builder()
                .id(55L)
                .role("TECHNICIAN")
                .build();

        // Missing lat/lng must not fall back to Hyderabad
        assertThrows(ValidationException.class, () ->
                controller.verifyArrivalOtp(1L, techUser, Map.of("otp", "123456")));

        // Out-of-range lat must be rejected
        assertThrows(ValidationException.class, () ->
                controller.verifyArrivalOtp(1L, techUser, Map.of("otp", "123456", "lat", 95.0, "lng", 77.5)));
    }
}
