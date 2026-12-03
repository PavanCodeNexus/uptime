package com.uptime.modules.auth;

import com.uptime.common.constants.ErrorCodes;
import com.uptime.common.exceptions.BusinessRuleException;
import com.uptime.common.utils.OTPUtils;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

@Component
@Profile({"prod", "production"})
@Slf4j
public class ProdSmsOtpProvider implements OtpProvider {

    private final TwilioSmsClient twilioSmsClient;
    private final TwoFactorSmsClient twoFactorSmsClient;

    public ProdSmsOtpProvider(TwilioSmsClient twilioSmsClient, TwoFactorSmsClient twoFactorSmsClient) {
        this.twilioSmsClient = twilioSmsClient;
        this.twoFactorSmsClient = twoFactorSmsClient;
    }

    @Override
    public String generateAndSendOtp(String phone, String purpose) {
        String otp = OTPUtils.generateSixDigitOtp();
        String suffix = phone.length() >= 4 ? phone.substring(phone.length() - 4) : "XXXX";

        boolean sent = false;
        if (twilioSmsClient.isConfigured()) {
            sent = twilioSmsClient.sendOtpSms(phone, otp);
        }
        if (!sent && twoFactorSmsClient.isConfigured()) {
            sent = twoFactorSmsClient.sendOtp(phone, otp);
        }
        log.info("[PROD SMS GATEWAY] Dispatched OTP to phone ending in {} (sent={})", suffix, sent);
        if (!sent) {
            throw new BusinessRuleException(
                    ErrorCodes.SERVER_ERROR,
                    "SMS delivery provider is currently unavailable. Please retry shortly.",
                    HttpStatus.SERVICE_UNAVAILABLE);
        }
        return otp;
    }
}
