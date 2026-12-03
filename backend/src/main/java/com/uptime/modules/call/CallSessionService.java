package com.uptime.modules.call;

import com.uptime.common.constants.ErrorCodes;
import com.uptime.common.exceptions.UnauthorizedException;
import com.uptime.modules.job.entity.Job;
import com.uptime.modules.job.repository.JobRepository;
import com.uptime.modules.technician.repository.TechnicianRepository;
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
    private final JobRepository jobRepository;
    private final TechnicianRepository technicianRepository;

    @Autowired
    public CallSessionService(
            @Value("${AGORA_APP_ID:}") String appId,
            @Value("${AGORA_APP_CERTIFICATE:}") String appCertificate,
            UpstashRedisStore redisStore,
            JobRepository jobRepository,
            TechnicianRepository technicianRepository) {
        this.appId = appId != null ? appId.trim() : "";
        this.appCertificate = appCertificate != null ? appCertificate.trim() : "";
        this.redisStore = redisStore;
        this.jobRepository = jobRepository;
        this.technicianRepository = technicianRepository;
    }

    public CallSessionService(String appId, String appCertificate, UpstashRedisStore redisStore) {
        this(appId, appCertificate, redisStore, null, null);
    }

    public boolean isAgoraConfigured() {
        return !appId.isBlank() && !appCertificate.isBlank();
    }

    public Map<String, Object> issueCallToken(String jobId, Long userId, String role, String callType) {
        String safeJob = sanitizeJobId(jobId);
        assertParticipantAccess(safeJob, userId, role);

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

    public Map<String, Object> endCall(String jobId, Long userId, String role) {
        String safeJob = sanitizeJobId(jobId);
        assertParticipantAccess(safeJob, userId, role);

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

    public Map<String, Object> endCall(String jobId, Long userId) {
        return endCall(jobId, userId, "OWNER");
    }

    public Map<String, Object> getCallStatus(String jobId, Long userId, String role) {
        String safeJob = sanitizeJobId(jobId);
        assertParticipantAccess(safeJob, userId, role);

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

    public Map<String, Object> getCallStatus(String jobId) {
        return getCallStatus(jobId, null, "ADMIN");
    }

    private void assertParticipantAccess(String safeJob, Long userId, String role) {
        if (role != null && role.toUpperCase().contains("ADMIN")) {
            return;
        }
        if (jobRepository == null) {
            return;
        }
        if (!safeJob.matches("^\\d+$")) {
            throw new UnauthorizedException(
                    ErrorCodes.AUTH_FORBIDDEN,
                    "A valid numeric job ID is required to access a call channel");
        }
        long numericJobId = Long.parseLong(safeJob);
        Job job = jobRepository.findById(numericJobId).orElse(null);
        if (job == null) {
            throw new UnauthorizedException(
                    ErrorCodes.AUTH_FORBIDDEN,
                    "Call channel job does not exist or is not accessible");
        }
        boolean isOwner = userId != null && userId.equals(job.getOwnerId());
        boolean isAssignedTech = false;
        if (!isOwner && userId != null && job.getTechnicianId() != null && technicianRepository != null) {
            isAssignedTech = technicianRepository.findById(job.getTechnicianId())
                    .map(t -> userId.equals(t.getUserId()))
                    .orElse(false);
        }
        if (!isOwner && !isAssignedTech) {
            log.warn("[AGORA CALL] Blocked unauthorized call access to job={} by userId={}", numericJobId, userId);
            throw new UnauthorizedException(
                    ErrorCodes.AUTH_INVALID_TOKEN,
                    "Only the job owner, assigned specialist, or admin can access this call channel");
        }
    }

    private String sanitizeJobId(String jobId) {
        return (jobId == null || jobId.isBlank()) ? "general" : jobId.replaceAll("[^A-Za-z0-9_-]", "");
    }
}
