package com.uptime.modules.auth;

import com.uptime.common.utils.OTPUtils;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

@Component
@Profile({"prod", "production"})
@Slf4j
public class ProdSmsOtpProvider implements OtpProvider {

    private final TwoFactorSmsClient twoFactorSmsClient;

    public ProdSmsOtpProvider(TwoFactorSmsClient twoFactorSmsClient) {
        this.twoFactorSmsClient = twoFactorSmsClient;
    }

    @Override
    public String generateAndSendOtp(String phone, String purpose) {
        String otp = OTPUtils.generateSixDigitOtp();
        boolean sent = twoFactorSmsClient.sendOtp(phone, otp);
        log.info("[PROD SMS GATEWAY] Dispatched OTP to phone ending in {} (sent={})",
                phone.length() >= 4 ? phone.substring(phone.length() - 4) : "XXXX", sent);
        return otp;
    }
}
