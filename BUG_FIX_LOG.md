# UPTIME — Bug Fix Log

| Bug ID | Severity | File | Fix Applied |
| :--- | :---: | :--- | :--- |
| **BUG-01** | **Critical** | [render.yaml](file:///f:/uptime/render.yaml#L11-L12) | Changed `APP_ENV` from `demo` to `prod`. |
| **BUG-02** | **Critical** | [JobRepository.java](file:///f:/uptime/backend/src/main/java/com/uptime/modules/job/repository/JobRepository.java#L16-L18), [JobService.java](file:///f:/uptime/backend/src/main/java/com/uptime/modules/job/service/JobService.java#L231-L236) | Added `@Lock(LockModeType.PESSIMISTIC_WRITE)` `findByIdForUpdate` in `JobRepository` and used it in `JobService.acceptJob`. |
| **BUG-03** | **High** | [JobService.java](file:///f:/uptime/backend/src/main/java/com/uptime/modules/job/service/JobService.java#L248-L270) | Enforced `isOnline`, `isAvailable`, `!isOnJob`, and `distanceKm <= serviceRadiusKm` inside `JobService.acceptJob`. |
| **BUG-04** | **High** | [JobController.java](file:///f:/uptime/backend/src/main/java/com/uptime/modules/job/controller/JobController.java#L95-L116) | Removed Hyderabad fallback (`17.3850, 78.4867`); required numeric `lat` `[-90, 90]` and `lng` `[-180, 180]`. |
| **BUG-05** | **High** | [TechnicianService.java](file:///f:/uptime/backend/src/main/java/com/uptime/modules/technician/service/TechnicianService.java#L66-L80) | Rejected `isAvailable = true` when `Boolean.TRUE.equals(tech.getIsOnJob())`. |
