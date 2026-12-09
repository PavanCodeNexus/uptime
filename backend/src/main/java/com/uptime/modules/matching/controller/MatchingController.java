package com.uptime.modules.matching.controller;

import com.uptime.common.constants.ApiRoutes;
import com.uptime.common.response.ApiResponse;
import com.uptime.modules.matching.service.MatchingService;
import com.uptime.security.CurrentUser;
import com.uptime.security.CustomUserDetails;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping(ApiRoutes.MATCHING)
@RequiredArgsConstructor
public class MatchingController {

    private final MatchingService matchingService;

    @GetMapping("/jobs/{jobId}/candidates")
    public ResponseEntity<ApiResponse<List<Map<String, Object>>>> getCandidates(
            @PathVariable Long jobId,
            @CurrentUser CustomUserDetails currentUser) {
        return ResponseEntity.ok(ApiResponse.success(
                matchingService.findRankedCandidates(jobId, currentUser.getId(), currentUser.getRole())));
    }

    @PostMapping("/preview")
    public ResponseEntity<ApiResponse<List<Map<String, Object>>>> previewCandidates(
            @RequestBody(required = false) Map<String, Object> body) {
        Map<String, Object> req = body != null ? body : Map.of();
        String industry = req.get("industry") != null ? String.valueOf(req.get("industry")) : "INDUSTRIAL";
        String problemCategory = req.get("problemCategory") != null ? String.valueOf(req.get("problemCategory")) : null;
        String urgency = req.get("urgency") != null ? String.valueOf(req.get("urgency")) : "MEDIUM";
        BigDecimal estMax = null;
        if (req.get("estimatedCostMax") instanceof Number n) {
            estMax = BigDecimal.valueOf(n.doubleValue());
        }
        Double lat = req.get("ownerLat") instanceof Number n ? n.doubleValue() : null;
        Double lng = req.get("ownerLng") instanceof Number n ? n.doubleValue() : null;
        return ResponseEntity.ok(ApiResponse.success(
                matchingService.previewRankedCandidates(industry, problemCategory, urgency, estMax, lat, lng)));
    }
}
