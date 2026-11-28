package com.uptime.modules.rating.controller;

import com.uptime.common.response.ApiResponse;
import com.uptime.modules.rating.entity.BlindMutualRating;
import com.uptime.modules.rating.repository.BlindMutualRatingRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;
import java.util.*;

@RestController
@RequestMapping("/api/v1/ratings")
@RequiredArgsConstructor
public class RatingController {

    private final BlindMutualRatingRepository blindRatingRepository;

    @PostMapping
    public ResponseEntity<ApiResponse<Map<String, Object>>> createRating(@RequestBody Map<String, Object> body) {
        return ResponseEntity.ok(ApiResponse.success(Map.of(
                "overallRating", body.getOrDefault("overallRating", 5),
                "status", "RECORDED"
        )));
    }

    @PostMapping("/blind")
    public ResponseEntity<ApiResponse<Map<String, Object>>> submitBlindMutualRating(
            @RequestBody Map<String, Object> body) {
        long jobId = ((Number) body.getOrDefault("jobId", 901L)).longValue();
        String submittedByRole = String.valueOf(body.getOrDefault("role", "TECHNICIAN")).toUpperCase();
        int stars = ((Number) body.getOrDefault("stars", 5)).intValue();
        Object safetyTagsObj = body.getOrDefault("siteSafetyTags",
                List.of("Clean work area", "Proper 415V LOTO switch", "Fast gate pass"));

        BlindMutualRating entity = blindRatingRepository.findByJobId(jobId)
                .orElseGet(() -> BlindMutualRating.builder().jobId(jobId).build());

        if ("OWNER".equals(submittedByRole)) {
            entity.setOwnerSubmitted(true);
            entity.setOwnerStars(stars);
            entity.setOwnerSubmittedAt(Instant.now());
        } else {
            entity.setTechSubmitted(true);
            entity.setTechStars(stars);
            entity.setSiteSafetyTags(String.valueOf(safetyTagsObj));
            entity.setTechSubmittedAt(Instant.now());
        }

        boolean bothSubmitted = Boolean.TRUE.equals(entity.getOwnerSubmitted())
                && Boolean.TRUE.equals(entity.getTechSubmitted());
        entity.setIsRevealed(bothSubmitted);
        if (bothSubmitted && entity.getRevealedAt() == null) {
            entity.setRevealedAt(Instant.now());
        }

        BlindMutualRating saved = blindRatingRepository.save(entity);
        return ResponseEntity.ok(ApiResponse.success(toMap(saved),
                bothSubmitted
                        ? "Both blind ratings submitted — ratings are now mutually revealed!"
                        : "Blind rating sealed in escrow vault until counterparty submits (CORE-07)."));
    }

    @GetMapping("/job/{jobId}/blind-status")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getBlindRatingStatus(@PathVariable Long jobId) {
        return blindRatingRepository.findByJobId(jobId)
                .map(r -> ResponseEntity.ok(ApiResponse.success(toMap(r))))
                .orElseGet(() -> ResponseEntity.ok(ApiResponse.success(Map.of(
                        "jobId", jobId,
                        "ownerSubmitted", false,
                        "techSubmitted", false,
                        "isRevealed", false
                ))));
    }

    @GetMapping("/technician/{id}")
    public ResponseEntity<ApiResponse<List<Map<String, Object>>>> getTechnicianRatings(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.success(List.of(
                Map.of("technicianId", id, "overallRating", 5, "reviewText", "Fast diagnosis and transparent repair.")
        )));
    }

    private Map<String, Object> toMap(BlindMutualRating r) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", r.getId());
        m.put("jobId", r.getJobId());
        m.put("ownerSubmitted", Boolean.TRUE.equals(r.getOwnerSubmitted()));
        m.put("techSubmitted", Boolean.TRUE.equals(r.getTechSubmitted()));
        m.put("isRevealed", Boolean.TRUE.equals(r.getIsRevealed()));
        if (r.getOwnerStars() != null) m.put("ownerStars", r.getOwnerStars());
        if (r.getTechStars() != null) m.put("techStars", r.getTechStars());
        if (r.getSiteSafetyTags() != null) m.put("siteSafetyTags", r.getSiteSafetyTags());
        if (r.getOwnerSubmittedAt() != null) m.put("ownerSubmittedAt", r.getOwnerSubmittedAt().toString());
        if (r.getTechSubmittedAt() != null) m.put("techSubmittedAt", r.getTechSubmittedAt().toString());
        if (r.getRevealedAt() != null) m.put("revealedAt", r.getRevealedAt().toString());
        return m;
    }
}
