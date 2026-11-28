package com.uptime.modules.matching.service;

import com.uptime.common.utils.GeoUtils;
import com.uptime.modules.technician.entity.Technician;
import org.springframework.stereotype.Component;

/**
 * UPTIME Domain-Adaptive Technician Scoring Engine (CORE-03).
 *
 * LOCKED RULE (RULE SB-00):
 * Technicians with isFatigueRestricted = TRUE are filtered out at the database query level
 * (AND is_fatigue_restricted = FALSE) before ScoringEngine is ever invoked.
 * ScoringEngine NEVER subtracts 50 points or assigns score = 0 as a fatigue penalty.
 */
@Component
public class ScoringEngine {

    public double calculateScore(Technician technician, double jobLat, double jobLng,
                                 boolean hasExactSkill, boolean hasCertifiedSkill) {
        return calculateScore(technician, jobLat, jobLng, hasExactSkill, hasCertifiedSkill, "INDUSTRIAL");
    }

    public double calculateScore(Technician technician, double jobLat, double jobLng,
                                 boolean hasExactSkill, boolean hasCertifiedSkill, String industry) {
        if (Boolean.TRUE.equals(technician.getIsFatigueRestricted())) {
            throw new IllegalArgumentException(
                    "Fatigue-restricted technicians must be excluded at the query level and never passed to ScoringEngine.");
        }

        double techLat = technician.getCurrentLat() != null ? technician.getCurrentLat().doubleValue() : jobLat;
        double techLng = technician.getCurrentLng() != null ? technician.getCurrentLng().doubleValue() : jobLng;
        double distanceKm = GeoUtils.distanceKm(jobLat, jobLng, techLat, techLng);

        // Domain-adaptive weight profile:
        // - INDUSTRIAL (default): 40% Distance / 60% Skill & Certification
        // - AUTOMOTIVE / AUTOMOBILE: 60% Distance / 40% Skill (roadside urgency)
        // - ELECTRONICS: 35% Distance / 65% Skill (OEM / board-level specialization)
        double distanceWeight = 40.0;
        double skillWeight = 60.0;
        if (industry != null) {
            String norm = industry.trim().toUpperCase();
            if ("AUTOMOTIVE".equals(norm) || "AUTOMOBILE".equals(norm)) {
                distanceWeight = 60.0;
                skillWeight = 40.0;
            } else if ("ELECTRONICS".equals(norm)) {
                distanceWeight = 35.0;
                skillWeight = 65.0;
            }
        }

        // 1. Distance Score (linear decay over service radius)
        double maxRadius = technician.getServiceRadiusKm() != null && technician.getServiceRadiusKm() > 0
                ? technician.getServiceRadiusKm() : 15.0;
        double distanceRatio = Math.max(0.0, 1.0 - (distanceKm / maxRadius));
        double distancePoints = distanceRatio * distanceWeight;

        // 2. Skill & Certification Score
        double skillPoints = hasExactSkill ? (0.75 * skillWeight) : ((25.0 / 60.0) * skillWeight);
        if (hasCertifiedSkill || Integer.valueOf(3).equals(technician.getVerificationLevel())) {
            skillPoints += (0.25 * skillWeight);
        }

        // 3. Quality & Speed Bonuses (clamped to [1.0, 100.0])
        double ratingBonus = technician.getRatingAvg() != null
                ? Math.max(0.0, (technician.getRatingAvg().doubleValue() - 3.5) * 4.0) : 4.0;
        double experienceBonus = technician.getExperienceYears() != null
                ? Math.min(5.0, technician.getExperienceYears() * 0.5) : 0.0;
        double responseBonus = (technician.getResponseTimeAvgSec() != null && technician.getResponseTimeAvgSec() <= 30)
                ? 4.0 : 1.0;

        double rawTotal = distancePoints + skillPoints + ratingBonus + experienceBonus + responseBonus;
        return Math.round(Math.min(100.0, Math.max(1.0, rawTotal)) * 100.0) / 100.0;
    }
}
