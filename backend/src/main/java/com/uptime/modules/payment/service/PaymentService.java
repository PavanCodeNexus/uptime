package com.uptime.modules.payment.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.uptime.common.constants.ErrorCodes;
import com.uptime.common.exceptions.PaymentException;
import com.uptime.common.exceptions.ResourceNotFoundException;
import com.uptime.common.exceptions.UnauthorizedException;
import com.uptime.common.exceptions.ValidationException;
import com.uptime.common.utils.InvoiceNumberUtils;
import com.uptime.modules.job.entity.Job;
import com.uptime.modules.job.repository.JobRepository;
import com.uptime.modules.payment.entity.Invoice;
import com.uptime.modules.payment.entity.Payment;
import com.uptime.modules.payment.repository.InvoiceRepository;
import com.uptime.modules.payment.repository.PaymentRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.math.BigDecimal;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Duration;
import java.util.Arrays;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
@Slf4j
@RequiredArgsConstructor
public class PaymentService {

    @Value("${uptime.razorpay.key-id:}")
    private String razorpayKeyId;

    @Value("${uptime.razorpay.key-secret:}")
    private String razorpayKeySecret;

    @Value("${uptime.razorpay.webhook-secret:}")
    private String razorpayWebhookSecret;

    @Autowired(required = false)
    private Environment environment;

    private volatile HttpClient httpClient;
    private final ObjectMapper objectMapper = new ObjectMapper();

    private final PaymentRepository paymentRepository;
    private final InvoiceRepository invoiceRepository;
    private final JobRepository jobRepository;
    private final GSTService gstService;

    private boolean isProdProfile() {
        if (environment == null) {
            return false;
        }
        return Arrays.stream(environment.getActiveProfiles())
                .anyMatch(p -> "prod".equalsIgnoreCase(p) || "production".equalsIgnoreCase(p));
    }

    private HttpClient getHttpClient() {
        if (httpClient == null) {
            synchronized (this) {
                if (httpClient == null) {
                    httpClient = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(15)).build();
                }
            }
        }
        return httpClient;
    }

    public boolean hasRazorpayCredentials() {
        return razorpayKeyId != null && !razorpayKeyId.isBlank()
                && !razorpayKeyId.equals("rzp_test_uptime_demo")
                && !razorpayKeyId.equals("rzp_test_placeholder")
                && razorpayKeySecret != null && !razorpayKeySecret.isBlank()
                && !razorpayKeySecret.equals("uptime_test_secret_key")
                && !razorpayKeySecret.equals("secret_placeholder");
    }

    public Map<String, Object> getCheckoutConfig() {
        boolean configured = hasRazorpayCredentials();
        String mode = !configured
                ? "FALLBACK_TEST"
                : (razorpayKeyId.startsWith("rzp_live_") ? "RAZORPAY_LIVE" : "RAZORPAY_TEST");
        Map<String, Object> cfg = new LinkedHashMap<>();
        cfg.put("configured", configured);
        cfg.put("mode", mode);
        cfg.put("currency", "INR");
        if (configured) {
            cfg.put("keyId", razorpayKeyId);
        }
        return cfg;
    }

    @Transactional
    public Payment createOrder(Long payerId, Long jobId, BigDecimal amount) {
        return createOrder(payerId, jobId, amount, "JOB_ESCROW");
    }

    @Transactional
    public Payment createOrder(Long payerId, Long jobId, BigDecimal amount, String purpose) {
        if (amount == null || amount.compareTo(BigDecimal.ONE) < 0) {
            throw new ValidationException(ErrorCodes.VALIDATION_ERROR, "Payment amount must be at least ₹1.00");
        }

        // Only link job_id FK when that job actually exists in DB (allows Cart/Wallet/Video orders cleanly)
        Long safeJobId = null;
        BigDecimal effectiveAmount = amount;
        String safePurpose = (purpose != null && !purpose.isBlank()) ? purpose.trim().toUpperCase() : "JOB_ESCROW";

        if (jobId != null && jobRepository.existsById(jobId)) {
            Optional<Job> jobOpt = jobRepository.findById(jobId);
            if (jobOpt.isPresent()) {
                Job job = jobOpt.get();
                if (payerId != null && job.getOwnerId() != null && !payerId.equals(job.getOwnerId())) {
                    throw new UnauthorizedException(ErrorCodes.AUTH_FORBIDDEN, "Not authorized to initiate payment for this job");
                }
                safeJobId = job.getId();
                if ("JOB_ESCROW".equals(safePurpose)
                        && job.getTotalAmount() != null
                        && job.getTotalAmount().compareTo(BigDecimal.ZERO) > 0) {
                    effectiveAmount = job.getTotalAmount();
                }
            }
        }

        String txnNum = "TXN-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
        String orderId = null;
        String checkoutMode = "FALLBACK_TEST";

        if (hasRazorpayCredentials()) {
            try {
                long amountPaise = effectiveAmount.multiply(new BigDecimal("100")).longValue();
                Map<String, Object> notes = new LinkedHashMap<>();
                notes.put("payerId", String.valueOf(payerId));
                notes.put("purpose", safePurpose);
                if (safeJobId != null) {
                    notes.put("jobId", String.valueOf(safeJobId));
                }

                String payload = objectMapper.writeValueAsString(Map.of(
                        "amount", amountPaise,
                        "currency", "INR",
                        "receipt", txnNum,
                        "notes", notes
                ));
                String basicAuth = Base64.getEncoder().encodeToString(
                        (razorpayKeyId + ":" + razorpayKeySecret).getBytes(StandardCharsets.UTF_8));

                HttpRequest req = HttpRequest.newBuilder()
                        .uri(URI.create("https://api.razorpay.com/v1/orders"))
                        .timeout(Duration.ofSeconds(15))
                        .header("Authorization", "Basic " + basicAuth)
                        .header("Content-Type", "application/json")
                        .POST(HttpRequest.BodyPublishers.ofString(payload))
                        .build();

                HttpResponse<String> resp = getHttpClient().send(req, HttpResponse.BodyHandlers.ofString());
                if (resp.statusCode() / 100 == 2) {
                    JsonNode node = objectMapper.readTree(resp.body());
                    orderId = node.path("id").asText(null);
                    if (orderId != null && !orderId.isBlank()) {
                        checkoutMode = razorpayKeyId.startsWith("rzp_live_") ? "RAZORPAY_LIVE" : "RAZORPAY_TEST";
                        log.info("[RAZORPAY] Created live order {} ({}) for INR {}", orderId, checkoutMode, effectiveAmount);
                    }
                } else {
                    log.warn("Razorpay order creation returned HTTP {}: {}", resp.statusCode(), resp.body());
                }
            } catch (Exception e) {
                log.warn("Razorpay API unreachable: {}", e.getMessage());
            }
        }

        if (orderId == null || orderId.isBlank()) {
            if (isProdProfile()) {
                throw new PaymentException(
                        ErrorCodes.PAYMENT_FAILED,
                        "Live Razorpay payment gateway is currently unavailable. Please retry shortly.");
            }
            orderId = "order_test_" + UUID.randomUUID().toString().replace("-", "").substring(0, 14);
        }

        Payment payment = Payment.builder()
                .transactionNumber(txnNum)
                .jobId(safeJobId)
                .payerId(payerId)
                .razorpayOrderId(orderId)
                .amount(effectiveAmount)
                .currency("INR")
                .status("CREATED")
                .build();
        if (payment == null) {
            throw new IllegalStateException("Failed to build payment");
        }
        Payment saved = paymentRepository.save(payment);
        if (hasRazorpayCredentials() && !orderId.startsWith("order_test_")) {
            saved.setRazorpayKeyId(razorpayKeyId);
        }
        saved.setCheckoutMode(checkoutMode);
        return saved;
    }

    @Transactional
    public Payment verifyPayment(String razorpayOrderId, String razorpayPaymentId, String signature) {
        return verifyPayment(null, razorpayOrderId, razorpayPaymentId, signature);
    }

    @Transactional
    public Payment verifyPayment(Long actorUserId, String razorpayOrderId, String razorpayPaymentId, String signature) {
        if (razorpayOrderId == null || razorpayOrderId.isBlank()) {
            throw new ValidationException(ErrorCodes.VALIDATION_ERROR, "razorpayOrderId is required");
        }
        Payment payment = paymentRepository.findByRazorpayOrderId(razorpayOrderId)
                .orElseThrow(() -> new ResourceNotFoundException(ErrorCodes.PAYMENT_FAILED, "Order not found: " + razorpayOrderId));

        if (actorUserId != null && payment.getPayerId() != null && !actorUserId.equals(payment.getPayerId())) {
            throw new UnauthorizedException(ErrorCodes.AUTH_FORBIDDEN, "Not authorized to verify this payment order");
        }

        boolean requireCryptoVerification = isProdProfile()
                || (hasRazorpayCredentials() && !razorpayOrderId.startsWith("order_test_"));

        if (requireCryptoVerification) {
            if (!hasRazorpayCredentials() || razorpayOrderId.startsWith("order_test_")) {
                throw new PaymentException(ErrorCodes.PAYMENT_FAILED, "Test orders cannot be verified in production mode");
            }
            if (razorpayPaymentId == null || razorpayPaymentId.isBlank() || signature == null || signature.isBlank()) {
                throw new PaymentException(ErrorCodes.PAYMENT_FAILED, "Missing Razorpay payment ID or signature");
            }
            String expected = hmacSha256Hex(razorpayOrderId + "|" + razorpayPaymentId, razorpayKeySecret);
            if (!MessageDigest.isEqual(
                    expected.getBytes(StandardCharsets.UTF_8),
                    signature.getBytes(StandardCharsets.UTF_8))) {
                throw new PaymentException(ErrorCodes.PAYMENT_FAILED, "Invalid Razorpay payment signature");
            }
        }

        String safePaymentId = (razorpayPaymentId != null && !razorpayPaymentId.isBlank())
                ? razorpayPaymentId
                : ("pay_test_" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
        payment.setRazorpayPaymentId(safePaymentId);
        payment.setRazorpaySignature(signature != null ? signature : "fallback_test_verified");
        payment.setStatus("ESCROW_HELD");
        return paymentRepository.save(payment);
    }

    @Transactional
    public Map<String, Object> handleWebhook(String rawBody, String signatureHeader) {
        boolean hasRealWebhookSecret = razorpayWebhookSecret != null
                && !razorpayWebhookSecret.isBlank()
                && !razorpayWebhookSecret.equals("uptime_webhook_secret")
                && !razorpayWebhookSecret.equals("webhook_secret_placeholder");

        if (isProdProfile() && !hasRealWebhookSecret) {
            throw new PaymentException(ErrorCodes.PAYMENT_FAILED, "Razorpay webhook secret is not configured in production");
        }

        if (hasRealWebhookSecret || isProdProfile()) {
            String expected = hmacSha256Hex(rawBody != null ? rawBody : "", razorpayWebhookSecret);
            if (signatureHeader == null || !MessageDigest.isEqual(
                    expected.getBytes(StandardCharsets.UTF_8),
                    signatureHeader.getBytes(StandardCharsets.UTF_8))) {
                throw new PaymentException(ErrorCodes.PAYMENT_FAILED, "Invalid Razorpay webhook signature");
            }
        }

        try {
            JsonNode root = objectMapper.readTree(rawBody);
            String event = root.path("event").asText("");
            JsonNode paymentEntity = root.path("payload").path("payment").path("entity");
            String orderId = paymentEntity.path("order_id").asText(null);
            String paymentId = paymentEntity.path("id").asText(null);

            if (orderId != null && !orderId.isBlank()) {
                paymentRepository.findByRazorpayOrderId(orderId).ifPresent(payment -> {
                    if (paymentId != null && !paymentId.isBlank()) {
                        payment.setRazorpayPaymentId(paymentId);
                    }
                    if ("payment.captured".equals(event) || "order.paid".equals(event)) {
                        payment.setStatus("ESCROW_HELD");
                    } else if ("payment.failed".equals(event)) {
                        payment.setStatus("FAILED");
                    }
                    paymentRepository.save(payment);
                });
            }
            return Map.of("received", true, "event", event);
        } catch (Exception e) {
            log.warn("Failed to parse Razorpay webhook payload: {}", e.getMessage());
            return Map.of("received", false);
        }
    }

    @Transactional
    public Invoice getOrCreateInvoiceForJob(Long jobId, Long actorUserId, String actorRole) {
        if (jobId == null) {
            throw new ValidationException(ErrorCodes.VALIDATION_ERROR, "Job ID is required");
        }
        Job job = jobRepository.findById(jobId)
                .orElseThrow(() -> new ResourceNotFoundException(ErrorCodes.JOB_NOT_FOUND, "Job not found: " + jobId));
        boolean isAdmin = actorRole != null && actorRole.toUpperCase().contains("ADMIN");
        boolean isOwner = actorUserId != null && actorUserId.equals(job.getOwnerId());
        if (!isAdmin && !isOwner) {
            throw new UnauthorizedException(ErrorCodes.AUTH_FORBIDDEN, "Not authorized to view invoice for this job");
        }
        BigDecimal subtotal = job.getTotalAmount() != null && job.getTotalAmount().compareTo(BigDecimal.ZERO) > 0
                ? job.getTotalAmount()
                : job.getLaborCharge().add(job.getPartsCharge()).max(new BigDecimal("100.00"));
        Long techId = job.getTechnicianId() != null ? job.getTechnicianId() : job.getOwnerId();
        return getOrCreateInvoice(jobId, job.getOwnerId(), techId, subtotal);
    }

    @Transactional
    public Invoice getOrCreateInvoice(Long jobId, Long ownerId, Long techId, BigDecimal subtotal) {
        return invoiceRepository.findByJobId(jobId).orElseGet(() -> {
            Map<String, BigDecimal> gst = gstService.calculateGstBreakdown(subtotal, true);
            Invoice inv = Invoice.builder()
                    .invoiceNumber(InvoiceNumberUtils.nextInvoiceNumber())
                    .jobId(jobId)
                    .ownerId(ownerId)
                    .technicianId(techId)
                    .subtotal(gst.get("subtotal"))
                    .totalGst(gst.get("totalGst"))
                    .grandTotal(gst.get("grandTotal"))
                    .build();
            if (inv == null) {
                throw new IllegalStateException("Failed to build invoice");
            }
            return invoiceRepository.save(inv);
        });
    }

    public String hmacSha256Hex(String data, String secret) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            byte[] raw = mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(raw.length * 2);
            for (byte b : raw) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new IllegalStateException("HMAC-SHA256 calculation failed", e);
        }
    }
}
