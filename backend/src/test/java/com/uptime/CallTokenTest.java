package com.uptime;

import com.uptime.modules.call.AgoraRtcTokenBuilder;
import com.uptime.modules.call.CallSessionService;
import com.uptime.security.UpstashRedisStore;
import org.junit.jupiter.api.Test;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

class CallTokenTest {

    @Test
    void agoraTokenBuilderGeneratesSigned006Token() {
        String appId = "970ca35de60c44645bbae8a215061b33";
        String cert = "5cfd2fd1755d40ecb72977518be15d3b";
        String token = AgoraRtcTokenBuilder.buildTokenWithUid(appId, cert, "uptime-job-9948", 1042, 1900000000);

        assertNotNull(token);
        assertTrue(token.startsWith("006" + appId));
        assertTrue(token.length() > 80);
    }

    @Test
    void callSessionServiceIssuesAndEndsSession() {
        CallSessionService service = new CallSessionService(
                "970ca35de60c44645bbae8a215061b33",
                "5cfd2fd1755d40ecb72977518be15d3b",
                UpstashRedisStore.localOnly());

        Map<String, Object> issued = service.issueCallToken("JOB-9948", 42L, "OWNER", "VIDEO");
        assertEquals("uptime-job-JOB-9948", issued.get("channelName"));
        assertEquals("VIDEO", issued.get("callType"));
        assertEquals(true, issued.get("configured"));
        assertTrue(issued.get("token").toString().startsWith("006"));

        Map<String, Object> active = service.getCallStatus("JOB-9948");
        assertEquals("ACTIVE", active.get("status"));

        Map<String, Object> ended = service.endCall("JOB-9948", 42L);
        assertEquals("ENDED", ended.get("status"));
    }
}
