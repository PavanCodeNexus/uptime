package com.uptime.modules.auth;

import com.uptime.common.constants.ErrorCodes;
import com.uptime.common.exceptions.BusinessRuleException;
import com.uptime.common.exceptions.UnauthorizedException;
import com.uptime.common.exceptions.ValidationException;
import com.uptime.common.utils.DateUtils;
import com.uptime.common.utils.PhoneUtils;
import com.uptime.modules.auth.dto.*;
import com.uptime.modules.notification.BrevoEmailService;
import com.uptime.modules.technician.entity.Technician;
import com.uptime.modules.technician.repository.TechnicianRepository;
import com.uptime.modules.user.User;
import com.uptime.modules.user.UserRepository;
import com.uptime.modules.user.UserService;
import com.uptime.modules.user.dto.UserDTO;
import com.uptime.security.JwtTokenProvider;
import com.uptime.security.UpstashRedisStore;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AuthService {

    private static final String REFRESH_PREFIX = "uptime:refresh:";
    private static final Set<String> ALLOWED_CONSUMER_ROLES = Set.of("OWNER", "TECHNICIAN");

    @Value("${uptime.jwt.refresh-ttl-days:30}")
    private long refreshTtlDays = 30L;

    private final OTPService otpService;
    private final UserRepository userRepository;
    private final TechnicianRepository technicianRepository;
    private final JwtTokenProvider jwtTokenProvider;
    private final UpstashRedisStore redisStore;
    private final BrevoEmailService emailService;

    public void sendOtp(OTPRequest req) {
        otpService.sendOTP(req.getPhone(), req.getPurpose());
    }

    @Transactional
    public AuthResponse verifyOtp(OTPVerifyRequest req) {
        String role = normalizeConsumerRole(req.getUserType());
        String phone = PhoneUtils.normalizePhone(req.getPhone());
        otpService.verifyOTP(phone, req.getOtp());

        boolean isNew = false;
        User user = userRepository.findByPhone(phone).orElse(null);
        if (user == null) {
            isNew = true;
            user = User.builder()
                    .fullName("UPTIME User " + phone.substring(phone.length() - 4))
                    .phone(phone)
                    .phoneVerified(true)
                    .userType(role)
                    .industryPreference("INDUSTRIAL")
                    .referralCode("UPT-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase())
                    .lastLoginAt(Instant.now())
                    .build();
            if (user == null) {
                throw new IllegalStateException("Failed to construct user");
            }
            user = userRepository.save(user);

            if ("TECHNICIAN".equals(role)) {
                ensureTechnicianRecord(user);
            }
        } else {
            user.setPhoneVerified(true);
            user.setLastLoginAt(Instant.now());
            user = userRepository.save(user);
        }

        emailService.sendLoginEmail(user.getEmail(), user.getFullName(), user.getUserType());
        return issueTokens(user, isNew);
    }

    @Transactional
    public AuthResponse signup(SignupRequest req) {
        if (req.getDateOfBirth() != null && !DateUtils.isAdult(req.getDateOfBirth())) {
            throw new ValidationException(ErrorCodes.KYC_UNDERAGE, "User must be 18 years or older");
        }
        String role = normalizeConsumerRole(req.getUserType());
        String phone = PhoneUtils.normalizePhone(req.getPhone());
        otpService.verifyOTP(phone, req.getOtp());

        User existing = userRepository.findByPhone(phone).orElse(null);
        if (existing != null && existing.getUserType() != null && !existing.getUserType().equalsIgnoreCase(role)) {
            throw new BusinessRuleException(
                    ErrorCodes.VALIDATION_ERROR,
                    "Phone number is already registered with role " + existing.getUserType(),
                    HttpStatus.CONFLICT);
        }

        User user = existing != null ? existing : new User();
        user.setPhone(phone);
        user.setFullName(req.getFullName().trim());
        user.setEmail(req.getEmail());
        user.setPhoneVerified(true);
        if (existing == null) {
            user.setUserType(role);
        }
        user.setIndustryPreference(req.getIndustryPreference() != null ? req.getIndustryPreference() : "INDUSTRIAL");
        user.setDateOfBirth(req.getDateOfBirth());
        if (user.getReferralCode() == null) {
            user.setReferralCode("UPT-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        }
        user.setLastLoginAt(Instant.now());
        user = userRepository.save(user);

        if ("TECHNICIAN".equals(user.getUserType())) {
            ensureTechnicianRecord(user);
        }

        emailService.sendLoginEmail(user.getEmail(), user.getFullName(), user.getUserType());
        return issueTokens(user, existing == null);
    }

    public static String normalizeConsumerRole(String requestedRole) {
        if (requestedRole == null || requestedRole.isBlank()) {
            return "OWNER";
        }
        String upper = requestedRole.trim().toUpperCase();
        if (!ALLOWED_CONSUMER_ROLES.contains(upper)) {
            throw new ValidationException(
                    ErrorCodes.VALIDATION_ERROR,
                    "Invalid userType '" + requestedRole + "'. Only OWNER or TECHNICIAN registration is allowed.");
        }
        return upper;
    }

    @Transactional(readOnly = true)
    public AuthResponse refreshToken(RefreshTokenRequest req) {
        String userIdRaw = redisStore.getAndDelete(REFRESH_PREFIX + req.getRefreshToken());
        if (userIdRaw == null) {
            throw new UnauthorizedException(ErrorCodes.AUTH_INVALID_TOKEN, "Invalid or expired refresh token");
        }
        Long userId = Long.parseLong(userIdRaw);
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new UnauthorizedException(ErrorCodes.AUTH_INVALID_TOKEN, "User not found"));
        return issueTokens(user, false);
    }

    public void logout(String refreshToken) {
        if (refreshToken != null && !refreshToken.isBlank()) {
            redisStore.delete(REFRESH_PREFIX + refreshToken);
        }
    }

    @Transactional(readOnly = true)
    public UserDTO getMe(Long userId) {
        if (userId == null) {
            throw new UnauthorizedException(ErrorCodes.AUTH_INVALID_TOKEN, "User not authenticated");
        }
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new UnauthorizedException(ErrorCodes.AUTH_INVALID_TOKEN, "User not found"));
        return UserService.toDTO(user);
    }

    private void ensureTechnicianRecord(User user) {
        if (technicianRepository.findByUserId(user.getId()).isEmpty()) {
            Technician tech = Technician.builder()
                    .userId(user.getId())
                    .fullName(user.getFullName())
                    .phone(user.getPhone())
                    .industryType(user.getIndustryPreference() != null ? user.getIndustryPreference() : "INDUSTRIAL")
                    .verificationLevel(0)
                    .kycStatus("NOT_STARTED")
                    .verificationStatus("PENDING")
                    .isOnline(false)
                    .isAvailable(false)
                    .isFatigueRestricted(false)
                    .build();
            if (tech != null) {
                technicianRepository.save(tech);
            }
        }
    }

    private AuthResponse issueTokens(User user, boolean isNew) {
        String accessToken = jwtTokenProvider.generateConsumerAccessToken(
                user.getId(), user.getUserType(), user.getIndustryPreference());
        String refreshToken = UUID.randomUUID().toString();
        long refreshTtlSeconds = Math.max(1L, refreshTtlDays) * 24L * 60L * 60L;
        redisStore.setEx(REFRESH_PREFIX + refreshToken, String.valueOf(user.getId()), refreshTtlSeconds);

        return AuthResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .tokenType("Bearer")
                .expiresIn(86400)
                .isNewUser(isNew)
                .user(UserService.toDTO(user))
                .build();
    }
}
