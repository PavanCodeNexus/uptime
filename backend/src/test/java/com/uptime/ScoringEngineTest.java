package com.uptime;

import com.uptime.modules.job.entity.Job;
import com.uptime.modules.job.repository.JobRepository;
import com.uptime.modules.matching.service.MatchingService;
import com.uptime.modules.matching.service.ScoringEngine;
import com.uptime.modules.technician.entity.Technician;
import com.uptime.modules.technician.repository.TechnicianRepository;
import com.uptime.modules.technician.repository.TechnicianSkillRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Proxy;
import java.math.BigDecimal;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;

class ScoringEngineTest {

    private ScoringEngine scoringEngine;
    private TechnicianRepository technicianRepository;
    private TechnicianSkillRepository skillRepository;
    private JobRepository jobRepository;
    private MatchingService matchingService;

    private List<Technician> fakeEligibleTechs = new ArrayList<>();
    private Map<Long, Job> fakeJobs = new HashMap<>();

    @SuppressWarnings("unchecked")
    @BeforeEach
    void setUp() {
        scoringEngine = new ScoringEngine();
        fakeEligibleTechs.clear();
        fakeJobs.clear();

        technicianRepository = (TechnicianRepository) Proxy.newProxyInstance(
                TechnicianRepository.class.getClassLoader(),
                new Class<?>[]{TechnicianRepository.class},
                (proxy, method, args) -> {
                    if ("findAvailableEligibleTechnicians".equals(method.getName())) {
                        return fakeEligibleTechs;
                    }
                    return null;
                }
        );

        skillRepository = (TechnicianSkillRepository) Proxy.newProxyInstance(
                TechnicianSkillRepository.class.getClassLoader(),
                new Class<?>[]{TechnicianSkillRepository.class},
                (proxy, method, args) -> Collections.emptyList()
        );

        jobRepository = (JobRepository) Proxy.newProxyInstance(
                JobRepository.class.getClassLoader(),
                new Class<?>[]{JobRepository.class},
                (proxy, method, args) -> {
                    if ("findById".equals(method.getName()) && args != null && args.length > 0) {
                        return Optional.ofNullable(fakeJobs.get(args[0]));
                    }
                    return Optional.empty();
                }
        );

        matchingService = new MatchingService(technicianRepository, skillRepository, jobRepository, scoringEngine);
    }

    @Test
    void shouldCalculateHighScoreForNearbyCertifiedTechnician() {
        Technician tech = Technician.builder()
                .id(10L)
                .verificationLevel(3)
                .isFatigueRestricted(false)
                .currentLat(new BigDecimal("17.3850"))
                .currentLng(new BigDecimal("78.4867"))
                .serviceRadiusKm(15)
                .ratingAvg(new BigDecimal("4.90"))
                .experienceYears(8)
                .responseTimeAvgSec(20)
                .build();

        double score = scoringEngine.calculateScore(tech, 17.3855, 78.4870, true, true);
        assertTrue(score >= 90.0 && score <= 100.0, "Expected high score >= 90, got: " + score);
    }

    @Test
    void shouldRejectFatigueRestrictedTechnicianInScoringEngine() {
        Technician fatiguedTech = Technician.builder()
                .id(11L)
                .isFatigueRestricted(true)
                .build();

        assertThrows(IllegalArgumentException.class, () ->
                scoringEngine.calculateScore(fatiguedTech, 17.3850, 78.4867, true, true));
    }

    @Test
    void restrictedTechnicianIsAbsentFromMatchingResults() {
        Long jobId = 100L;
        Long activeTechId = 201L;
        Long fatiguedTechId = 202L;

        Job job = Job.builder()
                .id(jobId)
                .industry("AUTOMOTIVE")
                .urgency("NORMAL")
                .ownerLat(new BigDecimal("17.3850"))
                .ownerLng(new BigDecimal("78.4867"))
                .aiEstimatedCostMax(new BigDecimal("1500.00"))
                .build();

        Technician activeTech = Technician.builder()
                .id(activeTechId)
                .verificationLevel(2)
                .isProvisional(false)
                .isFatigueRestricted(false)
                .currentLat(new BigDecimal("17.3900"))
                .currentLng(new BigDecimal("78.4900"))
                .serviceRadiusKm(15)
                .ratingAvg(new BigDecimal("4.75"))
                .build();

        Technician fatiguedTech = Technician.builder()
                .id(fatiguedTechId)
                .verificationLevel(3)
                .isProvisional(false)
                .isFatigueRestricted(true)
                .currentLat(new BigDecimal("17.3851"))
                .currentLng(new BigDecimal("78.4868"))
                .serviceRadiusKm(15)
                .ratingAvg(new BigDecimal("5.00"))
                .build();

        fakeJobs.put(jobId, job);
        fakeEligibleTechs.addAll(List.of(activeTech, fatiguedTech));

        List<Map<String, Object>> results = matchingService.findRankedCandidates(jobId);

        assertEquals(1, results.size());
        assertEquals(activeTechId, results.get(0).get("technicianId"));
        assertTrue(results.stream().noneMatch(r -> fatiguedTechId.equals(r.get("technicianId"))),
                "Fatigue-restricted technician must be completely absent from results");
    }

    @Test
    void provisionalTechnicianIsExcludedFromHighValueJobs() {
        Long jobId = 101L;
        Technician provisionalTech = Technician.builder()
                .id(301L)
                .verificationLevel(2)
                .isProvisional(true)
                .isFatigueRestricted(false)
                .currentLat(new BigDecimal("17.3850"))
                .currentLng(new BigDecimal("78.4867"))
                .build();

        Job highValueJob = Job.builder()
                .id(jobId)
                .industry("AUTOMOTIVE")
                .urgency("NORMAL")
                .ownerLat(new BigDecimal("17.3850"))
                .ownerLng(new BigDecimal("78.4867"))
                .aiEstimatedCostMax(new BigDecimal("4500.00"))
                .build();

        fakeJobs.put(jobId, highValueJob);
        fakeEligibleTechs.add(provisionalTech);

        List<Map<String, Object>> results = matchingService.findRankedCandidates(jobId);
        assertTrue(results.isEmpty(), "Provisional L2-P technician must be excluded from jobs > INR 3,000");
    }

    @Test
    void industrial4060PrioritizesCertifiedSkillOverCloserUnskilledTech() {
        // Job at Peenya (13.0285, 77.5197)
        double jobLat = 13.0285;
        double jobLng = 77.5197;

        // Tech A: 5 km away, exact CNC skill + certified (L3) -> strong 60% skill score
        Technician skilledTech = Technician.builder()
                .id(401L)
                .verificationLevel(3)
                .isFatigueRestricted(false)
                .currentLat(new BigDecimal("13.0735")) // ~5 km north
                .currentLng(new BigDecimal("77.5197"))
                .serviceRadiusKm(15)
                .ratingAvg(new BigDecimal("4.80"))
                .experienceYears(6)
                .responseTimeAvgSec(25)
                .build();

        // Tech B: 0.5 km away, NO exact skill, not certified (L2) -> high 40% distance but low 60% skill
        Technician nearbyGeneralTech = Technician.builder()
                .id(402L)
                .verificationLevel(2)
                .isFatigueRestricted(false)
                .currentLat(new BigDecimal("13.0330")) // ~0.5 km north
                .currentLng(new BigDecimal("77.5197"))
                .serviceRadiusKm(15)
                .ratingAvg(new BigDecimal("4.80"))
                .experienceYears(6)
                .responseTimeAvgSec(25)
                .build();

        ScoringEngine.ScoreBreakdown skilled = scoringEngine.calculateBreakdown(
                skilledTech, jobLat, jobLng, true, true, "INDUSTRIAL");
        ScoringEngine.ScoreBreakdown nearby = scoringEngine.calculateBreakdown(
                nearbyGeneralTech, jobLat, jobLng, false, false, "INDUSTRIAL");

        assertEquals("40/60", skilled.weightProfile());
        assertEquals(40.0, skilled.distanceWeight());
        assertEquals(60.0, skilled.skillWeight());
        assertTrue(skilled.totalScore() > nearby.totalScore(),
                "In Industrial 40/60, exact certified skill (" + skilled.totalScore()
                        + ") must outrank closer unskilled tech (" + nearby.totalScore() + ")");
    }

    @Test
    void automobile6040AndElectronics3565ApplyCorrectDomainWeights() {
        double jobLat = 13.0285;
        double jobLng = 77.5197;

        Technician tech = Technician.builder()
                .id(403L)
                .verificationLevel(2)
                .isFatigueRestricted(false)
                .currentLat(new BigDecimal("13.0285")) // 0 km (100% distance score)
                .currentLng(new BigDecimal("77.5197"))
                .serviceRadiusKm(15)
                .ratingAvg(new BigDecimal("4.50"))
                .experienceYears(4)
                .responseTimeAvgSec(30)
                .build();

        ScoringEngine.ScoreBreakdown autoBreakdown = scoringEngine.calculateBreakdown(
                tech, jobLat, jobLng, true, false, "AUTOMOBILE");
        assertEquals("60/40", autoBreakdown.weightProfile());
        assertEquals(60.0, autoBreakdown.distanceWeight());
        assertEquals(40.0, autoBreakdown.skillWeight());
        assertEquals(60.0, autoBreakdown.distancePoints());
        assertEquals(30.0, autoBreakdown.skillPoints());

        ScoringEngine.ScoreBreakdown elecBreakdown = scoringEngine.calculateBreakdown(
                tech, jobLat, jobLng, true, true, "ELECTRONICS");
        assertEquals("35/65", elecBreakdown.weightProfile());
        assertEquals(35.0, elecBreakdown.distanceWeight());
        assertEquals(65.0, elecBreakdown.skillWeight());
        assertEquals(35.0, elecBreakdown.distancePoints());
        assertEquals(65.0, elecBreakdown.skillPoints());
    }
}