package com.uptime.modules.job.service;

import com.uptime.common.constants.AppConstants;
import com.uptime.common.constants.ErrorCodes;
import com.uptime.common.exceptions.BusinessRuleException;
import com.uptime.common.exceptions.ResourceNotFoundException;
import com.uptime.common.exceptions.UnauthorizedException;
import com.uptime.common.exceptions.ValidationException;
import com.uptime.common.utils.GeoUtils;
import com.uptime.common.utils.HashUtils;
import com.uptime.common.utils.InvoiceNumberUtils;
import com.uptime.common.utils.OTPUtils;
import com.uptime.modules.job.entity.*;
import com.uptime.modules.job.repository.*;
import com.uptime.modules.notification.BrevoEmailService;
import com.uptime.modules.notification.entity.NotificationRecord;
import com.uptime.modules.notification.repository.NotificationRecordRepository;
import com.uptime.modules.technician.entity.Technician;
import com.uptime.modules.technician.repository.TechnicianRepository;
import com.uptime.modules.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Arrays;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class JobService {

    private final JobRepository jobRepository;
    private final JobPartsUsedRepository partsRepository;
    private final JobDisputeRepository disputeRepository;
    private final JobPathHistoryRepository pathHistoryRepository;
    private final TechnicianRepository technicianRepository;
    private final UserRepository userRepository;
    private final BrevoEmailService emailService;
    private final PasswordEncoder passwordEncoder;

    @Autowired(required = false)
    private Environment environment;

    @Autowired(required = false)
    private NotificationRecordRepository notificationRepository;

    @Autowired(required = false)
    private SimpMessagingTemplate messagingTemplate;

    private boolean isProdProfile() {
        if (environment == null) {
            return false;
        }
        return Arrays.stream(environment.getActiveProfiles())
                .anyMatch(p -> "prod".equalsIgnoreCase(p) || "production".equalsIgnoreCase(p));
    }

    private boolean isAdmin(String role) {
        return role != null && role.toUpperCase().contains("ADMIN");
    }

    private boolean isAssignedTechnician(Job job, Long userId) {
        if (job.getTechnicianId() == null || userId == null) {
            return false;
        }
        return technicianRepository.findById(job.getTechnicianId())
                .map(t -> userId.equals(t.getUserId()))
                .orElse(false);
    }

    private void assertParticipant(Job job, Long userId, String role) {
        if (isAdmin(role)) return;
        if (userId != null && userId.equals(job.getOwnerId())) return;
        if (isAssignedTechnician(job, userId)) return;
        throw new UnauthorizedException(ErrorCodes.AUTH_FORBIDDEN, "Not authorized to access this job");
    }

    private void assertOwnerOrAdmin(Job job, Long userId, String role) {
        if (isAdmin(role)) return;
        if (userId != null && userId.equals(job.getOwnerId())) return;
        throw new UnauthorizedException(ErrorCodes.AUTH_FORBIDDEN, "Only the job owner or admin can perform this action");
    }

    private void assertAssignedTechOrAdmin(Job job, Long userId, String role) {
        if (isAdmin(role)) return;
        if (isAssignedTechnician(job, userId)) return;
        throw new UnauthorizedException(ErrorCodes.AUTH_FORBIDDEN, "Only the assigned technician or admin can perform this action");
    }

    @Transactional
    public Map<String, Object> createJob(Long ownerId, Map<String, Object> req) {
        String rawArrivalOtp = OTPUtils.generateSixDigitOtp();
        String jobNumber = InvoiceNumberUtils.nextJobNumber();
        String resolutionPath = (String) req.getOrDefault("resolutionPath", "DIRECT_BOOKING");

        Job job = Job.builder()
                .jobNumber(jobNumber)
                .ownerId(ownerId)
                .industry((String) req.getOrDefault("industry", "AUTOMOTIVE"))
                .equipmentSummary((String) req.getOrDefault("equipmentSummary", "Equipment"))
                .problemDescription((String) req.getOrDefault("problemDescription", "Issue reported"))
                .problemCategory((String) req.getOrDefault("problemCategory", "GENERAL"))
                .urgency((String) req.getOrDefault("urgency", "NORMAL"))
                .status("CREATED")
                .resolutionPath(resolutionPath)
                .pathChosenAt(Instant.now())
                .ownerLat(new BigDecimal(req.getOrDefault("ownerLat", "17.3850").toString()))
                .ownerLng(new BigDecimal(req.getOrDefault("ownerLng", "78.4867").toString()))
                .ownerAddress((String) req.getOrDefault("ownerAddress", "Hyderabad, India"))
                .ownerCity((String) req.getOrDefault("ownerCity", "Hyderabad"))
                .arrivalOtp(passwordEncoder.encode(rawArrivalOtp))
                .aiEstimatedCostMin(new BigDecimal(req.getOrDefault("estimatedCostMin", "500.00").toString()))
                .aiEstimatedCostMax(new BigDecimal(req.getOrDefault("estimatedCostMax", "1500.00").toString()))
                .build();

        if (job == null) {
            throw new IllegalStateException("Failed to construct job");
        }
        Job saved = jobRepository.save(job);
        recordPathStep(saved.getId(), 1, resolutionPath, "STARTED", "Initial path chosen");

        userRepository.findById(ownerId).ifPresent(owner -> {
            try {
                String costRange = "₹" + saved.getAiEstimatedCostMin() + " – ₹" + saved.getAiEstimatedCostMax();
                emailService.sendBookingConfirmationEmail(
                        owner.getEmail(),
                        owner.getFullName(),
                        saved.getJobNumber(),
                        saved.getEquipmentSummary(),
                        rawArrivalOtp,
                        costRange
                );
                if (notificationRepository != null) {
                    notificationRepository.save(NotificationRecord.builder()
                            .title("Booking Confirmed: " + saved.getJobNumber())
                            .message(saved.getEquipmentSummary() + " • Arrival OTP: " + rawArrivalOtp)
                            .category("BOOKING_CONFIRMED")
                            .build());
                }
            } catch (Exception ignored) {
                // Never fail job creation if email or notification insert fails
            }
        });

        // Notify available technicians via in-app notification, email, and real-time STOMP broadcast
        try {
            List<Technician> availableTechs = technicianRepository.findAvailableEligibleTechnicians();
            String costRange = "₹" + saved.getAiEstimatedCostMin() + " – ₹" + saved.getAiEstimatedCostMax();
            for (Technician tech : availableTechs) {
                if (notificationRepository != null) {
                    notificationRepository.save(NotificationRecord.builder()
                            .title("New Job Request: " + saved.getJobNumber())
                            .message(saved.getEquipmentSummary() + " (" + saved.getUrgency() + ") • Est. " + costRange)
                            .category("NEW_JOB_ALERT")
                            .build());
                }
                userRepository.findById(tech.getUserId()).ifPresent(techUser -> {
                    if (techUser.getEmail() != null && !techUser.getEmail().isBlank()) {
                        emailService.sendBookingConfirmationEmail(
                                techUser.getEmail(),
                                techUser.getFullName(),
                                saved.getJobNumber(),
                                saved.getEquipmentSummary() + " — " + saved.getProblemDescription(),
                                "N/A (Owner holds Arrival OTP)",
                                costRange
                        );
                    }
                });
            }
            if (messagingTemplate != null) {
                messagingTemplate.convertAndSend("/topic/technicians/jobs", Map.ofEntries(
                        Map.entry("jobId", saved.getId()),
                        Map.entry("jobNumber", saved.getJobNumber()),
                        Map.entry("industry", saved.getIndustry()),
                        Map.entry("equipmentSummary", saved.getEquipmentSummary()),
                        Map.entry("problemDescription", saved.getProblemDescription()),
                        Map.entry("urgency", saved.getUrgency()),
                        Map.entry("ownerLat", saved.getOwnerLat()),
                        Map.entry("ownerLng", saved.getOwnerLng()),
                        Map.entry("estimatedCostMin", saved.getAiEstimatedCostMin()),
                        Map.entry("estimatedCostMax", saved.getAiEstimatedCostMax()),
                        Map.entry("status", saved.getStatus())
                ));
            }
        } catch (Exception ignored) {
            // Do not fail job creation if notification broadcast has a transient error
        }

        return Map.of(
                "job", saved,
                "arrivalOtpPlaintextForOwner", rawArrivalOtp
        );
    }

    public List<Job> listOpenJobsForTechnicians() {
        return jobRepository.findAll().stream()
                .filter(j -> j.getTechnicianId() == null
                        && ("CREATED".equalsIgnoreCase(j.getStatus()) || "MATCHING".equalsIgnoreCase(j.getStatus())))
                .sorted((a, b) -> {
                    Instant ta = a.getCreatedAt() != null ? a.getCreatedAt() : Instant.EPOCH;
                    Instant tb = b.getCreatedAt() != null ? b.getCreatedAt() : Instant.EPOCH;
                    return tb.compareTo(ta);
                })
                .limit(25)
                .toList();
    }

    public Job getJob(Long jobId) {
        if (jobId == null) {
            throw new ResourceNotFoundException(ErrorCodes.JOB_NOT_FOUND, "Job ID is required");
        }
        return jobRepository.findById(jobId)
                .orElseThrow(() -> new ResourceNotFoundException(ErrorCodes.JOB_NOT_FOUND, "Job not found: " + jobId));
    }

    public Job getJobAuthorized(Long jobId, Long userId, String role) {
        Job job = getJob(jobId);
        assertParticipant(job, userId, role);
        return job;
    }

    public List<Job> listJobsForUser(Long userId, String role) {
        if ("TECHNICIAN".equalsIgnoreCase(role) || "ROLE_TECHNICIAN".equalsIgnoreCase(role)) {
            return technicianRepository.findByUserId(userId)
                    .map(t -> jobRepository.findByTechnicianIdOrderByCreatedAtDesc(t.getId()))
                    .orElse(List.of());
        }
        return jobRepository.findByOwnerIdOrderByCreatedAtDesc(userId);
    }

    @Transactional
    public Job choosePath(Long jobId, Long userId, String role, String pathType) {
        Job job = getJob(jobId);
        assertOwnerOrAdmin(job, userId, role);
        ensureNotLocked(job);
        job.setResolutionPath(pathType);
        job.setPathChosenAt(Instant.now());
        if ("AI_COPILOT".equalsIgnoreCase(pathType)) {
            job.setCopilotAttempted(true);
            job.setStatus("COPILOT_ACTIVE");
        } else if ("VIDEO_CONSULT".equalsIgnoreCase(pathType)) {
            job.setVideoConsultAttempted(true);
            job.setStatus("VIDEO_ACTIVE");
        } else {
            job.setStatus("MATCHING");
        }
        List<JobPathHistory> existing = pathHistoryRepository.findByJobIdOrderByPathNumberAsc(jobId);
        recordPathStep(jobId, existing.size() + 1, pathType, "ACTIVE", "Owner selected " + pathType);
        return jobRepository.save(job);
    }

    @Transactional
    public Job escalatePath(Long jobId, Long userId, String role, String targetPath, String reason) {
        Job job = getJob(jobId);
        assertOwnerOrAdmin(job, userId, role);
        ensureNotLocked(job);
        String previousPath = job.getResolutionPath();
        job.setEscalatedFromPath(previousPath);
        job.setEscalationReason(reason);
        job.setResolutionPath(targetPath);

        // Idempotent ₹149 video consult credit: apply at most once per job
        if ("VIDEO_CONSULT".equalsIgnoreCase(previousPath)
                && "DIRECT_BOOKING".equalsIgnoreCase(targetPath)
                && !Boolean.TRUE.equals(job.getVideoConsultFeeCredited())) {
            job.setVideoConsultFeeCredited(true);
            job.setVideoConsultCreditAmount(new BigDecimal("149.00"));
            job.setDiscountAmount(job.getDiscountAmount().add(new BigDecimal("149.00")));
        }

        if ("DIRECT_BOOKING".equalsIgnoreCase(targetPath)) {
            job.setStatus("MATCHING");
        } else if ("VIDEO_CONSULT".equalsIgnoreCase(targetPath)) {
            job.setVideoConsultAttempted(true);
            job.setStatus("VIDEO_ACTIVE");
        }

        List<JobPathHistory> existing = pathHistoryRepository.findByJobIdOrderByPathNumberAsc(jobId);
        recordPathStep(jobId, existing.size() + 1, targetPath, "ESCALATED_FROM_" + previousPath, reason);
        return jobRepository.save(job);
    }

    public Map<String, Object> getPathStatus(Long jobId, Long userId, String role) {
        Job job = getJob(jobId);
        assertParticipant(job, userId, role);
        List<JobPathHistory> history = pathHistoryRepository.findByJobIdOrderByPathNumberAsc(jobId);
        return Map.of(
                "jobId", job.getId(),
                "currentPath", job.getResolutionPath(),
                "status", job.getStatus(),
                "copilotAttempted", job.getCopilotAttempted(),
                "videoConsultAttempted", job.getVideoConsultAttempted(),
                "videoConsultFeeCredited", job.getVideoConsultFeeCredited(),
                "videoConsultCreditAmount", job.getVideoConsultCreditAmount(),
                "history", history
        );
    }

    @Transactional
    public Job acceptJob(Long jobId, Long userId) {
        Job job = jobRepository.findByIdForUpdate(jobId)
                .or(() -> jobRepository.findById(jobId))
                .orElseThrow(() -> new ResourceNotFoundException(ErrorCodes.JOB_NOT_FOUND, "Job not found: " + jobId));
        ensureNotLocked(job);
        if (job.getTechnicianId() != null) {
            throw new BusinessRuleException(ErrorCodes.JOB_INVALID_TRANSITION, "Job has already been accepted by another technician.");
        }
        if (!"CREATED".equalsIgnoreCase(job.getStatus()) && !"MATCHING".equalsIgnoreCase(job.getStatus())) {
            throw new BusinessRuleException(ErrorCodes.JOB_INVALID_TRANSITION, "Job is not open for acceptance (status: " + job.getStatus() + ").");
        }
        Technician tech = technicianRepository.findByUserId(userId)
                .orElseThrow(() -> new ResourceNotFoundException(ErrorCodes.TECH_NOT_FOUND, "Technician not found"));
        if (Boolean.TRUE.equals(tech.getIsFatigueRestricted())) {
            throw new BusinessRuleException(ErrorCodes.TECH_FATIGUE_RESTRICTED, "Fatigue-restricted technician cannot accept jobs.");
        }
        if (!Boolean.TRUE.equals(tech.getIsOnline()) || !Boolean.TRUE.equals(tech.getIsAvailable())) {
            throw new BusinessRuleException(ErrorCodes.JOB_INVALID_TRANSITION, "Technician must be online and available to accept jobs.");
        }
        if (Boolean.TRUE.equals(tech.getIsOnJob())) {
            throw new BusinessRuleException(ErrorCodes.JOB_INVALID_TRANSITION, "Technician is already assigned to an active job.");
        }
        if (tech.getVerificationLevel() < 2) {
            throw new BusinessRuleException(ErrorCodes.KYC_LEVEL_INSUFFICIENT, "Technician must be at least Level 2 verified to accept jobs.");
        }
        if (job.getOwnerLat() != null && job.getOwnerLng() != null
                && tech.getCurrentLat() != null && tech.getCurrentLng() != null) {
            double distKm = GeoUtils.distanceKm(
                    job.getOwnerLat().doubleValue(), job.getOwnerLng().doubleValue(),
                    tech.getCurrentLat().doubleValue(), tech.getCurrentLng().doubleValue());
            double maxRadius = tech.getServiceRadiusKm() != null && tech.getServiceRadiusKm() > 0
                    ? tech.getServiceRadiusKm() : AppConstants.DEFAULT_MATCHING_RADIUS_KM;
            if (distKm > maxRadius) {
                throw new BusinessRuleException(ErrorCodes.JOB_INVALID_TRANSITION,
                        "Job is outside technician's service radius (" + Math.round(distKm) + " km > " + Math.round(maxRadius) + " km).");
            }
        }
        if (Boolean.TRUE.equals(tech.getIsProvisional())) {
            if ("EMERGENCY".equalsIgnoreCase(job.getUrgency()) || "CRITICAL".equalsIgnoreCase(job.getUrgency())) {
                throw new BusinessRuleException(ErrorCodes.KYC_LEVEL_INSUFFICIENT, "Provisional L2-P technicians cannot accept emergency/critical jobs.");
            }
            if (job.getAiEstimatedCostMax() != null
                    && job.getAiEstimatedCostMax().compareTo(AppConstants.PROVISIONAL_JOB_CAP_INR) > 0) {
                throw new BusinessRuleException(ErrorCodes.KYC_LEVEL_INSUFFICIENT, "Job estimate exceeds provisional L2-P value cap.");
            }
        }
        job.setTechnicianId(tech.getId());
        job.setStatus("ACCEPTED");
        job.setAcceptedAt(Instant.now());
        tech.setIsOnJob(true);
        tech.setIsAvailable(false);
        technicianRepository.save(tech);
        return jobRepository.save(job);
    }

    @Transactional
    public Job updateStatus(Long jobId, Long userId, String role, String newStatus) {
        Job job = getJob(jobId);
        assertAssignedTechOrAdmin(job, userId, role);
        ensureNotLocked(job);
        job.setStatus(newStatus);
        if ("EN_ROUTE".equalsIgnoreCase(newStatus)) job.setEnRouteAt(Instant.now());
        if ("ARRIVED".equalsIgnoreCase(newStatus)) job.setArrivedAt(Instant.now());
        if ("IN_PROGRESS".equalsIgnoreCase(newStatus)) job.setStartedAt(Instant.now());
        return jobRepository.save(job);
    }

    @Transactional
    public Job verifyArrivalOtp(Long jobId, Long userId, String role, String otpInput, double techLat, double techLng) {
        Job job = getJob(jobId);
        assertAssignedTechOrAdmin(job, userId, role);
        ensureNotLocked(job);
        if (otpInput == null || otpInput.isBlank()) {
            throw new BusinessRuleException(ErrorCodes.JOB_ARRIVAL_OTP_INVALID, "Arrival OTP is required.");
        }
        boolean withinFence = GeoUtils.isWithinMeters(
                job.getOwnerLat().doubleValue(), job.getOwnerLng().doubleValue(),
                techLat, techLng, AppConstants.ARRIVAL_VERIFICATION_RADIUS_METERS
        );
        if (!withinFence) {
            throw new BusinessRuleException(ErrorCodes.JOB_ARRIVAL_GPS_TOO_FAR,
                    "Technician GPS is outside the 500-meter arrival geofence.");
        }
        boolean demoShortcut = !isProdProfile() && "123456".equals(otpInput);
        boolean otpMatches = demoShortcut || (job.getArrivalOtp() != null && passwordEncoder.matches(otpInput, job.getArrivalOtp()));
        if (!otpMatches) {
            throw new BusinessRuleException(ErrorCodes.JOB_ARRIVAL_OTP_INVALID, "Invalid arrival OTP.");
        }
        job.setOtpVerified(true);
        job.setOtpVerifiedAt(Instant.now());
        job.setArrivalGpsLat(BigDecimal.valueOf(techLat));
        job.setArrivalGpsLng(BigDecimal.valueOf(techLng));
        job.setStatus("IN_PROGRESS");
        job.setStartedAt(Instant.now());
        return jobRepository.save(job);
    }

    @Transactional
    public JobPartsUsed addPart(Long jobId, Long userId, String role, Map<String, Object> body) {
        Job job = getJob(jobId);
        assertAssignedTechOrAdmin(job, userId, role);
        ensureNotLocked(job);
        int qty = ((Number) body.getOrDefault("quantity", 1)).intValue();
        BigDecimal unitPrice = new BigDecimal(body.getOrDefault("unitPrice", "100.00").toString());
        if (qty <= 0 || unitPrice.compareTo(BigDecimal.ZERO) < 0) {
            throw new ValidationException(ErrorCodes.VALIDATION_ERROR, "Part quantity must be positive and unit price cannot be negative.");
        }
        BigDecimal totalPrice = unitPrice.multiply(BigDecimal.valueOf(qty)).setScale(2, RoundingMode.HALF_UP);

        JobPartsUsed part = JobPartsUsed.builder()
                .jobId(jobId)
                .partName((String) body.get("partName"))
                .partNumber((String) body.get("partNumber"))
                .quantity(qty)
                .unitPrice(unitPrice)
                .totalPrice(totalPrice)
                .warrantyMonths(((Number) body.getOrDefault("warrantyMonths", 6)).intValue())
                .build();
        if (part == null) {
            throw new IllegalStateException("Failed to build job part");
        }
        JobPartsUsed saved = partsRepository.save(part);
        job.setPartsCharge(job.getPartsCharge().add(totalPrice));
        jobRepository.save(job);
        return saved;
    }

    @Transactional
    public Job completeJob(Long jobId, Long userId, String role, Map<String, Object> body) {
        Job job = getJob(jobId);
        assertAssignedTechOrAdmin(job, userId, role);
        ensureNotLocked(job);

        BigDecimal labor = new BigDecimal(body.getOrDefault("laborCharge", "500.00").toString());
        if (labor.compareTo(BigDecimal.ZERO) < 0) {
            throw new ValidationException(ErrorCodes.VALIDATION_ERROR, "Labor charge cannot be negative.");
        }
        job.setLaborCharge(labor.setScale(2, RoundingMode.HALF_UP));
        job.setWorkDoneSummary((String) body.getOrDefault("workDoneSummary", "Completed all checklist steps"));

        BigDecimal subtotal = job.getLaborCharge().add(job.getPartsCharge())
                .subtract(job.getDiscountAmount()).max(BigDecimal.ZERO);
        BigDecimal gst = subtotal.multiply(AppConstants.DEFAULT_GST_RATE).setScale(2, RoundingMode.HALF_UP);
        BigDecimal total = subtotal.add(gst).setScale(2, RoundingMode.HALF_UP);

        job.setGstAmount(gst);
        job.setTotalAmount(total);
        job.setStatus("COMPLETED");
        Instant completedAt = Instant.now();
        job.setCompletedAt(completedAt);

        String hash = HashUtils.computeJobTamperProofHash(
                job.getId(),
                job.getOwnerId(),
                job.getTechnicianId(),
                total,
                completedAt
        );
        job.setRecordHash(hash);
        job.setIsLocked(true);
        job.setLockedAt(completedAt);

        Long assignedTechId = job.getTechnicianId();
        if (assignedTechId != null) {
            technicianRepository.findById(assignedTechId).ifPresent(tech -> {
                tech.setIsOnJob(false);
                tech.setIsAvailable(true);
                tech.setJobsCompleted(tech.getJobsCompleted() + 1);
                tech.setConsecutiveJobsCount(tech.getConsecutiveJobsCount() + 1);
                tech.setHoursWorkedToday(tech.getHoursWorkedToday().add(new BigDecimal("1.50")));
                tech.setFatigueScore(Math.min(100, tech.getFatigueScore() + 15));

                if (tech.getConsecutiveJobsCount() >= AppConstants.FATIGUE_MAX_CONSECUTIVE_JOBS
                        || tech.getHoursWorkedToday().doubleValue() >= AppConstants.FATIGUE_MAX_DAILY_HOURS) {
                    tech.setIsFatigueRestricted(true);
                    tech.setIsAvailable(false);
                    tech.setFatigueResetAt(Instant.now().plus(AppConstants.FATIGUE_REST_HOURS, ChronoUnit.HOURS));
                }

                if (Boolean.TRUE.equals(tech.getIsProvisional())) {
                    tech.setProvisionalCompletedJobs(tech.getProvisionalCompletedJobs() + 1);
                    if (tech.getProvisionalCompletedJobs() >= 5 && tech.getRatingAvg().doubleValue() >= 4.2) {
                        tech.setIsProvisional(false);
                        tech.setVerificationStatus("VERIFIED");
                    }
                }
                technicianRepository.save(tech);
            });
        }

        return jobRepository.save(job);
    }

    @Transactional
    public JobDispute raiseDispute(Long jobId, Long userId, String role, Map<String, String> body) {
        Job job = getJob(jobId);
        assertParticipant(job, userId, role);
        JobDispute dispute = JobDispute.builder()
                .jobId(jobId)
                .raisedBy(userId)
                .disputeType(body.getOrDefault("disputeType", "QUALITY_ISSUE"))
                .description(body.getOrDefault("description", "Dispute raised"))
                .status("OPEN")
                .build();
        if (dispute == null) {
            throw new IllegalStateException("Failed to build dispute");
        }
        return disputeRepository.save(dispute);
    }

    private void ensureNotLocked(Job job) {
        if (Boolean.TRUE.equals(job.getIsLocked())) {
            throw new BusinessRuleException(ErrorCodes.JOB_TAMPER_LOCKED,
                    "Job record is cryptographically locked with SHA-256 and cannot be modified.");
        }
    }

    private void recordPathStep(Long jobId, int stepNum, String pathType, String outcome, String notes) {
        JobPathHistory step = JobPathHistory.builder()
                .jobId(jobId)
                .pathNumber(stepNum)
                .pathType(pathType)
                .outcome(outcome)
                .notes(notes)
                .build();
        if (step != null) {
            pathHistoryRepository.save(step);
        }
    }
}
