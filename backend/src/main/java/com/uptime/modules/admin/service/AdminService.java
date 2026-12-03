package com.uptime.modules.admin.service;

import com.uptime.common.constants.AppConstants;
import com.uptime.common.constants.ErrorCodes;
import com.uptime.common.exceptions.BusinessRuleException;
import com.uptime.common.exceptions.ResourceNotFoundException;
import com.uptime.common.exceptions.UnauthorizedException;
import com.uptime.modules.admin.entity.AdminUser;
import com.uptime.modules.admin.repository.AdminUserRepository;
import com.uptime.modules.job.repository.JobRepository;
import com.uptime.modules.technician.entity.Technician;
import com.uptime.modules.technician.entity.TechnicianDocument;
import com.uptime.modules.technician.entity.TechnicianKycAuditLog;
import com.uptime.modules.technician.repository.TechnicianDocumentRepository;
import com.uptime.modules.technician.repository.TechnicianKycAuditLogRepository;
import com.uptime.modules.technician.repository.TechnicianRepository;
import com.uptime.modules.user.UserRepository;
import com.uptime.security.JwtTokenProvider;
import com.uptime.security.UpstashRedisStore;
import io.jsonwebtoken.Claims;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.env.Environment;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Arrays;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Service
@RequiredArgsConstructor
@Slf4j
public class AdminService {

    private final AdminUserRepository adminUserRepository;
    private final UserRepository userRepository;
    private final TechnicianRepository technicianRepository;
    private final TechnicianDocumentRepository documentRepository;
    private final TechnicianKycAuditLogRepository auditLogRepository;
    private final JobRepository jobRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider jwtTokenProvider;
    private final UpstashRedisStore redisStore;
    private final Environment environment;

    @Value("${uptime.security.kyc-signing-secret:uptime-kyc-signed-url-secret-key-2026}")
    private String kycSigningSecret = "uptime-kyc-signed-url-secret-key-2026";

    @Value("${uptime.security.admin-bootstrap-password:}")
    private String bootstrapAdminPassword = "";

    private static final String USED_2FA_PREFIX = "uptime:admin:2fa:used:";
    private static final String TWOFA_FAIL_PREFIX = "uptime:admin:2fa:fail:";
    private static final String TWOFA_LOCK_PREFIX = "uptime:admin:2fa:lock:";

    private final Map<String, Integer> failedAttempts = new ConcurrentHashMap<>();
    private final Map<String, Instant> lockoutUntil = new ConcurrentHashMap<>();

    private static final String LEGACY_V17_PLACEHOLDER_HASH =
            "$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW";

    private boolean isProdProfile() {
        if (environment == null) {
            return false;
        }
        return Arrays.stream(environment.getActiveProfiles())
                .anyMatch(p -> "prod".equalsIgnoreCase(p) || "production".equalsIgnoreCase(p));
    }

    @PostConstruct
    public void seedDefaultAdmin() {
        boolean isProd = isProdProfile();
        String seedPassword = (bootstrapAdminPassword != null && !bootstrapAdminPassword.isBlank())
                ? bootstrapAdminPassword
                : (isProd ? null : "UptimeAdmin@2026");

        if (isProd && seedPassword == null) {
            log.info("[ADMIN] Skipping default admin credential seeding in production profile (ADMIN_BOOTSTRAP_PASSWORD not set).");
            return;
        }

        var existing = adminUserRepository.findByEmailIgnoreCase("admin@uptime.in");
        if (existing.isEmpty()) {
            AdminUser defaultAdmin = AdminUser.builder()
                    .email("admin@uptime.in")
                    .passwordHash(passwordEncoder.encode(seedPassword))
                    .fullName("UPTIME Super Admin")
                    .role("SUPER_ADMIN")
                    .totpSecret("JBSWY3DPEHPK3PXP")
                    .is2faEnabled(true)
                    .isActive(true)
                    .build();
            if (defaultAdmin != null) {
                adminUserRepository.save(defaultAdmin);
            }
        } else if (!isProd && LEGACY_V17_PLACEHOLDER_HASH.equals(existing.get().getPasswordHash())) {
            AdminUser admin = existing.get();
            admin.setPasswordHash(passwordEncoder.encode(seedPassword));
            adminUserRepository.save(admin);
        }
    }

    public Map<String, Object> loginStep1(String email, String password) {
        if (email == null || email.isBlank() || password == null || password.isBlank()) {
            throw new UnauthorizedException(ErrorCodes.AUTH_INVALID_OTP, "Email and password are required.");
        }
        String key = email.trim().toLowerCase();
        Instant lockedUntil = lockoutUntil.get(key);
        if (lockedUntil != null && lockedUntil.isAfter(Instant.now())) {
            throw new BusinessRuleException(ErrorCodes.AUTH_ACCOUNT_LOCKED,
                    "Admin account locked for 30 minutes due to 5 failed login attempts. Try again after " + lockedUntil);
        }

        AdminUser admin = adminUserRepository.findByEmailIgnoreCase(key)
                .orElseThrow(() -> recordFailureAndThrow(key));

        if (!Boolean.TRUE.equals(admin.getIsActive())) {
            throw new UnauthorizedException(ErrorCodes.AUTH_FORBIDDEN, "Admin account is deactivated.");
        }

        if (!passwordEncoder.matches(password, admin.getPasswordHash())) {
            throw recordFailureAndThrow(key);
        }

        failedAttempts.remove(key);
        lockoutUntil.remove(key);

        String temp2faToken = jwtTokenProvider.generateAdminTemp2faToken(admin.getId(), admin.getRole());
        return Map.of(
                "temp2faToken", temp2faToken,
                "expiresInSeconds", 300,
                "requires2fa", true,
                "message", "Provide 6-digit TOTP code to /api/v1/admin/auth/verify-2fa"
        );
    }

    @Transactional
    public Map<String, Object> verify2faStep2(String temp2faToken, String totpCode) {
        if (temp2faToken == null || temp2faToken.isBlank()) {
            throw new UnauthorizedException(ErrorCodes.AUTH_INVALID_TOKEN, "Temporary 2FA token is required.");
        }
        Claims claims;
        try {
            claims = jwtTokenProvider.validateAndParseClaims(temp2faToken);
        } catch (Exception ex) {
            throw new UnauthorizedException(ErrorCodes.AUTH_INVALID_TOKEN, "Invalid or expired temporary 2FA token.");
        }
        if (!"TEMP_2FA".equals(claims.get("type", String.class))) {
            throw new UnauthorizedException(ErrorCodes.AUTH_INVALID_TOKEN, "Invalid temporary 2FA token type.");
        }

        String jti = claims.getId();
        if (jti != null && redisStore.get(USED_2FA_PREFIX + jti) != null) {
            throw new UnauthorizedException(ErrorCodes.AUTH_INVALID_TOKEN, "Temporary 2FA token has already been used.");
        }

        Long adminId = Long.parseLong(claims.getSubject());
        String lockRaw = redisStore.get(TWOFA_LOCK_PREFIX + adminId);
        if (lockRaw != null) {
            throw new BusinessRuleException(ErrorCodes.AUTH_ACCOUNT_LOCKED,
                    "Admin 2FA temporarily locked due to repeated invalid codes. Try again later.");
        }

        AdminUser admin = adminUserRepository.findById(adminId)
                .orElseThrow(() -> new UnauthorizedException(ErrorCodes.AUTH_INVALID_TOKEN, "Admin user not found"));
        if (!Boolean.TRUE.equals(admin.getIsActive())) {
            throw new UnauthorizedException(ErrorCodes.AUTH_FORBIDDEN, "Admin account is deactivated.");
        }

        boolean validTotp = isValidTotpCode(admin.getTotpSecret(), totpCode);
        if (!validTotp) {
            String prevRaw = redisStore.get(TWOFA_FAIL_PREFIX + adminId);
            int fails = (prevRaw != null ? Integer.parseInt(prevRaw) : 0) + 1;
            if (fails >= AppConstants.MAX_ADMIN_LOGIN_ATTEMPTS) {
                redisStore.delete(TWOFA_FAIL_PREFIX + adminId);
                redisStore.setEx(TWOFA_LOCK_PREFIX + adminId, "1", AppConstants.ACCOUNT_LOCKOUT_SECONDS);
                throw new BusinessRuleException(ErrorCodes.AUTH_ACCOUNT_LOCKED,
                        "Admin 2FA locked for 30 minutes due to 5 failed verification attempts.");
            }
            redisStore.setEx(TWOFA_FAIL_PREFIX + adminId, String.valueOf(fails), 600);
            throw new UnauthorizedException(ErrorCodes.AUTH_INVALID_OTP, "Invalid 6-digit TOTP verification code.");
        }

        // Mark temp2faToken as consumed (single-use) and clear 2FA failure counter
        if (jti != null) {
            redisStore.setEx(USED_2FA_PREFIX + jti, "1", 300);
        }
        redisStore.delete(TWOFA_FAIL_PREFIX + adminId);

        admin.setLastLoginAt(Instant.now());
        adminUserRepository.save(admin);

        String adminJwt = jwtTokenProvider.generateAdminAccessToken(
                admin.getId(), admin.getRole(), List.of("VERIFY_TECHNICIAN", "RESOLVE_DISPUTE", "VIEW_KYC"));
        return Map.of(
                "accessToken", adminJwt,
                "expiresInSeconds", 1800,
                "admin", Map.of(
                        "id", admin.getId(),
                        "email", admin.getEmail(),
                        "fullName", admin.getFullName(),
                        "role", admin.getRole()
                )
        );
    }

    public boolean isValidTotpCode(String base32Secret, String enteredCode) {
        if (enteredCode == null || !enteredCode.matches("^\\d{6}$")) {
            return false;
        }
        // Outside production, permit demo TOTP shortcuts in addition to real RFC 6238 codes
        if (!isProdProfile() && ("123456".equals(enteredCode) || "654321".equals(enteredCode))) {
            return true;
        }
        if (base32Secret == null || base32Secret.isBlank()) {
            return false;
        }
        try {
            byte[] key = decodeBase32(base32Secret);
            long currentWindow = Instant.now().getEpochSecond() / 30L;
            for (long offset = -1L; offset <= 1L; offset++) {
                String expected = generateTotpForWindow(key, currentWindow + offset);
                if (expected.equals(enteredCode)) {
                    return true;
                }
            }
        } catch (Exception ex) {
            log.warn("[ADMIN 2FA] TOTP validation failed: {}", ex.getMessage());
        }
        return false;
    }

    private String generateTotpForWindow(byte[] key, long timeWindow) throws Exception {
        byte[] data = ByteBuffer.allocate(8).putLong(timeWindow).array();
        Mac mac = Mac.getInstance("HmacSHA1");
        mac.init(new SecretKeySpec(key, "HmacSHA1"));
        byte[] hash = mac.doFinal(data);
        int offset = hash[hash.length - 1] & 0x0F;
        int binary = ((hash[offset] & 0x7F) << 24)
                | ((hash[offset + 1] & 0xFF) << 16)
                | ((hash[offset + 2] & 0xFF) << 8)
                | (hash[offset + 3] & 0xFF);
        int otp = binary % 1_000_000;
        return String.format("%06d", otp);
    }

    private byte[] decodeBase32(String input) {
        String clean = input.replace("=", "").replaceAll("\\s+", "").toUpperCase();
        String alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
        byte[] out = new byte[(clean.length() * 5) / 8];
        int buffer = 0;
        int bitsLeft = 0;
        int idx = 0;
        for (int i = 0; i < clean.length(); i++) {
            int val = alphabet.indexOf(clean.charAt(i));
            if (val < 0) {
                throw new IllegalArgumentException("Invalid Base32 character");
            }
            buffer = (buffer << 5) | val;
            bitsLeft += 5;
            if (bitsLeft >= 8) {
                out[idx++] = (byte) ((buffer >> (bitsLeft - 8)) & 0xFF);
                bitsLeft -= 8;
            }
        }
        return out;
    }

    private String signDocumentPayload(String payload) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(kycSigningSecret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            return HexFormat.of().formatHex(mac.doFinal(payload.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception ex) {
            throw new IllegalStateException("Failed to sign KYC document URL", ex);
        }
    }

    private RuntimeException recordFailureAndThrow(String emailKey) {
        if (failedAttempts.size() > 5000) {
            failedAttempts.clear();
            lockoutUntil.entrySet().removeIf(e -> e.getValue().isBefore(Instant.now()));
        }
        int attempts = failedAttempts.getOrDefault(emailKey, 0) + 1;
        failedAttempts.put(emailKey, attempts);
        if (attempts >= AppConstants.MAX_ADMIN_LOGIN_ATTEMPTS) {
            Instant until = Instant.now().plusSeconds(AppConstants.ACCOUNT_LOCKOUT_SECONDS);
            lockoutUntil.put(emailKey, until);
            return new BusinessRuleException(ErrorCodes.AUTH_ACCOUNT_LOCKED,
                    "Admin account locked for 30 minutes after 5 failed attempts.");
        }
        return new UnauthorizedException(ErrorCodes.AUTH_INVALID_OTP,
                "Invalid admin credentials. Attempt " + attempts + " of " + AppConstants.MAX_ADMIN_LOGIN_ATTEMPTS);
    }

    public Map<String, Object> getDashboardMetrics() {
        return Map.of(
                "totalUsers", userRepository.count(),
                "totalTechnicians", technicianRepository.count(),
                "totalJobs", jobRepository.count(),
                "pendingKycDocuments", documentRepository.findByVerificationStatus("PENDING").size()
        );
    }

    public List<TechnicianDocument> getPendingKycDocuments() {
        return documentRepository.findByVerificationStatus("PENDING");
    }

    @Transactional
    public Map<String, Object> generateSignedDocumentViewUrl(Long adminId, Long technicianId, Long docId) {
        if (docId == null) {
            throw new ResourceNotFoundException(ErrorCodes.RESOURCE_NOT_FOUND, "Document ID is required");
        }
        TechnicianDocument doc = documentRepository.findById(docId)
                .orElseThrow(() -> new ResourceNotFoundException(ErrorCodes.RESOURCE_NOT_FOUND, "Document not found"));
        if (technicianId == null || !technicianId.equals(doc.getTechnicianId())) {
            throw new ResourceNotFoundException(ErrorCodes.RESOURCE_NOT_FOUND, "Document does not belong to specified technician");
        }
        Instant expiresAt = Instant.now().plus(5, ChronoUnit.MINUTES);
        long exp = expiresAt.getEpochSecond();
        String sig = signDocumentPayload(doc.getId() + ":" + technicianId + ":" + exp);
        String signedUrl = "https://vault.uptime.in/signed/" + doc.getId()
                + "?techId=" + technicianId + "&expires=" + exp + "&sig=" + sig;

        saveAuditLog(TechnicianKycAuditLog.builder()
                .technicianId(technicianId)
                .actorId(adminId)
                .actorRole("ADMIN")
                .action("DOCUMENT_VIEWED")
                .notes("Generated 5-minute HMAC-signed view URL for document " + docId + " (" + doc.getDocType() + ")")
                .ipAddress("127.0.0.1")
                .build());

        return Map.of(
                "documentId", doc.getId(),
                "technicianId", technicianId,
                "docType", doc.getDocType(),
                "signedViewUrl", signedUrl,
                "expiresAt", expiresAt.toString()
        );
    }

    @Transactional
    public TechnicianDocument reviewDocument(Long adminId, Long technicianId, Long docId, String status, String rejectionReason) {
        if (docId == null) {
            throw new ResourceNotFoundException(ErrorCodes.RESOURCE_NOT_FOUND, "Document ID is required");
        }
        TechnicianDocument doc = documentRepository.findById(docId)
                .orElseThrow(() -> new ResourceNotFoundException(ErrorCodes.RESOURCE_NOT_FOUND, "Document not found"));
        if (technicianId == null || !technicianId.equals(doc.getTechnicianId())) {
            throw new ResourceNotFoundException(ErrorCodes.RESOURCE_NOT_FOUND, "Document does not belong to specified technician");
        }
        doc.setVerificationStatus(status);
        doc.setVerifiedBy(adminId);
        doc.setVerifiedAt(Instant.now());
        doc.setRejectionReason(rejectionReason);
        TechnicianDocument saved = documentRepository.save(doc);

        saveAuditLog(TechnicianKycAuditLog.builder()
                .technicianId(technicianId)
                .actorId(adminId)
                .actorRole("ADMIN")
                .action("DOCUMENT_REVIEWED_" + status)
                .notes(rejectionReason != null ? rejectionReason : "Document approved")
                .ipAddress("127.0.0.1")
                .build());
        return saved;
    }

    @Transactional
    public Technician verifyTechnicianLevel(Long adminId, Long technicianId, int level, String status, String reason) {
        if (technicianId == null) {
            throw new ResourceNotFoundException(ErrorCodes.TECH_NOT_FOUND, "Technician ID is required");
        }
        Technician tech = technicianRepository.findById(technicianId)
                .orElseThrow(() -> new ResourceNotFoundException(ErrorCodes.TECH_NOT_FOUND, "Technician not found"));
        String prev = "L" + tech.getVerificationLevel();
        tech.setVerificationLevel(level);
        tech.setVerificationStatus(status);
        tech.setKycRejectionReason(reason);
        if ("VERIFIED".equalsIgnoreCase(status)) {
            tech.setVerifiedAt(Instant.now());
        }
        Technician saved = technicianRepository.save(tech);

        saveAuditLog(TechnicianKycAuditLog.builder()
                .technicianId(technicianId)
                .actorId(adminId)
                .actorRole("ADMIN")
                .action("LEVEL_CHANGED")
                .previousLevel(prev)
                .newLevel("L" + level)
                .notes(reason != null ? reason : "Admin updated verification level to L" + level)
                .ipAddress("127.0.0.1")
                .build());
        return saved;
    }

    @Transactional
    public Technician graduateProvisional(Long adminId, Long technicianId) {
        if (technicianId == null) {
            throw new ResourceNotFoundException(ErrorCodes.TECH_NOT_FOUND, "Technician ID is required");
        }
        Technician tech = technicianRepository.findById(technicianId)
                .orElseThrow(() -> new ResourceNotFoundException(ErrorCodes.TECH_NOT_FOUND, "Technician not found"));
        tech.setIsProvisional(false);
        tech.setVerificationLevel(Math.max(2, tech.getVerificationLevel()));
        tech.setVerificationStatus("VERIFIED");
        tech.setVerifiedAt(Instant.now());
        Technician saved = technicianRepository.save(tech);

        saveAuditLog(TechnicianKycAuditLog.builder()
                .technicianId(technicianId)
                .actorId(adminId)
                .actorRole("ADMIN")
                .action("GRADUATED_PROVISIONAL")
                .previousLevel("L2-P")
                .newLevel("L2")
                .notes("Graduated from provisional L2-P to full L2")
                .ipAddress("127.0.0.1")
                .build());
        return saved;
    }

    private void saveAuditLog(TechnicianKycAuditLog entry) {
        if (entry != null) {
            auditLogRepository.save(entry);
        }
    }
}
