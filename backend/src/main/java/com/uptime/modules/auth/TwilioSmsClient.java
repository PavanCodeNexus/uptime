package com.uptime.modules.auth;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

/**
 * Twilio Programmable SMS client for real text SMS OTP delivery (works on Twilio Free Trial
 * to verified numbers without requiring Indian TRAI DLT registration).
 */
@Component
@Slf4j
public class TwilioSmsClient {

    private final String accountSid;
    private final String authToken;
    private final String fromNumber;

    public TwilioSmsClient(
            @Value("${TWILIO_ACCOUNT_SID:}") String accountSid,
            @Value("${TWILIO_AUTH_TOKEN:}") String authToken,
            @Value("${TWILIO_FROM_NUMBER:}") String fromNumber) {
        this.accountSid = accountSid != null ? accountSid.trim() : "";
        this.authToken = authToken != null ? authToken.trim() : "";
        this.fromNumber = fromNumber != null ? fromNumber.trim() : "";
    }

    public boolean isConfigured() {
        return !accountSid.isBlank() && !authToken.isBlank() && !fromNumber.isBlank();
    }

    public boolean sendOtpSms(String phone, String otp) {
        if (!isConfigured()) {
            return false;
        }
        String e164To = toIndianE164(phone);
        String masked = e164To.length() >= 4 ? "******" + e164To.substring(e164To.length() - 4) : "****";

        HttpURLConnection conn = null;
        try {
            URL url = new URL("https://api.twilio.com/2010-04-01/Accounts/" + accountSid + "/Messages.json");
            conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setDoOutput(true);
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(10000);

            String basicAuth = Base64.getEncoder()
                    .encodeToString((accountSid + ":" + authToken).getBytes(StandardCharsets.UTF_8));
            conn.setRequestProperty("Authorization", "Basic " + basicAuth);
            conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");

            String smsBody = "UPTIME Verification Code: " + otp + ". Valid for 10 minutes. Do not share this OTP.";
            String form = "To=" + URLEncoder.encode(e164To, StandardCharsets.UTF_8)
                    + "&From=" + URLEncoder.encode(fromNumber, StandardCharsets.UTF_8)
                    + "&Body=" + URLEncoder.encode(smsBody, StandardCharsets.UTF_8);

            try (OutputStream os = conn.getOutputStream()) {
                os.write(form.getBytes(StandardCharsets.UTF_8));
            }

            int status = conn.getResponseCode();
            InputStream stream = status >= 200 && status < 300 ? conn.getInputStream() : conn.getErrorStream();
            String respBody = stream != null ? new String(stream.readAllBytes(), StandardCharsets.UTF_8) : "";

            if (status >= 200 && status < 300) {
                log.info("[TWILIO SMS] Text OTP SMS dispatched successfully to {}", masked);
                return true;
            }
            log.error("[TWILIO SMS] Failed to send SMS to {} (HTTP {}): {}", masked, status, respBody);
            return false;
        } catch (Exception ex) {
            log.error("[TWILIO SMS] Exception sending SMS to {}: {}", masked, ex.getMessage());
            return false;
        } finally {
            if (conn != null) {
                conn.disconnect();
            }
        }
    }

    private String toIndianE164(String raw) {
        if (raw == null) return "";
        String trimmed = raw.trim();
        if (trimmed.startsWith("+")) return trimmed;
        String digits = trimmed.replaceAll("\\D", "");
        if (digits.length() == 10) return "+91" + digits;
        if (digits.length() == 12 && digits.startsWith("91")) return "+" + digits;
        return "+" + digits;
    }
}
