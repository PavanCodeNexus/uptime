package com.uptime.modules.call;

import com.uptime.security.UpstashRedisStore;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;

@Service
@Slf4j
public class CallSessionService {

    private static final String CALL_PREFIX = "uptime:call:";
    private static final int TOKEN_TTL_SECONDS = 3600;

    private final String appId;
    private final String appCertificate;
    private final UpstashRedisStore redisStore;

    @Autowired
    public CallSessionService(
            @Value("${AGORA_APP_ID:}") String appId,
            @Value("${AGORA_APP_CERTIFICATE:}") String appCertificate,
            UpstashRedisStore redisStore) {
        this.appId = appId != null ? appId.trim() : "";
        this.appCertificate = appCertificate != null ? appCertificate.trim() : "";
        this.redisStore = redisStore;
    }

    public boolean isAgoraConfigured() {
        return !appId.isBlank() && !appCertificate.isBlank();
    }

    public Map<String, Object> issueCallToken(String jobId, Long userId, String role, String callType) {
        String safeJob = (jobId == null || jobId.isBlank()) ? "general" : jobId.replaceAll("[^A-Za-z0-9_-]", "");
        String channelName = "uptime-job-" + safeJob;
        String normalizedType = "AUDIO".equalsIgnoreCase(callType) ? "AUDIO" : "VIDEO";
        int uid = userId != null ? (int) (Math.abs(userId) % 900_000 + 1000) : 1001;
        int expireTs = (int) (Instant.now().getEpochSecond() + TOKEN_TTL_SECONDS);

        String token = isAgoraConfigured()
                ? AgoraRtcTokenBuilder.buildTokenWithUid(appId, appCertificate, channelName, uid, expireTs)
                : "";

        long nowEpoch = Instant.now().getEpochSecond();
        redisStore.setEx(CALL_PREFIX + safeJob, "ACTIVE|" + normalizedType + "|" + nowEpoch + "|" + role, TOKEN_TTL_SECONDS);

        log.info("[AGORA CALL] Issued {} token for channel={} uid={} configured={}",
                normalizedType, channelName, uid, isAgoraConfigured());

        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("appId", appId);
        payload.put("channelName", channelName);
        payload.put("token", token);
        payload.put("uid", uid);
        payload.put("callType", normalizedType);
        payload.put("configured", isAgoraConfigured());
        payload.put("expiresAt", Instant.ofEpochSecond(expireTs).toString());
        return payload;
    }

    public Map<String, Object> endCall(String jobId, Long userId) {
        String safeJob = (jobId == null || jobId.isBlank()) ? "general" : jobId.replaceAll("[^A-Za-z0-9_-]", "");
        String prev = redisStore.getAndDelete(CALL_PREFIX + safeJob);
        long durationSec = 0;
        if (prev != null) {
            String[] parts = prev.split("\\|");
            if (parts.length >= 3) {
                try {
                    durationSec = Math.max(0, Instant.now().getEpochSecond() - Long.parseLong(parts[2]));
                } catch (NumberFormatException ignored) {
                }
            }
        }
        log.info("[AGORA CALL] Ended channel=uptime-job-{} by userId={} duration={}s", safeJob, userId, durationSec);
        return Map.of(
                "channelName", "uptime-job-" + safeJob,
                "status", "ENDED",
                "durationSeconds", durationSec
        );
    }

    public Map<String, Object> getCallStatus(String jobId) {
        String safeJob = (jobId == null || jobId.isBlank()) ? "general" : jobId.replaceAll("[^A-Za-z0-9_-]", "");
        String raw = redisStore.get(CALL_PREFIX + safeJob);
        if (raw == null) {
            return Map.of("channelName", "uptime-job-" + safeJob, "status", "IDLE", "configured", isAgoraConfigured());
        }
        String[] parts = raw.split("\\|");
        return Map.of(
                "channelName", "uptime-job-" + safeJob,
                "status", parts.length > 0 ? parts[0] : "ACTIVE",
                "callType", parts.length > 1 ? parts[1] : "VIDEO",
                "configured", isAgoraConfigured()
        );
    }
}
