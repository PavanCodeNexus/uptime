# UPTIME — Test Results

- **Backend JUnit (`.\mvnw.cmd test`):** **30 / 30 passed** (`0` failures, `0` errors) — includes 2 new regression tests in `SecurityHardeningTest`:
  - `technicianOnActiveJobCannotMarkAvailable` (BUG-05)
  - `arrivalOtpControllerRejectsMissingOrInvalidGpsCoordinates` (BUG-04)
- **Web Production Builds (`tsc --noEmit && vite build`):** **3 / 3 passed** (`owner-web`, `tech-web`, `admin-web`).
- **Owner Flutter Tests (`flutter test --no-pub`):** **10 / 10 passed**.
- **Technician Flutter Tests (`flutter test --no-pub`):** **7 / 7 passed**.
