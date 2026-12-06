# UPTIME — Phase 1 Code Audit Report

**Audit Date:** 2026-12-06  
**Scope:** Backend (`uptime-backend`), Web Portals (`owner-web`, `tech-web`, `admin-web`), Mobile Apps (`owner-app`, `technician-app`), and Deployment (`render.yaml`).

---

## Confirmed Findings

### BUG-01 — Render Deployment Uses `APP_ENV=demo`
- **Severity:** **Critical**
- **File & Line:** [render.yaml](file:///f:/uptime/render.yaml#L11-L12)
- **Root Cause:** `APP_ENV` is hardcoded to `demo` in `render.yaml`, activating demo OTP/payment fallbacks instead of strict `prod` enforcement.
- **Expected Behaviour:** Production deployment runs with `APP_ENV=prod` and fails startup if required secrets (`JWT_PRIVATE_KEY`, `JWT_PUBLIC_KEY`, `RAZORPAY_*`, `KYC_SIGNING_SECRET`, etc.) are missing.
- **Actual Behaviour:** Render boots in `demo` profile.
- **Recommended Fix:** Update `render.yaml` to `APP_ENV: prod` once all `sync: false` secrets are verified in the Render dashboard.

### BUG-02 — Concurrent `acceptJob` Race Condition (No Locking)
- **Severity:** **Critical**
- **File & Line:** [JobService.java](file:///f:/uptime/backend/src/main/java/com/uptime/modules/job/service/JobService.java#L231-L265)
- **Root Cause:** `acceptJob(Long jobId, Long userId)` reads `Job` via `getJob(jobId)` without pessimistic row locking (`@Lock(LockModeType.PESSIMISTIC_WRITE)`), `@Version` optimistic locking, or an atomic conditional `UPDATE`.
- **Expected Behaviour:** Exactly one technician wins an open job; concurrent callers receive a conflict (`409` / `BusinessRuleException`).
- **Actual Behaviour:** Two simultaneous `acceptJob` requests can both pass `job.getTechnicianId() == null` and overwrite each other.
- **Recommended Fix:** Add `@Version` on `Job` and/or a `@Lock(LockModeType.PESSIMISTIC_WRITE)` repository query `findByIdForUpdate(Long id)` in `JobService.acceptJob`, plus an integration test for concurrent acceptance.

### BUG-03 — Incomplete Technician Eligibility Checks in `acceptJob`
- **Severity:** **High**
- **File & Line:** [JobService.java](file:///f:/uptime/backend/src/main/java/com/uptime/modules/job/service/JobService.java#L241-L257)
- **Root Cause:** `acceptJob` checks `isFatigueRestricted`, `verificationLevel >= 2`, and `isProvisional` caps, but does **not** verify `tech.getIsOnline()`, `tech.getIsAvailable()`, `!Boolean.TRUE.equals(tech.getIsOnJob())`, or service-area radius.
- **Expected Behaviour:** Offline, unavailable, already-on-job, or out-of-radius technicians are rejected server-side.
- **Actual Behaviour:** An offline or already-busy technician can accept a second job.
- **Recommended Fix:** Enforce `isOnline`, `isAvailable`, `!isOnJob`, and `distanceKm <= serviceRadiusKm` inside `JobService.acceptJob`.

### BUG-04 — Default Hyderabad GPS Coordinates in `JobController.verifyArrivalOtp`
- **Severity:** **High**
- **File & Line:** [JobController.java](file:///f:/uptime/backend/src/main/java/com/uptime/modules/job/controller/JobController.java#L95-L105)
- **Root Cause:** `verifyArrivalOtp` falls back to `17.3850, 78.4867` (Hyderabad) when `lat`/`lng` are omitted from the JSON body.
- **Expected Behaviour:** Missing, non-numeric, or out-of-range (`lat` outside `[-90, 90]`, `lng` outside `[-180, 180]`) coordinates are rejected with `400 Bad Request` (`ValidationException`).
- **Actual Behaviour:** Omitting `lat`/`lng` silently substitutes Hyderabad coordinates.
- **Recommended Fix:** Require `lat` and `lng` in `JobController.verifyArrivalOtp` and validate `[-90, 90]` / `[-180, 180]` with unit tests.

### BUG-05 — Technician Availability Can Be Set `true` While On Active Job
- **Severity:** **High**
- **File & Line:** [TechnicianService.java](file:///f:/uptime/backend/src/main/java/com/uptime/modules/technician/service/TechnicianService.java#L66-L76)
- **Root Cause:** `updateAvailability` checks `isFatigueRestricted`, but does not check `Boolean.TRUE.equals(tech.getIsOnJob())`.
- **Expected Behaviour:** A technician currently assigned to an active job cannot set `isAvailable = true`.
- **Actual Behaviour:** A busy technician can mark themselves available for new dispatches.
- **Recommended Fix:** Reject `isAvailable = true` when `Boolean.TRUE.equals(tech.getIsOnJob())` and add a unit test.

---

## Implementation Plan (Awaiting Your Approval)
1. **Phase 2A (`JobController.java`):** Remove Hyderabad fallback coordinates; enforce `lat` (`-90..90`) & `lng` (`-180..180`) validation.
2. **Phase 2B (`JobService.java` & `JobRepository.java`):** Add pessimistic/optimistic locking on `acceptJob` + enforce `isOnline`, `isAvailable`, `!isOnJob`, and service radius checks.
3. **Phase 2C (`TechnicianService.java`):** Block `isAvailable = true` while `isOnJob == true`.
4. **Phase 2D (`render.yaml`):** Switch `APP_ENV` to `prod` (after confirming Render env vars).
5. **Phase 5:** Add JUnit regression & concurrency tests, run `.\mvnw.cmd test`, and generate `BUG_FIX_LOG.md` & `TEST_RESULTS.md`.
