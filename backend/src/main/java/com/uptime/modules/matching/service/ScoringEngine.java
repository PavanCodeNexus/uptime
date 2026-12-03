package com.uptime.modules.matching.service;

import com.uptime.common.utils.GeoUtils;
import com.uptime.modules.technician.entity.Technician;
import org.springframework.stereotype.Component;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * UPTIME Domain-Adaptive Technician Scoring Engine (CORE-03).
 *
 * Weight Profiles:
 * - INDUSTRIAL (default): 40% Distance / 60% Skill & Certification
 * - AUTOMOBILE / AUTOMOTIVE: 60% Distance / 40% Skill (roadside urgency)
 * - ELECTRONICS: 35% Distance / 65% Skill (OEM / board-level specialization)
 *
 * LOCKED RULE (RULE SB-00):
 * Technicians with isFatigueRestricted = TRUE are filtered out at the database query level
 * (AND is_fatigue_restricted = FALSE) before ScoringEngine is ever invoked.
 * ScoringEngine NEVER subtracts 50 points or assigns score = 0 as a fatigue penalty.
 */
@Component
public class ScoringEngine {

    public record ScoreBreakdown(
            double totalScore,
            double distanceKm,
            double distanceWeight,
            double skillWeight,
            double distancePoints,
            double skillPoints,
            double bonusPoints,
            String weightProfile
    ) {
        public Map<String, Object> toMap() {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("score", totalScore);
            m.put("distanceKm", distanceKm);
            m.put("distanceWeight", distanceWeight);
            m.put("skillWeight", skillWeight);
            m.put("distancePoints", distancePoints);
            m.put("skillPoints", skillPoints);
            m.put("bonusPoints", bonusPoints);
            m.put("weightProfile", weightProfile);
            return m;
        }
    }

    public double calculateScore(Technician technician, double jobLat, double jobLng,
                                 boolean hasExactSkill, boolean hasCertifiedSkill) {
        return calculateBreakdown(technician, jobLat, jobLng, hasExactSkill, hasCertifiedSkill, "INDUSTRIAL")
                .totalScore();
    }

    public double calculateScore(Technician technician, double jobLat, double jobLng,
                                 boolean hasExactSkill, boolean hasCertifiedSkill, String industry) {
        return calculateBreakdown(technician, jobLat, jobLng, hasExactSkill, hasCertifiedSkill, industry)
                .totalScore();
    }

    public ScoreBreakdown calculateBreakdown(Technician technician, double jobLat, double jobLng,
                                             boolean hasExactSkill, boolean hasCertifiedSkill, String industry) {
        if (Boolean.TRUE.equals(technician.getIsFatigueRestricted())) {
            throw new IllegalArgumentException(
                    "Fatigue-restricted technicians must be excluded at the query level and never passed to ScoringEngine.");
        }

        double techLat = technician.getCurrentLat() != null ? technician.getCurrentLat().doubleValue() : jobLat;
        double techLng = technician.getCurrentLng() != null ? technician.getCurrentLng().doubleValue() : jobLng;
        double distanceKm = Math.round(GeoUtils.distanceKm(jobLat, jobLng, techLat, techLng) * 100.0) / 100.0;

        // Domain-adaptive weight profile:
        double distanceWeight = 40.0;
        double skillWeight = 60.0;
        String profile = "40/60";
        if (industry != null) {
            String norm = industry.trim().toUpperCase();
            if ("AUTOMOTIVE".equals(norm) || "AUTOMOBILE".equals(norm)) {
                distanceWeight = 60.0;
                skillWeight = 40.0;
                profile = "60/40";
            } else if ("ELECTRONICS".equals(norm)) {
                distanceWeight = 35.0;
                skillWeight = 65.0;
                profile = "35/65";
            }
        }

        // 1. Distance Component (linear decay over service radius)
        double maxRadius = technician.getServiceRadiusKm() != null && technician.getServiceRadiusKm() > 0
                ? technician.getServiceRadiusKm() : 15.0;
        double distanceRatio = Math.max(0.0, 1.0 - (distanceKm / maxRadius));
        double distancePoints = round2(distanceRatio * distanceWeight);

        // 2. Skill & Certification Component
        double rawSkillPoints = hasExactSkill ? (0.75 * skillWeight) : ((25.0 / 60.0) * skillWeight);
        if (hasCertifiedSkill || Integer.valueOf(3).equals(technician.getVerificationLevel())) {
            rawSkillPoints += (0.25 * skillWeight);
        }
        double skillPoints = round2(rawSkillPoints);

        // 3. Quality & Speed Modifiers (clamped to [1.0, 100.0])
        double ratingBonus = technician.getRatingAvg() != null
                ? Math.max(0.0, (technician.getRatingAvg().doubleValue() - 3.5) * 4.0) : 4.0;
        double experienceBonus = technician.getExperienceYears() != null
                ? Math.min(5.0, technician.getExperienceYears() * 0.5) : 0.0;
        double responseBonus = (technician.getResponseTimeAvgSec() != null && technician.getResponseTimeAvgSec() <= 30)
                ? 4.0 : 1.0;
        double bonusPoints = round2(ratingBonus + experienceBonus + responseBonus);

        double rawTotal = distancePoints + skillPoints + bonusPoints;
        double finalScore = round2(Math.min(100.0, Math.max(1.0, rawTotal)));

        return new ScoreBreakdown(
                finalScore,
                distanceKm,
                distanceWeight,
                skillWeight,
                distancePoints,
                skillPoints,
                bonusPoints,
                profile
        );
    }

    private static double round2(double v) {
        return Math.round(v * 100.0) / 100.0;
    }
}
