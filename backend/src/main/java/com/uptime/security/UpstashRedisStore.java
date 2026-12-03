package com.uptime.security;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Lightweight Upstash Redis REST client for distributed security state
 * (OTP hashes, brute-force lockouts, and refresh tokens) with automatic
 * TTL-aware in-memory fallback for offline/unit-test environments.
 */
@Component
@Slf4j
public class UpstashRedisStore {

    private final String restUrl;
    private final String restToken;
    private final ObjectMapper objectMapper;
    private final Map<String, LocalEntry> localFallback = new ConcurrentHashMap<>();

    @Autowired
    public UpstashRedisStore(
            @Value("${UPSTASH_REDIS_REST_URL:${UPSTASH_REDIS_URL:}}") String restUrl,
            @Value("${UPSTASH_REDIS_REST_TOKEN:${UPSTASH_REDIS_TOKEN:}}") String restToken,
            ObjectMapper objectMapper) {
        this.restUrl = restUrl != null ? restUrl.trim() : "";
        this.restToken = restToken != null ? restToken.trim() : "";
        this.objectMapper = objectMapper != null ? objectMapper : new ObjectMapper();
        if (isConfigured()) {
            log.info("[REDIS] Upstash Redis REST store enabled for OTP, lockouts, and refresh tokens");
        } else {
            log.info("[REDIS] UPSTASH_REDIS_REST_URL not set; using local TTL-aware in-memory fallback");
        }
    }

    public static UpstashRedisStore localOnly() {
        return new UpstashRedisStore("", "", new ObjectMapper());
    }

    public boolean isConfigured() {
        return !restUrl.isBlank() && !restToken.isBlank()
                && (restUrl.startsWith("https://") || restUrl.startsWith("http://"));
    }

    public void setEx(String key, String value, long ttlSeconds) {
        long safeTtl = Math.max(1L, ttlSeconds);
        if (isConfigured()) {
            JsonNode res = executeCommand(List.of("SET", key, value, "EX", String.valueOf(safeTtl)));
            if (res != null && "OK".equalsIgnoreCase(res.path("result").asText())) {
                return;
            }
        }
        localFallback.put(key, new LocalEntry(value, Instant.now().plusSeconds(safeTtl)));
    }

    public String get(String key) {
        if (isConfigured()) {
            JsonNode res = executeCommand(List.of("GET", key));
            if (res != null && res.has("result")) {
                JsonNode node = res.get("result");
                return node == null || node.isNull() ? null : node.asText();
            }
        }
        LocalEntry entry = localFallback.get(key);
        if (entry == null) {
            return null;
        }
        if (Instant.now().isAfter(entry.expiresAt())) {
            localFallback.remove(key);
            return null;
        }
        return entry.value();
    }

    public void delete(String key) {
        if (isConfigured()) {
            executeCommand(List.of("DEL", key));
        }
        localFallback.remove(key);
    }

    public String getAndDelete(String key) {
        if (isConfigured()) {
            JsonNode res = executeCommand(List.of("GETDEL", key));
            if (res != null && res.has("result")) {
                localFallback.remove(key);
                JsonNode node = res.get("result");
                return node == null || node.isNull() ? null : node.asText();
            }
        }
        LocalEntry entry = localFallback.remove(key);
        if (entry == null || Instant.now().isAfter(entry.expiresAt())) {
            return null;
        }
        return entry.value();
    }

    private JsonNode executeCommand(List<String> command) {
        HttpURLConnection conn = null;
        try {
            URL url = new URL(restUrl);
            conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setDoOutput(true);
            conn.setConnectTimeout(5000);
            conn.setReadTimeout(5000);
            conn.setRequestProperty("Authorization", "Bearer " + restToken);
            conn.setRequestProperty("Content-Type", "application/json");

            byte[] payload = objectMapper.writeValueAsBytes(command);
            try (OutputStream os = conn.getOutputStream()) {
                os.write(payload);
            }

            int status = conn.getResponseCode();
            InputStream stream = status >= 200 && status < 300 ? conn.getInputStream() : conn.getErrorStream();
            if (stream == null) {
                return null;
            }
            String body = new String(stream.readAllBytes(), StandardCharsets.UTF_8);
            if (status >= 200 && status < 300) {
                return objectMapper.readTree(body);
            }
            log.warn("[REDIS] Upstash REST HTTP {}: falling back to local cache", status);
            return null;
        } catch (Exception ex) {
            log.warn("[REDIS] Upstash REST unavailable ({}): falling back to local cache", ex.getMessage());
            return null;
        } finally {
            if (conn != null) {
                conn.disconnect();
            }
        }
    }

    private record LocalEntry(String value, Instant expiresAt) {}
}
