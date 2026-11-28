package com.uptime.modules.industry.controller;

import com.uptime.common.response.ApiResponse;
import com.uptime.modules.industry.entity.AssetRecord;
import com.uptime.modules.industry.repository.AssetRecordRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class IndustryAssetController {

    private final AssetRecordRepository assetRepository;

    @GetMapping({"/machines", "/vehicles", "/devices"})
    public ResponseEntity<ApiResponse<List<AssetRecord>>> listAssets(
            @RequestParam(required = false) String industry) {
        List<AssetRecord> list = (industry != null && !industry.isBlank())
                ? assetRepository.findByIndustryIgnoreCaseOrderByCreatedAtDesc(industry)
                : assetRepository.findAll();
        return ResponseEntity.ok(ApiResponse.success(list));
    }

    @PostMapping({"/machines", "/vehicles", "/devices"})
    public ResponseEntity<ApiResponse<AssetRecord>> createAsset(@RequestBody Map<String, Object> body) {
        AssetRecord saved = assetRepository.save(AssetRecord.builder()
                .name(String.valueOf(body.getOrDefault("name", "Industrial Asset")))
                .industry(String.valueOf(body.getOrDefault("industry", "INDUSTRIAL")).toUpperCase())
                .modelNumber(body.get("modelNumber") != null ? String.valueOf(body.get("modelNumber")) : null)
                .serialNumber(body.get("serialNumber") != null ? String.valueOf(body.get("serialNumber")) : null)
                .cluster(body.get("cluster") != null ? String.valueOf(body.get("cluster")) : "Peenya")
                .healthScore(body.get("healthScore") instanceof Number n ? n.intValue() : 92)
                .build());
        return ResponseEntity.ok(ApiResponse.success(saved));
    }

    @GetMapping("/twins/{equipmentId}")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getDigitalTwin(@PathVariable Long equipmentId) {
        int score = assetRepository.findById(equipmentId).map(AssetRecord::getHealthScore).orElse(88);
        String mood = score >= 85 ? "THRIVING" : (score >= 65 ? "MONITOR" : "CRITICAL");
        return ResponseEntity.ok(ApiResponse.success(Map.of(
                "equipmentId", equipmentId,
                "overallHealthScore", score,
                "moodState", mood,
                "predictedNextServiceDays", score >= 85 ? 42 : 12
        )));
    }
}
