package com.uptime.modules.auth;

import com.uptime.common.constants.AppConstants;
import com.uptime.common.utils.OTPUtils;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

@Component
@Profile("demo")
@Slf4j
public class DemoOtpProvider implements OtpProvider {

    private final TwoFactorSmsClient twoFactorSmsClient;

    public DemoOtpProvider(TwoFactorSmsClient twoFactorSmsClient) {
        this.twoFactorSmsClient = twoFactorSmsClient;
    }

    @Override
    public String generateAndSendOtp(String phone, String purpose) {
        if (AppConstants.SEEDED_DEMO_PHONES.contains(phone)) {
            log.info("[DEMO SEEDED OTP] Phone={} Purpose={} OTP=123456", phone, purpose);
            return "123456";
        }
        if (twoFactorSmsClient.isConfigured()) {
            String otp = OTPUtils.generateSixDigitOtp();
            boolean sent = twoFactorSmsClient.sendOtp(phone, otp);
            if (sent) {
                log.info("[DEMO LIVE 2FACTOR OTP] Dispatched real SMS OTP to phone ending in {}",
                        phone.length() >= 4 ? phone.substring(phone.length() - 4) : "XXXX");
                return otp;
            }
            log.warn("[DEMO OTP FALLBACK] 2Factor SMS failed for phone ending in {}; falling back to local dev OTP 123456",
                    phone.length() >= 4 ? phone.substring(phone.length() - 4) : "XXXX");
        }
        log.info("[DEMO LOCAL OTP] Phone={} Purpose={} OTP=123456", phone, purpose);
        return "123456";
    }
}
