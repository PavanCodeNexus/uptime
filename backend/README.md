# UPTIME Backend — Spring Boot 3.3.5 REST & WebSocket Server

> Core API, Matching Engine, Real-Time Dispatch, and Cloud Integration Layer for the **UPTIME** platform.  
> **Live Deployment (Render Cloud):** https://uptime-backend-38vn.onrender.com/api/v1/health

---

## 1. Architecture Overview

```mermaid
flowchart LR
    Client["5 Clients (3 Web + 2 Flutter)"] -->|"HTTPS / WSS"| SEC["SecurityConfig + RateLimitFilter + JwtAuthFilter (RS256)"]
    SEC --> CTRL["18 REST Controllers (93 APIs) + STOMP /ws"]
    CTRL --> SVC["Domain Services (Matching, Job, KYC, Call, Payment, AI)"]
    SVC --> DB["Supabase PostgreSQL 17.11 + PostGIS (148 Tables, Flyway V1-V20)"]
    SVC --> REDIS["Upstash Redis REST (OTP, Lockouts, Refresh Tokens, Calls)"]
    SVC --> EXT["Gemini AI • 2Factor/Twilio • Agora RTC • Razorpay • Brevo • Cloudinary"]
```

---

## 2. Package Structure (`src/main/java/com/uptime`)

```text
com/uptime/
├── UptimeApplication.java
├── config/
│   ├── SecurityConfig.java          # RS256 JWT filter chain, explicit public auth allowlist, prod H2/Swagger gates
│   ├── CorsConfig.java              # Origin trimming + allowedOriginPatterns for Vercel & localhost
│   └── WebSocketConfig.java         # STOMP /ws with mandatory RS256 JWT verification on CONNECT
├── security/
│   ├── JwtTokenProvider.java        # 2048-bit RSA RS256 signer/verifier + TEMP_2FA scope
│   ├── JwtAuthFilter.java           # Bearer token parser & SecurityContext population
│   ├── RateLimitFilter.java         # Request throttling guard
│   └── UpstashRedisStore.java       # Upstash REST API client with automatic local TTL fallback
├── common/                          # ApiResponse, ErrorCodes, PhoneUtils (DPDP Guard), GeoUtils
└── modules/
    ├── auth/                        # AuthController, AuthService, OTPService, TwoFactorSmsClient, TwilioSmsClient
    ├── ai/                          # AIController, Gemini fault triage, guided copilot, cost banding
    ├── call/                        # CallController, CallSessionService (IDOR guard), AgoraRtcTokenBuilder (006)
    ├── job/                         # JobController, JobService, 415V LOTO, 6-digit Arrival OTP, Disputes
    ├── matching/                    # MatchingController, MatchingService, ScoringEngine (40/60, 60/40, 35/65)
    ├── technician/                  # TechnicianController (23 APIs), DigiLocker KYC, Selfie Liveness, UPI Penny-Drop, Fatigue Guard
    ├── payment/                     # PaymentController, Razorpay Escrow, 18% GST Invoice, 88% IMPS Ledger
    ├── rating/                      # RatingController, BlindMutualRating (simultaneous reveal)
    ├── asset/                       # IndustryAssetController, AssetRecord repository
    ├── notification/                # NotificationController, BrevoEmailService (non-blocking async)
    ├── admin/                       # AdminController (2FA login, KYC queue, immutable audit logs)
    ├── tracking/                    # TrackingController (PostGIS live GPS telemetry)
    ├── insurance/                   # InsuranceController (warranties & breakdown protection)
    ├── marketplace/                 # MarketplaceController (OEM spare parts & fitment)
    ├── user/                        # UserController, User repository
    ├── video/                       # VideoConsultationController
    ├── wiki/                        # WikiController (technical knowledge base)
    └── health/                      # HealthController (/api/v1/health)
```

---

## 3. REST API Summary (18 Controllers / 93 Endpoints)

| Controller | Base Path | Endpoints | Highlights |
|---|---|---:|---|
| `TechnicianController` | `/api/v1/technicians` | 23 | Duty toggle, DigiLocker KYC, DPDP 12-digit guard, Liveness, UPI ₹1 penny-drop |
| `JobController` | `/api/v1/jobs` | 14 | Lifecycle CRUD, 3-path routing, LOTO, Arrival OTP, parts, completion, disputes |
| `AdminController` | `/api/v1/admin` | 8 | 2-step 2FA auth, KYC approval/rejection, immutable audit log |
| `AuthController` | `/api/v1/auth` | 6 | Send OTP, verify OTP, signup, refresh token, logout, `/me` |
| `AIController` | `/api/v1/ai` | 6 | Gemini fault triage, copilot steps, cost estimation |
| `UserController` | `/api/v1/users` | 5 | Owner profiles & saved addresses |
| `PaymentController` | `/api/v1/payments` | 4 | Razorpay escrow order, webhook, 18% GST, IMPS payout |
| `RatingController` | `/api/v1/ratings` | 4 | Blind mutual 5-star ratings with simultaneous reveal |
| `NotificationController` | `/api/v1/notifications` | 4 | Alerts list, unread counts, mark read |
| `InsuranceController` | `/api/v1/insurance` | 4 | AMC/protection plans, warranty revisit claims |
| `CallController` | `/api/v1/calls` | 3 | Participant-verified Agora `006` RTC token, end call, status |
| `IndustryAssetController` | `/api/v1/assets` | 3 | Machinery/fleet registry & health scores |
| `MarketplaceController` | `/api/v1/marketplace` | 3 | OEM spare parts catalog & compatibility checks |
| `WikiController` | `/api/v1/wiki` | 2 | Technical repair guides |
| `MatchingController` | `/api/v1/matching` | 1 | Domain-adaptive ranked technician candidates |
| `TrackingController` | `/api/v1/tracking` | 1 | Live GPS coordinates & ETA |
| `VideoConsultationController` | `/api/v1/consultations` | 1 | Scheduled video diagnostics |
| `HealthController` | `/api/v1/health` | 1 | Health & tagline heartbeat |

Interactive OpenAPI Docs: https://uptime-backend-38vn.onrender.com/swagger-ui.html

---

## 4. Database & Flyway Migrations (`V1`–`V20`)

- **Engine:** Supabase PostgreSQL 17.11 + PostGIS (`aws-0-ap-south-1.pooler.supabase.com:5432`)
- **Migrations:** `src/main/resources/db/migration/V1__*.sql` through `V20__supabase_rls_postgis_and_84_screen_sync.sql`
- **Tables:** 148 PostgreSQL tables (Flyway `V1`–`V20` + Supabase managed schemas) + PostGIS GiST indexes + Supabase RLS policies
- **JPA Layer:** 22 `@Entity` classes and 22 Spring Data JPA repositories with HikariCP tuned (`maximum-pool-size: 5`) for Render Free Tier stability

---

## 5. Environment Variables

Copy `.env.example` to `.env` for local development (never commit `.env`):

| Category | Variables |
|---|---|
| **Runtime** | `SPRING_PROFILES_ACTIVE=demo`, `PORT=8080`, `CORS_ALLOWED_ORIGINS` |
| **Database (Supabase)** | `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `DB_DRIVER=org.postgresql.Driver` |
| **Redis (Upstash)** | `UPSTASH_REDIS_REST_URL`, `UPSTASH_REDIS_REST_TOKEN` |
| **AI (Gemini)** | `GEMINI_API_KEY`, `GEMINI_MODEL=gemini-2.0-flash` |
| **Mobile OTP** | `TWOFACTOR_API_KEY`, `TWOFACTOR_SMS_TEMPLATE` (optional), `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_FROM_NUMBER` |
| **Agora Video/Audio** | `AGORA_APP_ID`, `AGORA_APP_CERTIFICATE` |
| **Payments & Media** | `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` |
| **Email (Brevo)** | `BREVO_API_KEY`, `BREVO_SENDER_EMAIL`, `BREVO_SENDER_NAME` |

---

## 6. Local Run, Docker & Testing

### Local Development (Windows PowerShell)
```powershell
cd backend
.\run-with-env.ps1
```

### Run Full JUnit 5 Test Suite (18 / 18 Tests)
```powershell
cd backend
.\mvnw.cmd test -o
```
Includes: `ScoringEngineTest`, `AuthFlowTest`, `CallTokenTest`, `JobLifecycleTest`, `PaymentCalculationTest`, `BlindRatingTest`, and `UptimeApplicationTests`.

### Production Docker Image (Render Blueprint)
Defined in [`Dockerfile`](Dockerfile) (`maven:3.9.9-eclipse-temurin-17-alpine` build stage + `eclipse-temurin:17-jre-alpine` non-root runtime tuned with `-XX:MaxRAMPercentage=70.0 -XX:+UseSerialGC`) and root [`render.yaml`](../render.yaml).
