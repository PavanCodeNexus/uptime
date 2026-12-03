package com.uptime.modules.auth;

import com.uptime.common.constants.AppConstants;
import com.uptime.common.constants.ErrorCodes;
import com.uptime.common.exceptions.BusinessRuleException;
import com.uptime.common.exceptions.UnauthorizedException;
import com.uptime.common.exceptions.ValidationException;
import com.uptime.common.utils.PhoneUtils;
import com.uptime.security.UpstashRedisStore;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;

@Service
public class OTPService {

    private static final String OTP_PREFIX = "uptime:otp:";
    private static final String LOCKOUT_PREFIX = "uptime:lockout:";
    private static final String COOLDOWN_PREFIX = "uptime:otp:cooldown:";
    private static final long OTP_COOLDOWN_SECONDS = 30L;

    private final OtpProvider otpProvider;
    private final PasswordEncoder passwordEncoder;
    private final UpstashRedisStore redisStore;

    @Autowired
    public OTPService(OtpProvider otpProvider, PasswordEncoder passwordEncoder, UpstashRedisStore redisStore) {
        this.otpProvider = otpProvider;
        this.passwordEncoder = passwordEncoder;
        this.redisStore = redisStore;
    }

    public OTPService(OtpProvider otpProvider, PasswordEncoder passwordEncoder) {
        this(otpProvider, passwordEncoder, UpstashRedisStore.localOnly());
    }

    public void sendOTP(String rawPhone, String purpose) {
        String phone = PhoneUtils.normalizePhone(rawPhone);
        if (!PhoneUtils.isValidIndianMobile(phone)) {
            throw new ValidationException(ErrorCodes.VALIDATION_ERROR, "Invalid Indian mobile number format");
        }
        checkLockout(phone);
        if (redisStore.get(COOLDOWN_PREFIX + phone) != null) {
            throw new BusinessRuleException(
                    ErrorCodes.VALIDATION_ERROR,
                    "Please wait 30 seconds before requesting another OTP.",
                    org.springframework.http.HttpStatus.TOO_MANY_REQUESTS);
        }

        String plainOtp = otpProvider.generateAndSendOtp(phone, purpose != null ? purpose : "LOGIN");
        String hash = passwordEncoder.encode(plainOtp);
        Instant expiresAt = Instant.now().plusSeconds(AppConstants.OTP_TTL_SECONDS);
        redisStore.setEx(OTP_PREFIX + phone, encodeRecord(hash, 0, expiresAt), AppConstants.OTP_TTL_SECONDS);
        redisStore.setEx(COOLDOWN_PREFIX + phone, "1", OTP_COOLDOWN_SECONDS);
    }

    public boolean verifyOTP(String rawPhone, String enteredOtp) {
        String phone = PhoneUtils.normalizePhone(rawPhone);
        checkLockout(phone);

        OtpRecord record = decodeRecord(redisStore.get(OTP_PREFIX + phone));
        if (record == null || Instant.now().isAfter(record.expiresAt())) {
            redisStore.delete(OTP_PREFIX + phone);
            throw new UnauthorizedException(ErrorCodes.AUTH_OTP_EXPIRED, "OTP has expired or was not requested");
        }

        if (!passwordEncoder.matches(enteredOtp, record.bcryptHash())) {
            int attempts = record.attempts() + 1;
            if (attempts >= AppConstants.MAX_OTP_ATTEMPTS) {
                redisStore.delete(OTP_PREFIX + phone);
                Instant lockedUntil = Instant.now().plusSeconds(AppConstants.ACCOUNT_LOCKOUT_SECONDS);
                redisStore.setEx(LOCKOUT_PREFIX + phone, String.valueOf(lockedUntil.toEpochMilli()), AppConstants.ACCOUNT_LOCKOUT_SECONDS);
                throw new BusinessRuleException(
                        ErrorCodes.AUTH_ACCOUNT_LOCKED,
                        "Account locked for 30 minutes due to 3 failed OTP attempts");
            }
            long remainingTtl = Math.max(1L, Duration.between(Instant.now(), record.expiresAt()).getSeconds());
            redisStore.setEx(OTP_PREFIX + phone, encodeRecord(record.bcryptHash(), attempts, record.expiresAt()), remainingTtl);
            throw new UnauthorizedException(ErrorCodes.AUTH_INVALID_OTP, "Invalid OTP code");
        }

        // Single-use atomic consumption: prevent concurrent OTP replay
        String consumed = redisStore.getAndDelete(OTP_PREFIX + phone);
        if (consumed == null) {
            throw new UnauthorizedException(ErrorCodes.AUTH_OTP_EXPIRED, "OTP has already been used or expired");
        }
        return true;
    }

    private void checkLockout(String phone) {
        String raw = redisStore.get(LOCKOUT_PREFIX + phone);
        if (raw != null) {
            try {
                Instant lockedUntil = Instant.ofEpochMilli(Long.parseLong(raw));
                if (Instant.now().isBefore(lockedUntil)) {
                    throw new BusinessRuleException(
                            ErrorCodes.AUTH_ACCOUNT_LOCKED,
                            "Account is temporarily locked. Try again after " + lockedUntil);
                }
            } catch (NumberFormatException ignored) {
                // malformed entry; clear it below
            }
            redisStore.delete(LOCKOUT_PREFIX + phone);
        }
    }

    private String encodeRecord(String bcryptHash, int attempts, Instant expiresAt) {
        return attempts + "|" + expiresAt.toEpochMilli() + "|" + bcryptHash;
    }

    private OtpRecord decodeRecord(String raw) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        String[] parts = raw.split("\\|", 3);
        if (parts.length != 3) {
            return null;
        }
        try {
            int attempts = Integer.parseInt(parts[0]);
            Instant expiresAt = Instant.ofEpochMilli(Long.parseLong(parts[1]));
            return new OtpRecord(parts[2], attempts, expiresAt);
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    private record OtpRecord(String bcryptHash, int attempts, Instant expiresAt) {}
}
