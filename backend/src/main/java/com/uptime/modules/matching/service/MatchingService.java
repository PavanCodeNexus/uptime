package com.uptime.modules.matching.service;

import com.uptime.common.constants.AppConstants;
import com.uptime.common.constants.ErrorCodes;
import com.uptime.common.exceptions.ResourceNotFoundException;
import com.uptime.common.exceptions.UnauthorizedException;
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
        return findRankedCandidates(jobId, null, "ADMIN");
    }

    public List<Map<String, Object>> findRankedCandidates(Long jobId, Long actorUserId, String actorRole) {
        if (jobId == null) {
            throw new ResourceNotFoundException(ErrorCodes.JOB_NOT_FOUND, "Job ID is required");
        }
        Job job = jobRepository.findById(jobId)
                .orElseThrow(() -> new ResourceNotFoundException(ErrorCodes.JOB_NOT_FOUND, "Job not found: " + jobId));
        boolean isAdmin = actorRole != null && actorRole.toUpperCase().contains("ADMIN");
        if (!isAdmin && (actorUserId == null || !actorUserId.equals(job.getOwnerId()))) {
            throw new UnauthorizedException(ErrorCodes.AUTH_FORBIDDEN, "Only the job owner or admin can view ranked candidates");
        }

        List<Technician> eligiblePool = technicianRepository.findAvailableEligibleTechnicians();
        double jobLat = job.getOwnerLat().doubleValue();
        double jobLng = job.getOwnerLng().doubleValue();

        List<Map<String, Object>> ranked = new ArrayList<>();
        for (Technician tech : eligiblePool) {
            if (Boolean.TRUE.equals(tech.getIsFatigueRestricted())) {
                continue;
            }

            // Never reward technicians with missing GPS coordinates as 0.0 km away
            if (tech.getCurrentLat() == null || tech.getCurrentLng() == null) {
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

            double techLat = tech.getCurrentLat().doubleValue();
            double techLng = tech.getCurrentLng().doubleValue();
            double distanceKm = Math.round(GeoUtils.distanceKm(jobLat, jobLng, techLat, techLng) * 100.0) / 100.0;
            double maxRadius = tech.getServiceRadiusKm() != null && tech.getServiceRadiusKm() > 0
                    ? tech.getServiceRadiusKm() : AppConstants.DEFAULT_MATCHING_RADIUS_KM;
            if (distanceKm > maxRadius) {
                continue;
            }

            // Query job-industry skills BEFORE filtering on primary industryType so multi-skilled
            // technicians holding verified skills in another sector remain eligible.
            List<TechnicianSkill> skills = findSkillsForJobIndustry(tech.getId(), job.getIndustry());
            boolean primaryIndustryMatches = job.getIndustry() == null
                    || tech.getIndustryType() == null
                    || normalizeIndustry(job.getIndustry()).equals(normalizeIndustry(tech.getIndustryType()));
            if (!primaryIndustryMatches && skills.isEmpty()) {
                continue;
            }

            String problemCategory = job.getProblemCategory();
            boolean hasExactSkill = problemCategory != null && !problemCategory.isBlank()
                    && skills.stream().anyMatch(s ->
                            (s.getCategory() != null && s.getCategory().equalsIgnoreCase(problemCategory))
                                    || (s.getSkillName() != null && s.getSkillName().equalsIgnoreCase(problemCategory)));
            boolean hasCert = skills.stream().anyMatch(s -> Boolean.TRUE.equals(s.getIsCertified()));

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

    private List<TechnicianSkill> findSkillsForJobIndustry(Long technicianId, String jobIndustry) {
        if (jobIndustry == null || jobIndustry.isBlank()) {
            return skillRepository.findByTechnicianId(technicianId);
        }
        List<TechnicianSkill> skills = skillRepository.findByTechnicianIdAndIndustry(technicianId, jobIndustry);
        if (skills.isEmpty()) {
            String trimmed = jobIndustry.trim();
            if ("AUTOMOBILE".equalsIgnoreCase(trimmed)) {
                skills = skillRepository.findByTechnicianIdAndIndustry(technicianId, "AUTOMOTIVE");
            } else if ("AUTOMOTIVE".equalsIgnoreCase(trimmed)) {
                skills = skillRepository.findByTechnicianIdAndIndustry(technicianId, "AUTOMOBILE");
            }
        }
        return skills;
    }

    private String normalizeIndustry(String industry) {
        String norm = industry.trim().toUpperCase();
        return "AUTOMOBILE".equals(norm) ? "AUTOMOTIVE" : norm;
    }
}
