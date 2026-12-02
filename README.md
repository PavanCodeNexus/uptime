# UPTIME — AI-Assisted On-Demand Technician Dispatch & Repair Platform

> **"Downtime ends here."** | **"Fix faster. Run longer."**

[![Backend Build](https://img.shields.io/badge/Spring%20Boot-3.3.5%20%7C%20Java%2017-6DB33F?logo=springboot&logoColor=white)](backend/)
[![Database](https://img.shields.io/badge/Supabase-PostgreSQL%2017.11%20%2B%20PostGIS-3ECF8E?logo=supabase&logoColor=white)](backend/src/main/resources/db/migration/)
[![Web Portals](https://img.shields.io/badge/React%2018-TypeScript%20%2B%20Vite%20%2B%20Tailwind-61DAFB?logo=react&logoColor=black)](apps/)
[![Mobile Apps](https://img.shields.io/badge/Flutter%203-Android%20Release%20APKs-02569B?logo=flutter&logoColor=white)](apps/owner-app/)
[![Live API](https://img.shields.io/badge/Render%20API-Live-46E3B7?logo=render&logoColor=black)](https://uptime-backend-38vn.onrender.com/actuator/health)
[![Tests](https://img.shields.io/badge/Tests-18%20JUnit%20%7C%209%20Flutter%20%7C%2019%20E2E-success)](#10-testing--verification)

**UPTIME** is a full-stack, multi-channel, AI-assisted on-demand technician dispatch and repair-management ecosystem engineered for three high-impact sectors in India:

1. **Industrial & MSME Machinery** — CNC spindles, hydraulic presses, air compressors, PLCs, and 415V three-phase panels.
2. **Automobiles & Commercial Fleets** — EVs, commercial trucks, passenger vehicles, and roadside ECU/mechanical breakdowns.
3. **Electronics & Commercial Appliances** — High-density PCBs, inverter HVAC, UPS systems, and precision equipment.

---

## Live Cloud Links

| Service | Live URL / Artifact | Status |
|---|---|---|
| **Backend API (Render Cloud)** | https://uptime-backend-38vn.onrender.com/api/v1/health | Live (`HTTP 200`) |
| **Health Actuator** | https://uptime-backend-38vn.onrender.com/actuator/health | Live (`UP`) |
| **Interactive Swagger / OpenAPI UI** | https://uptime-backend-38vn.onrender.com/swagger-ui.html | Live (93 Endpoints) |
| **Owner Android Release APK** | `releases/UPTIME-Owner-release.apk` (48.42 MB) | Built & Cloud-Wired |
| **Technician Android Release APK** | `releases/UPTIME-Technician-release.apk` (48.34 MB) | Built & Cloud-Wired |
| **Web Portals (Vercel Ready)** | `apps/owner-web`, `apps/tech-web`, `apps/admin-web` | Pre-configured `vercel.json` |

---

## Table of Contents

1. [System Architecture](#1-system-architecture)
2. [End-to-End Repair & Dispatch Workflow](#2-end-to-end-repair--dispatch-workflow)
3. [Complete Monorepo Structure](#3-complete-monorepo-structure)
4. [Technology Stack & Live Integrations](#4-technology-stack--live-integrations)
5. [Core Engineering Features](#5-core-engineering-features)
6. [Domain-Adaptive Technician Matching Algorithm](#6-domain-adaptive-technician-matching-algorithm)
7. [Backend REST API Reference (18 Controllers / 93 Endpoints)](#7-backend-rest-api-reference-18-controllers--93-endpoints)
8. [Database Architecture (Supabase PostgreSQL 17.11 + PostGIS)](#8-database-architecture-supabase-postgresql-1711--postgis)
9. [Security, Privacy & Safety Compliance](#9-security-privacy--safety-compliance)
10. [Testing & Verification](#10-testing--verification)
11. [Local Development Setup](#11-local-development-setup)
12. [Cloud Deployment (Render + Vercel + Android APKs)](#12-cloud-deployment-render--vercel--android-apks)
13. [Documentation Index & Academic Deliverables](#13-documentation-index--academic-deliverables)
14. [Project Team & Institution](#14-project-team--institution)

---

## 1. System Architecture

```mermaid
flowchart TD
    subgraph Clients["Multi-Channel Clients"]
        OW["Owner Web Portal<br/>React 18 + Vite (:3000)"]
        TW["Technician Workstation<br/>React 18 + Vite (:3001)"]
        AW["Admin Operations Console<br/>React 18 + Vite (:3002)"]
        OA["Owner Mobile App<br/>Flutter 3 Material 3"]
        TA["Technician Mobile App<br/>Flutter 3 Material 3"]
    end

    subgraph Backend["Spring Boot 3.3.5 Backend (Java 17 • Docker / Render)"]
        SEC["Spring Security Filter Chain<br/>RS256 JWT + RBAC + RateLimitFilter"]
        CTRL["18 REST Controllers (93 Endpoints)<br/>+ Authenticated STOMP WebSocket"]
        CORE["Domain Services<br/>ScoringEngine • MatchingService • JobService<br/>CallSessionService • BrevoEmailService"]
    end

    subgraph Data["Managed Data & Cache Layer"]
        PG["Supabase PostgreSQL 17.11 + PostGIS<br/>138 Tables (Flyway V1-V20) • 22 JPA Repos"]
        RD["Upstash Redis REST<br/>OTP Hashes • Lockouts • Refresh Tokens • Calls"]
    end

    subgraph Cloud["External Cloud APIs"]
        AI["Google Gemini AI<br/>Fault Triage & Costing"]
        OTP["2Factor.in / Twilio<br/>Live Mobile OTP"]
        RTC["Agora RTC<br/>Signed 006 Video/Audio Calls"]
        PAY["Razorpay & Cloudinary<br/>Escrow • 18% GST • Repair Proof"]
        MAIL["Brevo Email & OpenStreetMap<br/>Alerts • Free Live Maps"]
    end

    OW & TW & AW & OA & TA -->|"HTTPS REST / WSS STOMP"| SEC
    SEC --> CTRL --> CORE
    CORE -->|"JDBC SSL / HikariCP"| PG
    CORE -->|"REST TLS"| RD
    CORE --> AI & OTP & RTC & PAY & MAIL
```

---

## 2. End-to-End Repair & Dispatch Workflow

```mermaid
sequenceDiagram
    actor Owner as Asset Owner (Web/App)
    participant API as Spring Boot Backend
    participant AI as Gemini AI
    participant DB as Supabase PostGIS & Redis
    actor Tech as Field Specialist (Web/App)

    Owner->>API: 1. POST /api/v1/auth/send-otp & /verify-otp
    API->>DB: Store BCrypt OTP (Upstash Redis) + issue RS256 JWT
    API-->>Owner: Authenticated Session + Brevo Sign-In Email

    Owner->>API: 2. Report Fault + POST /api/v1/ai/triage
    API->>AI: Structured Fault Analysis (Severity, LOTO, Parts, INR)
    AI-->>Owner: Preliminary Diagnosis & Cost Band

    Owner->>API: 3. POST /api/v1/jobs (Book Breakdown)
    API->>DB: Save Job + PostGIS Radius Filter + ScoringEngine (40/60)
    API-->>Owner: Booking Email + 6-Digit Arrival OTP
    API-->>Tech: Live SOS Dispatch Offer (STOMP WebSocket)

    Tech->>API: 4. Accept Job + Optional Agora Video Triage Call
    Tech->>API: 5. Arrive at Plant -> Verify 6-Digit Arrival OTP + 415V LOTO
    Tech->>API: 6. Upload Before/After Proof (Cloudinary) -> Complete Job

    Owner->>API: 7. Razorpay Escrow Payment + 18% GST Invoice
    API-->>Tech: 88% Instant IMPS Ledger Credit
    Owner->>API: 8. Submit Blind Mutual Rating (Simultaneous Reveal)
```

---

## 3. Complete Monorepo Structure

```text
uptime/
├── backend/                                 # Spring Boot 3.3.5 (Java 17, Maven)
│   ├── Dockerfile                           # Multi-stage Maven 3.9.9 + Temurin 17 JRE (512MB tuned)
│   ├── pom.xml                              # Dependencies: JPA, Security, Flyway, JJWT, OpenAPI, WebSocket
│   ├── .env.example                         # Complete environment variable template
│   ├── run-with-env.ps1                     # Windows PowerShell local launcher with .env loading
│   └── src/
│       ├── main/java/com/uptime/
│       │   ├── config/                      # SecurityConfig, CorsConfig, WebSocketConfig (STOMP JWT)
│       │   ├── security/                    # JwtTokenProvider (RS256), JwtAuthFilter, UpstashRedisStore
│       │   ├── common/                      # ApiResponse, ErrorCodes, PhoneUtils (DPDP Guard), GeoUtils
│       │   └── modules/
│       │       ├── auth/                    # AuthController, OTPService, TwilioSmsClient, TwoFactorSmsClient
│       │       ├── ai/                      # AIController, Gemini fault triage & guided copilot
│       │       ├── call/                    # CallController, CallSessionService, AgoraRtcTokenBuilder (006)
│       │       ├── job/                     # JobController, JobService, LOTO, Arrival OTP, Disputes
│       │       ├── matching/                # MatchingController, MatchingService, ScoringEngine (40/60)
│       │       ├── technician/              # TechnicianController (23 APIs), DigiLocker KYC, Fatigue Guard
│       │       ├── payment/                 # PaymentController, Razorpay escrow, 18% GST, IMPS ledger
│       │       ├── rating/                  # RatingController, BlindMutualRating JPA entity/repo
│       │       ├── asset/                   # IndustryAssetController, AssetRecord JPA entity/repo
│       │       ├── notification/            # NotificationController, BrevoEmailService (async)
│       │       ├── admin/                   # AdminController (2FA login, KYC queue, immutable audit logs)
│       │       ├── tracking/                # TrackingController (PostGIS live GPS telemetry)
│       │       ├── insurance/               # InsuranceController (warranties & breakdown protection)
│       │       ├── marketplace/             # MarketplaceController (OEM spare parts & fitment)
│       │       ├── user/                    # UserController, User entity/repo
│       │       └── wiki/                    # WikiController (technical repair knowledge base)
│       ├── main/resources/
│       │   ├── application.yml              # Base config (${PORT:${SERVER_PORT:8080}})
│       │   ├── application-demo.yml         # Supabase PostgreSQL 17.11 + Flyway V1-V20
│       │   └── db/migration/                # V1__*.sql through V20__supabase_rls_postgis_and_84_screen_sync.sql
│       └── test/java/com/uptime/            # 7 JUnit 5 test suites (18/18 tests passing)
│
├── apps/
│   ├── owner-web/                           # React 18 + TS + Vite + Tailwind (:3000, Cobalt/Orange)
│   │   ├── vercel.json                      # Vercel monorepo deploy + SPA rewrites
│   │   └── src/
│   │       ├── components/LiveCallModal.tsx # Agora RTC + WebRTC camera/mic diagnostic call modal
│   │       └── pages/                       # Landing, Login, Dashboard, AiTriage, ReportFault, JobDetail,
│   │                                        # Assets, DigitalTwin, Marketplace, Wallet, Notifications, Wiki
│   ├── tech-web/                            # React 18 + TS + Vite + Tailwind (:3001, Pine Teal/Copper)
│   │   ├── vercel.json
│   │   └── src/
│   │       ├── components/LiveCallModal.tsx # Specialist Agora live video/audio call modal
│   │       └── pages/                       # Login, Home (Cockpit/Radar), Jobs, JobWork (LOTO+OSM+OTP),
│   │                                        # VerificationPage (3-Step Aadhaar e-KYC + DPDP Guard), Earnings
│   ├── admin-web/                           # React 18 + TS + Vite + Tailwind (:3002, Olive/Black/Brass)
│   │   ├── vercel.json
│   │   └── src/pages/                       # AdminAuth (2-Step), Overview (SVG Analytics), Dispatches,
│   │                                        # KycQueue, Technicians, Finance (Escrow), AdminSettings (Audit)
│   ├── owner-app/                           # Flutter 3 Material 3 Android App (Riverpod 2.x)
│   │   └── lib/features/                    # OTP Auth, AI Triage, 40/60 Matching, Evidence Viewer, Agora Calls
│   └── technician-app/                      # Flutter 3 Material 3 Android App (Riverpod 2.x)
│       └── lib/features/                    # OTP Auth, SOS Radar, 415V LOTO, 3-Step Aadhaar e-KYC, Notifications
│
├── packages/
│   └── shared/                              # Shared TypeScript API SDK, Auth Session & UI Kit
│       └── src/ui/TrackingCard.tsx          # Free interactive OpenStreetMap + PostGIS live radar
│
├── design-system/                           # 6 standalone HTML design-system & prototype showcases
├── docs/                                    # PRD, Architecture, Database, API, Security & Testing specs
├── releases/                                # Built Android Release APKs (local, gitignored)
├── render.yaml                              # 1-click Render Docker Blueprint for backend deployment
├── package.json                             # npm workspaces root for all 3 web portals + shared SDK
└── README.md                                # This documentation
```

---

## 4. Technology Stack & Live Integrations

| Layer | Technology | Purpose & Verification |
|---|---|---|
| **Backend Runtime** | Java 17, Spring Boot 3.3.5, Maven | 18 REST Controllers, 93 APIs, 22 JPA Repositories, STOMP WebSocket |
| **Primary Database** | Supabase PostgreSQL 17.11 + PostGIS | 138 tables across Flyway `V1`–`V20`, GiST spatial indexes, RLS |
| **Distributed Cache** | Upstash Redis REST API | Persistent BCrypt OTPs, 30-min lockouts, refresh tokens, call sessions |
| **Web Frontends** | React 18, TypeScript, Vite 6, Tailwind CSS | 3 distinct branded portals (`owner-web`, `tech-web`, `admin-web`) |
| **Mobile Apps** | Flutter 3.x, Dart, Material 3, Riverpod | Installable Android Release APKs wired to live Render HTTPS API |
| **AI Fault Triage** | Google Gemini API | Structured root cause, severity, LOTO safety flag, INR estimate |
| **Mobile OTP** | 2Factor.in (Live) + Twilio SMS (Supported) | Real 6-digit OTP delivery with BCrypt single-use verification |
| **Video / Audio Calls** | Agora RTC (`006` Token Builder) + WebRTC | Real-time remote fault inspection between Owner & Technician |
| **Maps & Tracking** | OpenStreetMap + PostGIS (`ST_DWithin`) | 100% free interactive street maps + 4-second live GPS radar |
| **Payments & Media** | Razorpay + Cloudinary | Escrow checkout, 18% GST invoicing, before/after repair proof |
| **Email & Messaging** | Brevo v3 REST (Async) + RabbitMQ + Firebase | Non-blocking login alerts, booking emails with Arrival OTP, push ready |

---

## 5. Core Engineering Features

- **Multi-Sector Fault Reporting & Gemini AI Triage:** Structured diagnostic intake for Industrial, Automobile, and Electronics faults with automatic rule-based fallback.
- **3-Step Technician Aadhaar e-KYC (DPDP Act 2023 Compliant):** DigiLocker e-KYC initiation/callback, Selfie Liveness verification, UPI ₹1 Penny-Drop, and a strict **12-digit raw Aadhaar blocker** enforced across Backend, Tech Web, and Tech Mobile App.
- **ISO 45001 Shift Fatigue Guard:** Tracks shift hours and consecutive jobs; automatically restricts fatigued technicians from high-voltage/emergency dispatches.
- **415V Digital Lockout-Tagout (LOTO) & 6-Digit Arrival OTP:** Technicians cannot start repair work until all 3 electrical isolation checks are confirmed and the plant supervisor's 6-digit Arrival OTP is verified.
- **Real-Time Agora Audio/Video Diagnostic Calls:** Signed job-scoped Agora channels (`uptime-job-{id}`) with participant ownership verification, live camera/mic controls, and 415V safety callouts.
- **Escrow Settlement, 18% GST Invoicing & Blind Mutual Ratings:** Transparent breakdown with 88% instant IMPS technician payout ledger and simultaneous-reveal 5-star reviews to prevent retaliatory rating bias.
- **Executive Admin Console:** Minimal white-theme operations workspace with interactive SVG analytics, KYC approval queue, live dispatch overrides, finance ledger, and immutable audit trail.

---

## 6. Domain-Adaptive Technician Matching Algorithm

Implemented in [`ScoringEngine.java`](backend/src/main/java/com/uptime/modules/matching/ScoringEngine.java) and [`MatchingService.java`](backend/src/main/java/com/uptime/modules/matching/MatchingService.java), UPTIME ranks every online, KYC-verified, non-fatigued technician $i$ within radius $R_{\max}$ (15 km) using:

$$S_i = w_d \cdot \max\left(0, 1 - \frac{d_i}{R_{\max}}\right) + w_s \cdot \text{SkillScore}_i$$

| Sector | Distance Weight ($w_d$) | Skill Weight ($w_s$) | Engineering Rationale |
|---|---:|---:|---|
| **Industrial & MSME** | **40%** | **60%** | Prioritizes certified 415V/CNC expertise to prevent repeat failures |
| **Automobile** | **60%** | **40%** | Prioritizes rapid roadside arrival for stranded vehicles |
| **Electronics** | **35%** | **65%** | Prioritizes component/PCB-level diagnostic precision |

**Deterministic 4-Level Tie-Breaking:** `compositeScore (DESC)` → `distanceKm (ASC)` → `fatigueScore (ASC)` → `technicianId (ASC)`.

---

## 7. Backend REST API Reference (18 Controllers / 93 Endpoints)

| Controller | Domain / Base Path | Endpoints | Key Capabilities |
|---|---|---:|---|
| `TechnicianController` | `/api/v1/technicians` | 23 | Profile, duty toggle, DigiLocker KYC, selfie liveness, UPI penny-drop, skill tracks |
| `JobController` | `/api/v1/jobs` | 14 | Create job, choose/escalate path, accept, arrive, LOTO, arrival OTP, parts, disputes |
| `AdminController` | `/api/v1/admin` | 8 | 2-step 2FA login, pending KYC queue, approve/reject docs, audit logs |
| `AuthController` | `/api/v1/auth` | 6 | Send OTP, verify OTP, signup, refresh token, logout, `/me` |
| `AIController` | `/api/v1/ai` | 6 | Gemini fault triage, guided copilot steps, cost estimation |
| `UserController` | `/api/v1/users` | 5 | Profile management, saved facility addresses, preferences |
| `PaymentController` | `/api/v1/payments` | 4 | Razorpay escrow order, webhook, 18% GST calculation, IMPS payout |
| `RatingController` | `/api/v1/ratings` | 4 | Submit blind mutual rating, simultaneous reveal, technician rating summary |
| `NotificationController` | `/api/v1/notifications` | 4 | List user notifications, mark read, unread count |
| `InsuranceController` | `/api/v1/insurance` | 4 | AMC/protection plans, warranty revisit claims |
| `CallController` | `/api/v1/calls` | 3 | Signed Agora `006` RTC token, end call, call status (participant-scoped) |
| `IndustryAssetController` | `/api/v1/assets` | 3 | Register machinery/vehicles, health scores, repair history |
| `MarketplaceController` | `/api/v1/marketplace` | 3 | OEM spare parts catalog, compatibility fitment checks, orders |
| `WikiController` | `/api/v1/wiki` | 2 | Technical repair articles, fault code knowledge base |
| `MatchingController` | `/api/v1/matching` | 1 | Ranked candidate technicians with composite score breakdown |
| `TrackingController` | `/api/v1/tracking` | 1 | Live PostGIS GPS coordinates & ETA polling |
| `VideoConsultationController` | `/api/v1/consultations` | 1 | Scheduled remote video diagnostics |
| `HealthController` | `/api/v1/health` | 1 | Service health & tagline heartbeat |

Full interactive OpenAPI specification: https://uptime-backend-38vn.onrender.com/swagger-ui.html

---

## 8. Database Architecture (Supabase PostgreSQL 17.11 + PostGIS)

Schema evolution is managed strictly through **20 versioned Flyway migrations (`V1`–`V20`)** creating **138 PostgreSQL tables** across 6 domains, backed by **22 Spring Data JPA repositories**:

| Migration Range | Domain | Representative Tables |
|---|---|---|
| `V1` – `V2` | Identity & Technicians | `users`, `otp_verifications`, `refresh_tokens`, `technicians`, `technician_skills`, `technician_locations` |
| `V3` – `V5` | Jobs, AI & Matching | `jobs`, `job_path_history`, `job_checklist_items`, `job_media`, `job_disputes`, `matching_scores` |
| `V6` – `V9` | Finance, Ratings & Assets | `escrow_transactions`, `gst_invoices`, `blind_mutual_ratings`, `warranty_revisit_claims`, `asset_records` |
| `V10` – `V14` | Marketplace, Wiki & Admin | `marketplace_products`, `notifications`, `wiki_articles`, `admin_users`, `audit_logs`, `cookie_consents` |
| `V15` – `V17` | Indexing, Views & Seed | PostGIS spatial indexes, triggers, views, demo cluster seed data |
| `V18` – `V20` | KYC, Roles & Supabase RLS | `technician_identity_verifications`, `technician_kyc_audit_log`, admin role alignment, Supabase RLS policies |

---

## 9. Security, Privacy & Safety Compliance

- **Asymmetric JWT Authentication (`RS256`):** 2048-bit RSA keypair via `JwtTokenProvider`; short-lived `TEMP_2FA` tokens strictly restricted to `/api/v1/admin/auth/verify-2fa`.
- **Distributed Auth State (Upstash Redis):** BCrypt-hashed single-use OTPs (5-min TTL), 3-attempt 30-min brute-force lockouts, and single-use 7-day refresh tokens.
- **Authenticated WebSocket STOMP:** `WebSocketConfig` validates RS256 Bearer tokens on `StompCommand.CONNECT` and restricts origins via `CORS_ALLOWED_ORIGINS`.
- **Authorization & IDOR Prevention:** Explicit public auth allowlist in `SecurityConfig` (`/me` & `/logout` require auth), profile-gated H2/Swagger in `prod`, and job participant ownership checks on `/api/v1/calls/*`.
- **DPDP Act 2023 Compliance:** Full 12-digit Aadhaar numbers are rejected at both client and server layers; only masked last-4 digits are stored; Owner Web enforces cookie consent.

---

## 10. Testing & Verification

| Test Suite | Command | Verified Result |
|---|---|---|
| **Backend Unit & Context Integration (JUnit 5)** | `cd backend && .\mvnw.cmd test -o` | **18 / 18 PASSED** (`BUILD SUCCESS`) |
| **Owner Flutter App (`flutter test`)** | `cd apps/owner-app && flutter test --no-pub` | **4 / 4 PASSED** |
| **Technician Flutter App (`flutter test`)** | `cd apps/technician-app && flutter test --no-pub` | **5 / 5 PASSED** |
| **Web Production Builds (`tsc --noEmit && vite build`)** | `npm run build` (across all 3 web portals) | **3 / 3 PASSED** (0 TS errors) |
| **Live Browser E2E Verification** | Owner (`6/6`), Tech (`5/5`), Admin (`8/8`) | **19 / 19 PASSED** |

---

## 11. Local Development Setup

### Prerequisites
- **Java 17+** (tested on JDK 17/21), **Node.js 20+**, **Flutter 3.x** (for mobile apps)

### 1. Configure Environment Variables
```bash
cp backend/.env.example backend/.env
# Fill in Supabase DB_URL/DB_USERNAME/DB_PASSWORD and API keys (never commit .env)
```

### 2. Run Spring Boot Backend (`http://localhost:8080`)
```powershell
cd backend
.\run-with-env.ps1
```

### 3. Run the 3 React Web Portals
```bash
npm install
npm run dev:owner   # http://localhost:3000 (Owner Web Portal)
npm run dev:tech    # http://localhost:3001 (Technician Workstation)
npm run dev:admin   # http://localhost:3002 (Admin Operations Console)
```

### 4. Run or Build Flutter Mobile Apps
```bash
cd apps/owner-app
flutter pub get
flutter build apk --release --dart-define=FLAVOR=production \
  --dart-define=API_URL=https://uptime-backend-38vn.onrender.com/api/v1 \
  --dart-define=WS_URL=wss://uptime-backend-38vn.onrender.com/ws
```

---

## 12. Cloud Deployment (Render + Vercel + Android APKs)

### Backend on Render (Docker Blueprint)
- Connect `PavanCodeNexus/uptime` via **Render → New → Blueprint** — auto-detects [`render.yaml`](render.yaml) and [`backend/Dockerfile`](backend/Dockerfile).
- Add an **UptimeRobot** HTTP monitor pinging `https://uptime-backend-38vn.onrender.com/actuator/health` every 10 minutes to keep the Free Tier warm 24/7.

### 3 Web Portals on Vercel
Import `PavanCodeNexus/uptime` three times on Vercel with these Root Directories (each contains a pre-configured `vercel.json`):

| Portal | Root Directory | Required Env Vars |
|---|---|---|
| **Owner Web** | `apps/owner-web` | `VITE_API_BASE_URL=https://uptime-backend-38vn.onrender.com`<br>`VITE_WS_URL=https://uptime-backend-38vn.onrender.com/ws` |
| **Technician Web** | `apps/tech-web` | Same 2 variables |
| **Admin Console** | `apps/admin-web` | Same 2 variables |

---

## 13. Documentation Index & Academic Deliverables

- **Module READMEs:** [`backend/README.md`](backend/README.md) • [`apps/owner-web/README.md`](apps/owner-web/README.md) • [`apps/tech-web/README.md`](apps/tech-web/README.md) • [`apps/admin-web/README.md`](apps/admin-web/README.md) • [`apps/owner-app/README.md`](apps/owner-app/README.md) • [`apps/technician-app/README.md`](apps/technician-app/README.md) • [`packages/shared/README.md`](packages/shared/README.md)
- **Technical Specifications (`/docs`):** [`PRD.md`](docs/PRD.md) • [`ARCHITECTURE.md`](docs/ARCHITECTURE.md) • [`DATABASE.md`](docs/DATABASE.md) • [`API.md`](docs/API.md) • [`TECHNICIAN_VERIFICATION.md`](docs/TECHNICIAN_VERIFICATION.md) • [`SECURITY.md`](docs/SECURITY.md) • [`DESIGN.md`](docs/DESIGN.md) • [`TESTING.md`](docs/TESTING.md)
- **VTU / DSATM PBL Final Report (BCS306, 41 Pages):** `UPTIME_PBL_Final_Report.docx` & `UPTIME_PBL_Final_Report.pdf` (with 17 original architecture diagrams, 5 real-data Matplotlib charts, and live UI screenshots)
- **IEEE Research Paper Package:** `reseach paper/IEEE_Paper/` (10-page two-column IEEEtran PDF, DOCX, LaTeX, 11 figures, verified BibTeX)

---

## 14. Project Team & Institution

**Institution:** Dayananda Sagar Academy of Technology and Management (DSATM), Bengaluru, Karnataka  
**Affiliated University:** Visvesvaraya Technological University (VTU), Belagavi  
**Department:** Computer Science and Engineering — **Course:** PBL (`BCS306`, 2025–2026)  
**Project Guide:** Swathi A, Assistant Professor, Dept. of CSE, DSATM

| Sl. No. | Student Name | USN |
|---:|---|---|
| 1 | **Pavan B C** | `1DT25CS206` |
| 2 | **Rahul Seervi** | `1DT25CS238` |
| 3 | **Prashank S C** | `1DT25CS224` |
| 4 | **Pratwik Patil** | `1DT25CS227` |
