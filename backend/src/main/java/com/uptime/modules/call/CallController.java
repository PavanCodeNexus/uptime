package com.uptime.modules.call;

import com.uptime.common.response.ApiResponse;
import com.uptime.security.CustomUserDetails;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/calls")
@RequiredArgsConstructor
@Tag(name = "Calls", description = "Agora Real-Time Audio & Video Diagnostic Calls")
public class CallController {

    private final CallSessionService callSessionService;

    @Operation(summary = "Issue signed Agora RTC token for a job audio/video diagnostic call")
    @PostMapping("/token")
    public ResponseEntity<ApiResponse<Map<String, Object>>> issueToken(
            @AuthenticationPrincipal CustomUserDetails user,
            @RequestBody Map<String, String> body) {
        String jobId = body.getOrDefault("jobId", "general");
        String callType = body.getOrDefault("callType", "VIDEO");
        Long userId = user != null ? user.getId() : null;
        String role = user != null ? user.getRole() : "OWNER";
        return ResponseEntity.ok(ApiResponse.success(
                callSessionService.issueCallToken(jobId, userId, role, callType),
                "Agora RTC call token generated"));
    }

    @Operation(summary = "End an active diagnostic call session")
    @PostMapping("/{jobId}/end")
    public ResponseEntity<ApiResponse<Map<String, Object>>> endCall(
            @AuthenticationPrincipal CustomUserDetails user,
            @PathVariable String jobId) {
        Long userId = user != null ? user.getId() : null;
        String role = user != null ? user.getRole() : "OWNER";
        return ResponseEntity.ok(ApiResponse.success(
                callSessionService.endCall(jobId, userId, role),
                "Call session ended"));
    }

    @Operation(summary = "Check active Agora call status for a job")
    @GetMapping("/{jobId}/status")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getStatus(
            @AuthenticationPrincipal CustomUserDetails user,
            @PathVariable String jobId) {
        Long userId = user != null ? user.getId() : null;
        String role = user != null ? user.getRole() : "OWNER";
        return ResponseEntity.ok(ApiResponse.success(
                callSessionService.getCallStatus(jobId, userId, role)));
    }
}
