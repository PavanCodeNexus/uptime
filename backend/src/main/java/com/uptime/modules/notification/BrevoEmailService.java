package com.uptime.modules.notification;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

/**
 * Brevo (Sendinblue) REST v3 transactional email service for login alerts,
 * job booking confirmations (with Arrival OTP), and GST invoice notifications.
 */
@Service
@Slf4j
public class BrevoEmailService {

    private static final String BREVO_SEND_URL = "https://api.brevo.com/v3/smtp/email";

    private final String apiKey;
    private final String fromEmail;
    private final ObjectMapper objectMapper;

    @Autowired
    public BrevoEmailService(
            @Value("${BREVO_API_KEY:}") String apiKey,
            @Value("${MAIL_FROM:noreply@uptime.in}") String fromEmail,
            ObjectMapper objectMapper) {
        this.apiKey = apiKey != null ? apiKey.trim() : "";
        this.fromEmail = (fromEmail != null && !fromEmail.isBlank()) ? fromEmail.trim() : "noreply@uptime.in";
        this.objectMapper = objectMapper != null ? objectMapper : new ObjectMapper();
    }

    public boolean isConfigured() {
        return !apiKey.isBlank();
    }

    public boolean sendLoginEmail(String toEmail, String fullName, String role) {
        if (toEmail == null || !toEmail.contains("@")) {
            return false;
        }
        String safeName = (fullName != null && !fullName.isBlank()) ? escapeHtml(fullName) : "UPTIME User";
        String subject = "UPTIME — New Sign-In Confirmed";
        String html = """
                <div style="font-family:Arial,sans-serif;max-width:560px;margin:auto;padding:24px;border:1px solid #e2e8f0;border-radius:12px;">
                  <h2 style="color:#1E40AF;margin:0 0 8px;">UPTIME — Downtime ends here.</h2>
                  <p style="color:#334155;">Hello <strong>%s</strong>,</p>
                  <p style="color:#334155;">Your <strong>%s</strong> account signed in successfully at <code>%s</code>.</p>
                  <p style="color:#64748b;font-size:12px;">If you did not initiate this sign-in, please contact UPTIME Security immediately.</p>
                </div>
                """.formatted(safeName, escapeHtml(role != null ? role : "OWNER"), Instant.now().toString());
        CompletableFuture.runAsync(() -> sendEmail(toEmail, safeName, subject, html));
        return true;
    }

    public boolean sendBookingConfirmationEmail(
            String toEmail,
            String fullName,
            String jobNumber,
            String equipment,
            String arrivalOtp,
            String costRange) {
        if (toEmail == null || !toEmail.contains("@")) {
            return false;
        }
        String safeName = (fullName != null && !fullName.isBlank()) ? escapeHtml(fullName) : "Customer";
        String subject = "UPTIME Booking Confirmed — " + jobNumber;
        String html = """
                <div style="font-family:Arial,sans-serif;max-width:560px;margin:auto;padding:24px;border:1px solid #e2e8f0;border-radius:12px;">
                  <h2 style="color:#1E40AF;margin:0 0 8px;">UPTIME Dispatch Confirmed</h2>
                  <p style="color:#334155;">Hello <strong>%s</strong>, your repair request has been logged.</p>
                  <table style="width:100%%;border-collapse:collapse;margin:14px 0;font-size:14px;">
                    <tr><td style="padding:6px 0;color:#64748b;">Job ID</td><td style="padding:6px 0;font-weight:bold;">%s</td></tr>
                    <tr><td style="padding:6px 0;color:#64748b;">Equipment</td><td style="padding:6px 0;font-weight:bold;">%s</td></tr>
                    <tr><td style="padding:6px 0;color:#64748b;">Estimated Cost</td><td style="padding:6px 0;font-weight:bold;">%s</td></tr>
                    <tr><td style="padding:6px 0;color:#64748b;">On-Site Arrival OTP</td><td style="padding:6px 0;font-weight:bold;color:#EA580C;font-size:18px;letter-spacing:2px;">%s</td></tr>
                  </table>
                  <p style="color:#64748b;font-size:12px;">Share the Arrival OTP ONLY when your verified UPTIME specialist physically arrives on-site.</p>
                </div>
                """.formatted(safeName, escapeHtml(jobNumber), escapeHtml(equipment), escapeHtml(costRange), escapeHtml(arrivalOtp));
        CompletableFuture.runAsync(() -> sendEmail(toEmail, safeName, subject, html));
        return true;
    }

    public boolean sendEmail(String toEmail, String toName, String subject, String htmlContent) {
        if (!isConfigured()) {
            log.info("[BREVO EMAIL] BREVO_API_KEY not configured; skipped email '{}' to {}", subject, maskEmail(toEmail));
            return false;
        }

        HttpURLConnection conn = null;
        try {
            URL url = new URL(BREVO_SEND_URL);
            conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setDoOutput(true);
            conn.setConnectTimeout(8000);
            conn.setReadTimeout(8000);
            conn.setRequestProperty("api-key", apiKey);
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setRequestProperty("accept", "application/json");

            Map<String, Object> body = Map.of(
                    "sender", Map.of("name", "UPTIME Platform", "email", fromEmail),
                    "to", List.of(Map.of("email", toEmail, "name", toName != null ? toName : "User")),
                    "subject", subject,
                    "htmlContent", htmlContent
            );

            byte[] payload = objectMapper.writeValueAsBytes(body);
            try (OutputStream os = conn.getOutputStream()) {
                os.write(payload);
            }

            int status = conn.getResponseCode();
            InputStream stream = status >= 200 && status < 300 ? conn.getInputStream() : conn.getErrorStream();
            String resp = stream != null ? new String(stream.readAllBytes(), StandardCharsets.UTF_8) : "";

            if (status >= 200 && status < 300) {
                log.info("[BREVO EMAIL] Sent '{}' to {} (HTTP {})", subject, maskEmail(toEmail), status);
                return true;
            }
            log.error("[BREVO EMAIL] Failed to send '{}' to {} (HTTP {}): {}", subject, maskEmail(toEmail), status, resp);
            return false;
        } catch (Exception ex) {
            log.warn("[BREVO EMAIL] Exception sending '{}' to {}: {}", subject, maskEmail(toEmail), ex.getMessage());
            return false;
        } finally {
            if (conn != null) {
                conn.disconnect();
            }
        }
    }

    private String maskEmail(String email) {
        if (email == null || !email.contains("@")) return "***";
        String[] parts = email.split("@", 2);
        String user = parts[0];
        String prefix = user.length() <= 2 ? "*" : user.substring(0, 2) + "***";
        return prefix + "@" + parts[1];
    }

    private String escapeHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
}
