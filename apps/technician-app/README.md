# UPTIME Technician Mobile App (`apps/technician-app`)

> Flutter 3.x + Material 3 + Riverpod 2.x Android Application for Field Specialists  
> **Cloud Backend:** `https://uptime-backend-38vn.onrender.com/api/v1`  
> **Release Artifact:** `releases/UPTIME-Technician-release.apk` (48.50 MB, official UPTIME app icon, cloud-wired)

---

## 1. Architecture & Core Features

- **State Management:** Riverpod 2.x (`Provider`, `FutureProvider.autoDispose`, `AsyncNotifierProvider.autoDispose`)
- **Networking:** Dio HTTP client with RS256 JWT `AuthInterceptor` + live STOMP WebSocket client (`wss://uptime-backend-38vn.onrender.com/ws`)
- **Key Workflows:**
  1. **Enforced Phone OTP Sign-In:** Strict 10-digit phone + 6-digit OTP verification against the live Spring Boot Auth API (no demo bypass).
  2. **3-Step Aadhaar e-KYC & Verification:** DigiLocker Aadhaar initiation (DPDP Act 2023 **12-digit raw Aadhaar blocker** — only masked last-4 digits stored), Selfie Liveness verification, and UPI ₹1 Penny-Drop payout verification.
  3. **ISO 45001 Shift Fatigue Guard:** Tracks shift duration & consecutive dispatches; displays mandatory rest lockout when `isFatigueRestricted == true`.
  4. **Field Execution & Safety Interlocks:** Live SOS Dispatch Radar, **Live Agora Audio/Video Diagnostic Call Sheet**, 6-digit Arrival OTP check, mandatory 415V LOTO checklist, Before/After photo proof upload, Notifications Center, and 88% IMPS Earnings Ledger.

---

## 2. Test & Release APK Build

### Run Widget & Flow Tests (5 / 5 Passing)
```bash
cd apps/technician-app
flutter pub get
flutter test --no-pub
```

### Build Cloud-Connected Android Release APK
```bash
cd apps/technician-app
flutter build apk --release \
  --dart-define=FLAVOR=production \
  --dart-define=API_URL=https://uptime-backend-38vn.onrender.com/api/v1 \
  --dart-define=WS_URL=wss://uptime-backend-38vn.onrender.com/ws
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk` (copied to `releases/UPTIME-Technician-release.apk`).
