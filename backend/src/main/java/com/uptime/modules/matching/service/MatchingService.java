package com.uptime.modules.matching.service;

import com.uptime.common.constants.AppConstants;
import com.uptime.common.utils.GeoUtils;
import com.uptime.modules.job.entity.Job;
import com.uptime.modules.job.repository.JobRepository;
import com.uptime.modules.technician.entity.Technician;
import com.uptime.modules.technician.entity.TechnicianSkill;
import com.uptime.modules.technician.repository.TechnicianRepository;
import com.uptime.modules.technician.repository.TechnicianSkillRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.*;

@Service
@RequiredArgsConstructor
public class MatchingService {

    private final TechnicianRepository technicianRepository;
    private final TechnicianSkillRepository skillRepository;
    private final JobRepository jobRepository;
    private final ScoringEngine scoringEngine;

    public List<Map<String, Object>> findRankedCandidates(Long jobId) {
        if (jobId == null) {
            throw new IllegalArgumentException("Job ID is required");
        }
        Job job = jobRepository.findById(jobId).orElseThrow();
        List<Technician> eligiblePool = technicianRepository.findAvailableEligibleTechnicians();

        List<Map<String, Object>> ranked = new ArrayList<>();
        for (Technician tech : eligiblePool) {
            if (Boolean.TRUE.equals(tech.getIsFatigueRestricted())) {
                continue;
            }

            if (Boolean.TRUE.equals(tech.getIsProvisional())) {
                if ("EMERGENCY".equalsIgnoreCase(job.getUrgency()) || "CRITICAL".equalsIgnoreCase(job.getUrgency())) {
                    continue;
                }
                if (job.getAiEstimatedCostMax() != null
                        && job.getAiEstimatedCostMax().compareTo(AppConstants.PROVISIONAL_JOB_CAP_INR) > 0) {
                    continue;
                }
            }

            List<TechnicianSkill> skills = skillRepository.findByTechnicianIdAndIndustry(tech.getId(), job.getIndustry());
            boolean hasExactSkill = skills.stream()
                    .anyMatch(s -> job.getProblemCategory() == null
                            || s.getCategory().equalsIgnoreCase(job.getProblemCategory())
                            || s.getSkillName().equalsIgnoreCase(job.getProblemCategory()));
            boolean hasCert = skills.stream().anyMatch(s -> Boolean.TRUE.equals(s.getIsCertified()));

            double jobLat = job.getOwnerLat().doubleValue();
            double jobLng = job.getOwnerLng().doubleValue();
            double techLat = tech.getCurrentLat() != null ? tech.getCurrentLat().doubleValue() : jobLat;
            double techLng = tech.getCurrentLng() != null ? tech.getCurrentLng().doubleValue() : jobLng;
            double distanceKm = Math.round(GeoUtils.distanceKm(jobLat, jobLng, techLat, techLng) * 100.0) / 100.0;

            ScoringEngine.ScoreBreakdown breakdown = scoringEngine.calculateBreakdown(
                    tech,
                    jobLat,
                    jobLng,
                    hasExactSkill,
                    hasCert,
                    job.getIndustry()
            );

            Map<String, Object> item = new LinkedHashMap<>();
            item.put("technicianId", tech.getId());
            item.put("verificationLevel", tech.getVerificationLevel());
            item.put("isProvisional", tech.getIsProvisional());
            item.put("ratingAvg", tech.getRatingAvg());
            item.put("distanceKm", distanceKm);
            item.put("fatigueScore", tech.getFatigueScore() != null ? tech.getFatigueScore() : 0);
            item.put("score", breakdown.totalScore());
            item.put("weightProfile", breakdown.weightProfile());
            item.put("distanceWeight", breakdown.distanceWeight());
            item.put("skillWeight", breakdown.skillWeight());
            item.put("distancePoints", breakdown.distancePoints());
            item.put("skillPoints", breakdown.skillPoints());
            ranked.add(item);
        }

        // Deterministic multi-key ranking:
        // 1) Highest score  2) Shortest distance  3) Lowest fatigue score  4) Lowest ID
        ranked.sort(
                Comparator.comparingDouble((Map<String, Object> m) -> (Double) m.get("score")).reversed()
                        .thenComparingDouble(m -> (Double) m.get("distanceKm"))
                        .thenComparingInt(m -> (Integer) m.get("fatigueScore"))
                        .thenComparingLong(m -> ((Number) m.get("technicianId")).longValue())
        );
        return ranked;
    }
}
