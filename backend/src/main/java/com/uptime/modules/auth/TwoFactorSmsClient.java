package com.uptime.modules.auth;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@Component
@Slf4j
public class TwoFactorSmsClient {

    private final String apiKey;
    private final String smsTemplate;

    public TwoFactorSmsClient(
            @Value("${TWOFACTOR_API_KEY:}") String apiKey,
            @Value("${TWOFACTOR_SMS_TEMPLATE:OTP1}") String smsTemplate) {
        this.apiKey = apiKey != null ? apiKey.trim() : "";
        this.smsTemplate = smsTemplate != null ? smsTemplate.trim() : "";
    }

    public boolean isConfigured() {
        return !apiKey.isBlank();
    }

    public boolean sendOtp(String phone, String otp) {
        if (!isConfigured()) {
            log.warn("[2FACTOR SMS] TWOFACTOR_API_KEY is not configured; skipping live SMS dispatch.");
            return false;
        }

        String masked = phone != null && phone.length() >= 4
                ? "******" + phone.substring(phone.length() - 4)
                : "****";

        HttpURLConnection conn = null;
        try {
            String encodedPhone = URLEncoder.encode(phone, StandardCharsets.UTF_8);
            String encodedOtp = URLEncoder.encode(otp, StandardCharsets.UTF_8);
            String endpoint = "https://2factor.in/API/V1/" + apiKey + "/SMS/" + encodedPhone + "/" + encodedOtp;
            if (!smsTemplate.isBlank()) {
                endpoint += "/" + URLEncoder.encode(smsTemplate, StandardCharsets.UTF_8);
            }
            URL url = new URL(endpoint);

            conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(10000);

            int status = conn.getResponseCode();
            InputStream stream = status >= 200 && status < 300 ? conn.getInputStream() : conn.getErrorStream();
            String body = stream != null ? new String(stream.readAllBytes(), StandardCharsets.UTF_8) : "";

            if (status >= 200 && status < 300 && body.contains("\"Success\"")) {
                log.info("[2FACTOR SMS] OTP dispatched successfully to {}", masked);
                return true;
            }
            log.error("[2FACTOR SMS] Failed to dispatch OTP to {} (HTTP {}): {}", masked, status, body);
            return false;
        } catch (Exception ex) {
            log.error("[2FACTOR SMS] Exception dispatching OTP to {}: {}", masked, ex.getMessage());
            return false;
        } finally {
            if (conn != null) {
                conn.disconnect();
            }
        }
    }
}
