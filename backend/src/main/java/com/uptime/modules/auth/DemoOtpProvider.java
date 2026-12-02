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

    private final TwilioSmsClient twilioSmsClient;
    private final TwoFactorSmsClient twoFactorSmsClient;

    public DemoOtpProvider(TwilioSmsClient twilioSmsClient, TwoFactorSmsClient twoFactorSmsClient) {
        this.twilioSmsClient = twilioSmsClient;
        this.twoFactorSmsClient = twoFactorSmsClient;
    }

    @Override
    public String generateAndSendOtp(String phone, String purpose) {
        if (AppConstants.SEEDED_DEMO_PHONES.contains(phone)) {
            log.info("[DEMO SEEDED OTP] Phone={} Purpose={} OTP=123456", phone, purpose);
            return "123456";
        }
        String suffix = phone.length() >= 4 ? phone.substring(phone.length() - 4) : "XXXX";
        String otp = OTPUtils.generateSixDigitOtp();

        // 1. Prefer Twilio Programmable SMS for real Text SMS (works on Twilio Free Trial without DLT)
        if (twilioSmsClient.isConfigured() && twilioSmsClient.sendOtpSms(phone, otp)) {
            log.info("[DEMO LIVE TWILIO SMS OTP] Dispatched real Text SMS OTP to phone ending in {}", suffix);
            return otp;
        }
        // 2. Fallback to 2Factor.in OTP gateway
        if (twoFactorSmsClient.isConfigured() && twoFactorSmsClient.sendOtp(phone, otp)) {
            log.info("[DEMO LIVE 2FACTOR OTP] Dispatched real OTP to phone ending in {}", suffix);
            return otp;
        }

        log.warn("[DEMO OTP FALLBACK] No live SMS gateway succeeded for phone ending in {}; falling back to local dev OTP 123456", suffix);
        return "123456";
    }
}
