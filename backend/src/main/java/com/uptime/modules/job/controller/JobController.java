package com.uptime.modules.job.controller;

import com.uptime.common.constants.ApiRoutes;
import com.uptime.common.response.ApiResponse;
import com.uptime.modules.job.entity.Job;
import com.uptime.modules.job.entity.JobDispute;
import com.uptime.modules.job.entity.JobPartsUsed;
import com.uptime.modules.job.service.JobService;
import com.uptime.security.CurrentUser;
import com.uptime.security.CustomUserDetails;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping(ApiRoutes.JOBS)
@RequiredArgsConstructor
public class JobController {

    private final JobService jobService;

    @PostMapping
    public ResponseEntity<ApiResponse<Map<String, Object>>> createJob(
            @CurrentUser CustomUserDetails currentUser,
            @RequestBody Map<String, Object> body) {
        return ResponseEntity.ok(ApiResponse.success(jobService.createJob(currentUser.getId(), body)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<Job>> getJob(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.getJobAuthorized(id, currentUser.getId(), currentUser.getRole())));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<List<Job>>> listMyJobs(@CurrentUser CustomUserDetails currentUser) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.listJobsForUser(currentUser.getId(), currentUser.getRole())));
    }

    @GetMapping("/open")
    public ResponseEntity<ApiResponse<List<Job>>> listOpenJobs() {
        return ResponseEntity.ok(ApiResponse.success(jobService.listOpenJobsForTechnicians()));
    }

    @PostMapping("/{id}/choose-path")
    public ResponseEntity<ApiResponse<Job>> choosePath(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser,
            @RequestBody Map<String, String> body) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.choosePath(id, currentUser.getId(), currentUser.getRole(), body.get("resolutionPath"))));
    }

    @PostMapping("/{id}/escalate")
    public ResponseEntity<ApiResponse<Job>> escalatePath(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser,
            @RequestBody Map<String, String> body) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.escalatePath(id, currentUser.getId(), currentUser.getRole(), body.get("targetPath"), body.get("reason"))));
    }

    @GetMapping("/{id}/path-status")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getPathStatus(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.getPathStatus(id, currentUser.getId(), currentUser.getRole())));
    }

    @PutMapping("/{id}/accept")
    public ResponseEntity<ApiResponse<Job>> acceptJob(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser) {
        return ResponseEntity.ok(ApiResponse.success(jobService.acceptJob(id, currentUser.getId())));
    }

    @PutMapping("/{id}/enroute")
    public ResponseEntity<ApiResponse<Job>> markEnRoute(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.updateStatus(id, currentUser.getId(), currentUser.getRole(), "EN_ROUTE")));
    }

    @PutMapping("/{id}/arrive")
    public ResponseEntity<ApiResponse<Job>> markArrived(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.updateStatus(id, currentUser.getId(), currentUser.getRole(), "ARRIVED")));
    }

    @PostMapping("/{id}/otp-verify")
    public ResponseEntity<ApiResponse<Job>> verifyArrivalOtp(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser,
            @RequestBody Map<String, Object> body) {
        String otp = body.get("otp") != null ? body.get("otp").toString() : null;
        Object latObj = body.get("lat");
        Object lngObj = body.get("lng");
        if (!(latObj instanceof Number) || !(lngObj instanceof Number)) {
            throw new com.uptime.common.exceptions.ValidationException(
                    com.uptime.common.constants.ErrorCodes.VALIDATION_ERROR,
                    "Valid numeric GPS coordinates (lat, lng) are required.");
        }
        double lat = ((Number) latObj).doubleValue();
        double lng = ((Number) lngObj).doubleValue();
        if (Double.isNaN(lat) || Double.isNaN(lng) || lat < -90.0 || lat > 90.0 || lng < -180.0 || lng > 180.0) {
            throw new com.uptime.common.exceptions.ValidationException(
                    com.uptime.common.constants.ErrorCodes.VALIDATION_ERROR,
                    "GPS coordinates out of range: lat must be [-90, 90] and lng must be [-180, 180].");
        }
        return ResponseEntity.ok(ApiResponse.success(
                jobService.verifyArrivalOtp(id, currentUser.getId(), currentUser.getRole(), otp, lat, lng)));
    }

    @PutMapping("/{id}/start")
    public ResponseEntity<ApiResponse<Job>> startJob(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.updateStatus(id, currentUser.getId(), currentUser.getRole(), "IN_PROGRESS")));
    }

    @PostMapping("/{id}/parts")
    public ResponseEntity<ApiResponse<JobPartsUsed>> addPart(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser,
            @RequestBody Map<String, Object> body) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.addPart(id, currentUser.getId(), currentUser.getRole(), body)));
    }

    @PutMapping("/{id}/complete")
    public ResponseEntity<ApiResponse<Job>> completeJob(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser,
            @RequestBody Map<String, Object> body) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.completeJob(id, currentUser.getId(), currentUser.getRole(), body)));
    }

    @PostMapping("/{id}/dispute")
    public ResponseEntity<ApiResponse<JobDispute>> raiseDispute(
            @PathVariable Long id,
            @CurrentUser CustomUserDetails currentUser,
            @RequestBody Map<String, String> body) {
        return ResponseEntity.ok(ApiResponse.success(
                jobService.raiseDispute(id, currentUser.getId(), currentUser.getRole(), body)));
    }
}
