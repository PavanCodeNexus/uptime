# UPTIME Owner Mobile App (`apps/owner-app`)

> Flutter 3.x + Material 3 + Riverpod 2.x Android Application for Asset Owners & Plant Supervisors  
> **Cloud Backend:** `https://uptime-backend-38vn.onrender.com/api/v1`  
> **Release Artifact:** `releases/UPTIME-Owner-release.apk` (48.49 MB, official UPTIME app icon, cloud-wired)

---

## 1. Architecture & Core Features

- **State Management:** Riverpod 2.x (`Provider`, `FutureProvider.autoDispose`, `AsyncNotifierProvider.autoDispose`)
- **Networking:** Dio HTTP client with RS256 JWT `AuthInterceptor` + live STOMP WebSocket client (`wss://uptime-backend-38vn.onrender.com/ws`)
- **Key Workflows:**
  1. **Live Phone OTP Authentication:** 10-digit Indian mobile validation + 6-digit live OTP via 2Factor.in / Spring Boot Auth API.
  2. **Multi-Sector Fault Reporting & Gemini AI Triage:** Industrial, Automobile, and Electronics fault diagnostics with root-cause summary, LOTO safety warning, and INR cost band.
  3. **3-Path Resolution & 40/60 Matching:** Free AI Copilot, Live Agora Audio/Video Diagnostic Calls (`/api/v1/calls/{jobId}/token`), or Direct Specialist Dispatch (fatigue-restricted technicians excluded).
  4. **Repair Transparency:** Live GPS tracking, 6-digit Arrival OTP, **Before/After Repair Evidence (Cloudinary) Viewer**, 18% GST Invoice, Razorpay Escrow Checkout, and Blind Mutual Rating.

---

## 2. Test & Release APK Build

### Run Widget & Flow Tests (4 / 4 Passing)
```bash
cd apps/owner-app
flutter pub get
flutter test --no-pub
```

### Build Cloud-Connected Android Release APK
```bash
cd apps/owner-app
flutter build apk --release \
  --dart-define=FLAVOR=production \
  --dart-define=API_URL=https://uptime-backend-38vn.onrender.com/api/v1 \
  --dart-define=WS_URL=wss://uptime-backend-38vn.onrender.com/ws
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk` (copied to `releases/UPTIME-Owner-release.apk`).
