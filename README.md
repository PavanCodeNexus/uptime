<div align="center">

<img src="docs/assets/uptime-logo.png" alt="UPTIME — Downtime Ends Here" width="540" />

<h3>AI-Assisted On-Demand Technician Dispatch, Diagnostics & Repair Ecosystem</h3>

<p>
  <strong>"Downtime ends here."</strong> &nbsp;&bull;&nbsp; <strong>"Fix faster. Run longer."</strong>
</p>

<p>
  <a href="https://uptime-owner-web.vercel.app/"><img src="https://img.shields.io/badge/Owner_Web-LIVE_VERCEL-0D9488?style=for-the-badge&logo=vercel&logoColor=white" alt="Owner Web Live" /></a>
  <a href="https://uptime-tech-web.vercel.app/"><img src="https://img.shields.io/badge/Tech_Web-LIVE_VERCEL-0F766E?style=for-the-badge&logo=vercel&logoColor=white" alt="Tech Web Live" /></a>
  <a href="https://uptime-admin-web.vercel.app/login"><img src="https://img.shields.io/badge/Admin_Console-LIVE_VERCEL-D97706?style=for-the-badge&logo=vercel&logoColor=white" alt="Admin Console Live" /></a>
  <a href="https://uptime-backend-38vn.onrender.com/actuator/health"><img src="https://img.shields.io/badge/Render_API-LIVE_HTTP_200-10B981?style=for-the-badge&logo=render&logoColor=white" alt="Render API Live" /></a>
  <a href="https://uptime-backend-38vn.onrender.com/swagger-ui.html"><img src="https://img.shields.io/badge/Swagger_OpenAPI-93_Endpoints-85EA2D?style=for-the-badge&logo=swagger&logoColor=black" alt="Swagger 93 Endpoints" /></a>
</p>

<p>
  <a href="backend/"><img src="https://img.shields.io/badge/Spring_Boot_3.3.5-Java_17-6DB33F?style=for-the-badge&logo=springboot&logoColor=white" alt="Spring Boot 3.3.5" /></a>
  <a href="backend/src/main/resources/db/migration/"><img src="https://img.shields.io/badge/Supabase-148_Tables_%2B_PostGIS-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase PostGIS 148 Tables" /></a>
  <a href="apps/owner-app/"><img src="https://img.shields.io/badge/Flutter_3-2_Android_APKs-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter 3 Android APKs" /></a>
  <a href="#6-domain-adaptive-technician-matching-engine"><img src="https://img.shields.io/badge/Google_Gemini-AI_Triage-4285F4?style=for-the-badge&logo=google&logoColor=white" alt="Gemini AI" /></a>
  <a href="#10-security-privacy--safety-compliance"><img src="https://img.shields.io/badge/Agora_RTC-006_Video_Calls-099DFD?style=for-the-badge&logo=webrtc&logoColor=white" alt="Agora RTC" /></a>
  <a href="#12-testing--verification"><img src="https://img.shields.io/badge/Tests-64%2F64_Passing-059669?style=for-the-badge&logo=checkmarx&logoColor=white" alt="Tests Passing" /></a>
</p>

<p>
  <a href="#live-cloud-deployment--artifacts">Live Cloud</a> &bull;
  <a href="#1-why-uptime-problem-vs-solution">Why UPTIME</a> &bull;
  <a href="#2-multi-channel-platform--live-ui-showcase">UI Showcase</a> &bull;
  <a href="#3-system--cloud-architecture">Architecture</a> &bull;
  <a href="#6-domain-adaptive-technician-matching-engine">Matching Engine</a> &bull;
  <a href="#8-backend-rest-api-reference-18-controllers--93-endpoints">API Docs</a> &bull;
  <a href="#9-database-architecture-supabase-postgresql-1711--postgis">Database</a> &bull;
  <a href="#10-security-privacy--safety-compliance">Security</a> &bull;
  <a href="#14-cloud-deployment-render--vercel--apks">Deploy</a> &bull;
  <a href="#16-project-team--institution">Team</a>
</p>

</div>

---

### At-a-Glance Engineering Metrics

| Multi-Channel Clients | Backend API Surface | Cloud Database Schema | Distributed Cache | Automated Verification | Release Artifacts |
| :---: | :---: | :---: | :---: | :---: | :---: |
| **5 Live Apps**<br><sub>3 Vercel Webs + 2 Android APKs</sub> | **18 Controllers**<br><sub>93 REST APIs + STOMP `/ws`</sub> | **148 Tables**<br><sub>Supabase PostgreSQL 17 + PostGIS</sub> | **Upstash Redis**<br><sub>OTP • Lockouts • JWT Refresh</sub> | **64 / 64 Passed**<br><sub>28 JUnit • 17 Flutter • 19 E2E</sub> | **2 Signed APKs**<br><sub>52.3 MB Owner • 51.2 MB Tech</sub> |

---

## Live Cloud Deployment & Artifacts

| Service / Deliverable | Live URL / Artifact Path | Hosting / Stack | Status |
| :--- | :--- | :--- | :---: |
| **Owner Web Portal** | https://uptime-owner-web.vercel.app/ | Vercel Edge (React 18 + Vite 6) | 🟢 **Live** |
| **Technician Workstation** | https://uptime-tech-web.vercel.app/ | Vercel Edge (React 18 + Vite 6) | 🟢 **Live** |
| **Admin Operations Console** | https://uptime-admin-web.vercel.app/login | Vercel Edge (React 18 + Vite 6) | 🟢 **Live** |
| **Production Backend API** | https://uptime-backend-38vn.onrender.com/api/v1/health | Render Cloud (Docker / Java 17) | 🟢 **Live (`HTTP 200`)** |
| **Spring Boot Health Actuator** | https://uptime-backend-38vn.onrender.com/actuator/health | Render Cloud + UptimeRobot Ready | 🟢 **Live (`UP`)** |
| **Interactive Swagger / OpenAPI** | https://uptime-backend-38vn.onrender.com/swagger-ui.html | OpenAPI 3.0 (All 93 Endpoints) | 🟢 **Live** |
| **Managed Spatial Database** | Supabase PostgreSQL 17.11 + PostGIS (`ap-south-1`) | **148 Tables** • 22 JPA Repos • RLS | 🟢 **Live** |
| **Owner Android Release APK** | `releases/UPTIME-Owner-release.apk` (`52.31 MB`) | Flutter 3 • Cloud-Wired HTTPS/WSS | 🟢 **Built** |
| **Technician Android Release APK** | `releases/UPTIME-Technician-release.apk` (`51.24 MB`) | Flutter 3 • Cloud-Wired HTTPS/WSS | 🟢 **Built** |

> [!TIP]
> **Always-On Free Tier:** Render Free containers spin down after 15 minutes of inactivity. Point a free **UptimeRobot** HTTP monitor at `https://uptime-backend-38vn.onrender.com/actuator/health` every **10 minutes** to keep the API warm 24/7 within Render's 750 free monthly hours.

---

## 1. Why UPTIME: Problem vs Solution

Unplanned breakdowns in **Indian MSME factories**, **commercial vehicle fleets**, and **mission-critical electronics** cause cascading financial losses, opaque pricing, and hazardous unqualified electrical interventions. **UPTIME** replaces ad-hoc phone calls with a deterministic, safety-enforced dispatch ecosystem across three sectors:

| Challenge Today (Fragmented Market) | How UPTIME Solves It (Engineered Platform) |
| :--- | :--- |
| **Blind Phone-Directory Dispatch** — Sending whoever is closest regardless of 415V/CNC/PCB certification leads to repeat failures. | **Domain-Adaptive `ScoringEngine`** — Dynamically tunes distance vs. skill weights per sector (`40/60` Industrial, `60/40` Automobile, `35/65` Electronics) with PostGIS radius filtering. |
| **Zero Preliminary Diagnosis** — Technicians arrive without knowing fault severity, parts needed, or electrical isolation risks. | **Google Gemini AI Triage + 3-Path Resolution** — Instant root-cause severity, LOTO flag, INR estimate, plus Path A (AI Copilot), Path B (Live Agora Video Triage), or Path C (Direct Dispatch). |
| **Unverified Field Workforce & Fatigue Accidents** — No identity audit trail, raw Aadhaar leakage, and overworked technicians handling 415V panels. | **3-Step DPDP-Compliant e-KYC + ISO 45001 Fatigue Guard + 415V Digital LOTO** — Blocks raw 12-digit Aadhaar numbers, enforces shift-rest locks, and locks job start behind 3 isolation checks + 6-digit Arrival OTP. |
| **Disputed Cash Payments & Retaliatory Reviews** — Informal billing without GST ITC invoices and biased post-job ratings. | **Razorpay Escrow + 18% GST Invoicing + 88% Instant IMPS + Blind Mutual Ratings** — Transparent tax breakdown, before/after Cloudinary proof, and simultaneous rating reveal. |

---

## 2. Multi-Channel Platform & Live UI Showcase

UPTIME ships **5 tailored client applications** powered by a single backend and shared design/SDK foundation—each with an intentional persona-specific visual identity:

| Client Application | Live URL / Brand Theme | Tech Stack | Core Capabilities | Module Docs |
| :--- | :--- | :--- | :--- | :---: |
| **Owner Web Portal** | [Live App](https://uptime-owner-web.vercel.app/) &bull; ![#0D9488](https://placehold.co/12x12/0D9488/0D9488.png) Light Teal & ![#D97706](https://placehold.co/12x12/D97706/D97706.png) Amber | React 18 • TS • Vite 6 • Tailwind | 18 pages: AI Triage, 3-Path Dispatch, OSM Live Map, Agora Calls, Digital Twin, OEM Spares, 18% GST Wallet | [`owner-web`](apps/owner-web/README.md) |
| **Technician Workstation** | [Live App](https://uptime-tech-web.vercel.app/) &bull; ![#0D9488](https://placehold.co/12x12/0D9488/0D9488.png) Light Teal & ![#D97706](https://placehold.co/12x12/D97706/D97706.png) Amber | React 18 • TS • Vite 6 • Tailwind | 9 pages: Landing, Specialist Signup, SOS Radar, 3-Step Aadhaar e-KYC, Fatigue Guard, 415V LOTO, Agora Calls, IMPS | [`tech-web`](apps/tech-web/README.md) |
| **Admin Ops Console** | [Live App](https://uptime-admin-web.vercel.app/login) &bull; ![#111827](https://placehold.co/12x12/111827/111827.png) Minimal White & Brass | React 18 • TS • Vite 6 • Tailwind | 7 pages: 2-Step 2FA Auth, SVG Analytics, KYC Approval Queue, Live Dispatch Overrides, Escrow Ledger, Immutable Audit | [`admin-web`](apps/admin-web/README.md) |
| **Owner Mobile App** | Android Release APK (`52.31 MB`) | Flutter 3.x • Riverpod 2.x • Dio | UPTIME App Icon, Sign In / New Register, Live OTP, Gemini Triage, 40/60 Dispatch, Agora Calls, Cloudinary Proof | [`owner-app`](apps/owner-app/README.md) |
| **Technician Mobile App** | Android Release APK (`51.24 MB`) | Flutter 3.x • Riverpod 2.x • Dio | UPTIME App Icon, Sign In / New Register, 3-Step Aadhaar e-KYC, SOS Radar, 415V LOTO, Agora Calls, Notifications | [`technician-app`](apps/technician-app/README.md) |

### Real Application Screenshots

<table>
  <tr>
    <td colspan="2" align="center">
      <img src="docs/assets/owner-web-home.png" alt="UPTIME Owner Web — Instant Breakdown Triage & A-Z Directory" width="100%" /><br/>
      <sub><strong>Owner Web Portal</strong> (Instant Breakdown Triage, A–Z 233-Specialty Directory &amp; 15-Minute Emergency Dispatch)</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/assets/tech-web-home.png" alt="UPTIME Technician Workstation — Live SOS Dispatch & Instant IMPS" width="100%" /><br/>
      <sub><strong>Technician Workstation</strong> — Live SOS Dispatch Preview, 88% Direct IMPS &amp; 415V Digital LOTO</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/assets/admin-web-login.png" alt="UPTIME Admin Operations Console — Zero-Trust 2FA Sign In" width="100%" /><br/>
      <sub><strong>Admin Operations Console</strong> — Zero-Trust 2FA Operations Access &amp; SLA / GMV Command</sub>
    </td>
  </tr>
</table>

---

## 3. System & Cloud Architecture

```mermaid
flowchart TD
    subgraph Clients["Multi-Channel Client Layer (5 Apps)"]
        direction LR
        OW["Owner Web<br/>React 18 + Vite (:3000)"]
        TW["Tech Workstation<br/>React 18 + Vite (:3001)"]
        AW["Admin Console<br/>React 18 + Vite (:3002)"]
        OA["Owner Android APK<br/>Flutter 3 Material 3"]
        TA["Tech Android APK<br/>Flutter 3 Material 3"]
    end

    subgraph Edge["Security & Real-Time Edge (Spring Boot 3.3.5 • Java 17 • Docker/Render)"]
        SEC["Spring Security Filter Chain<br/>RS256 2048-bit JWT • RBAC • RateLimitFilter • CORS"]
        WS["Authenticated STOMP WebSocket (/ws)<br/>JWT Validation on StompCommand.CONNECT"]
        CTRL["18 REST Controllers (93 API Endpoints)<br/>OpenAPI 3.0 Swagger UI + Spring Actuator"]
    end

    subgraph Core["Domain Service Layer"]
        direction LR
        MATCH["MatchingService & ScoringEngine<br/>PostGIS ST_DWithin + 40/60 Weights"]
        JOBS["JobService & Safety Interlocks<br/>3-Path Routing • 415V LOTO • Arrival OTP"]
        KYC["Technician KYC & Fatigue Guard<br/>DigiLocker • DPDP Blocker • ISO 45001"]
        CALLS["CallSessionService & Agora 006<br/>Participant IDOR Guard • Video Triage"]
        FIN["PaymentService & RatingService<br/>Razorpay Escrow • 18% GST • Blind Ratings"]
    end

    subgraph Data["Managed Persistence & Distributed Cache"]
        PG[("Supabase PostgreSQL 17.11 + PostGIS<br/>148 Tables (Flyway V1–V21) • 22 JPA Repos • RLS")]
        RD[("Upstash Redis REST<br/>BCrypt OTPs • 30m Lockouts • Refresh Tokens • Calls")]
    end

    subgraph Cloud["External Cloud APIs & Services"]
        direction LR
        AI["Google Gemini AI<br/>Fault Triage & Costing"]
        OTP["2Factor.in / Twilio<br/>Live Mobile OTP"]
        RTC["Agora RTC<br/>Real-Time Audio/Video"]
        PAY["Razorpay & Cloudinary<br/>Escrow • Repair Proof"]
        MAIL["Brevo Email (Async) & OSM<br/>Alerts • Free Live Maps"]
    end

    OW & TW & AW & OA & TA -->|"HTTPS REST"| SEC
    OW & TW & AW & OA & TA -.->|"WSS STOMP"| WS
    SEC --> CTRL --> Core
    WS --> Core
    Core -->|"JDBC SSL / HikariCP (Pool 5)"| PG
    Core -->|"REST TLS + TTL Fallback"| RD
    Core --> AI & OTP & RTC & PAY & MAIL

    style Edge fill:#EEF2FF,stroke:#1E3A8A,stroke-width:2px
    style Data fill:#ECFDF5,stroke:#0F766E,stroke-width:2px
    style Cloud fill:#FFF7ED,stroke:#EA580C,stroke-width:2px
```

---

## 4. End-to-End 8-Stage Dispatch & Repair Sequence

```mermaid
sequenceDiagram
    autonumber
    actor Owner as Asset Owner (Web/APK)
    participant API as Spring Boot Backend (Render)
    participant AI as Google Gemini AI
    participant Store as Supabase PostGIS & Upstash Redis
    actor Tech as Field Specialist (Web/APK)

    Owner->>API: POST /api/v1/auth/send-otp & /verify-otp
    API->>Store: Save BCrypt OTP (5m TTL) in Upstash Redis + issue RS256 JWT
    API-->>Owner: Authenticated Session + Async Brevo Sign-In Alert

    Owner->>API: Submit Fault Description + POST /api/v1/ai/triage
    API->>AI: Structured Prompt (Sector, Machine, Symptoms)
    AI-->>Owner: Severity, Root Cause, 415V LOTO Flag, Parts & INR Band

    Owner->>API: POST /api/v1/jobs (Book Breakdown — Path C)
    API->>Store: Persist Job + PostGIS ST_DWithin (15km) + ScoringEngine Rank
    API-->>Owner: Booking Email + 6-Digit Arrival OTP
    API-->>Tech: Live SOS Dispatch Offer (Authenticated STOMP /ws)

    Tech->>API: Accept Job + Optional Agora RTC Video Triage (/api/v1/calls/{id}/token)
    Tech->>API: Stream Live GPS Telemetry -> OpenStreetMap Radar (4s Poll)
    Tech->>API: Arrive On-Site -> Verify 6-Digit Arrival OTP + Confirm 3-Step 415V LOTO
    Tech->>API: Upload Before/After Evidence (Cloudinary) -> Complete Repair

    Owner->>API: Razorpay Escrow Settlement + 18% GST Tax Invoice
    API-->>Tech: 88% Instant IMPS Payout Ledger Credit
    Owner->>API: Submit Blind Mutual 5-Star Rating (Simultaneous Reveal)
```

---

## 5. Job Lifecycle State Machine & 3-Step Safety Gate

### 3-Path Resolution & Job State Machine

```mermaid
stateDiagram-v2
    [*] --> CREATED: Owner Reports Fault
    CREATED --> AI_TRIAGED: Gemini AI Diagnostic Analysis

    AI_TRIAGED --> PATH_A_COPILOT: Low Severity (Free Guided Steps)
    AI_TRIAGED --> PATH_B_VIDEO: Remote Inspection (Agora RTC Call)
    AI_TRIAGED --> PATH_C_DISPATCH: Critical / On-Site Required

    PATH_A_COPILOT --> RESOLVED: Self-Fixed by Owner
    PATH_A_COPILOT --> PATH_C_DISPATCH: Escalate after Step 3
    PATH_B_VIDEO --> RESOLVED: Fixed Remotely
    PATH_B_VIDEO --> PATH_C_DISPATCH: Escalate to Field Specialist

    PATH_C_DISPATCH --> ASSIGNED: Specialist Accepts SOS Offer
    ASSIGNED --> EN_ROUTE: PostGIS Live GPS Telemetry Active
    EN_ROUTE --> SAFETY_GATED: Specialist Arrives at Facility
    SAFETY_GATED --> IN_PROGRESS: 6-Digit Arrival OTP + 415V LOTO Verified
    IN_PROGRESS --> PROOF_UPLOADED: Before & After Cloudinary Photos
    PROOF_UPLOADED --> ESCROW_SETTLED: Razorpay Escrow + 18% GST + 88% IMPS
    ESCROW_SETTLED --> RESOLVED: Blind Mutual Rating Revealed
    RESOLVED --> [*]
```

### 3-Step Technician Aadhaar e-KYC (DPDP Act 2023) & ISO 45001 Safety Gate

```mermaid
flowchart LR
    L0["L0 Unverified<br/>New Specialist"] --> S1["Step 1: DigiLocker Aadhaar<br/>DPDP 12-Digit Blocker<br/>(Last-4 Digits Only)"]
    S1 --> S2["Step 2: Selfie Liveness<br/>Biometric Match Check"]
    S2 --> S3["Step 3: UPI Rs.1 Penny-Drop<br/>Payout Bank Verification"]
    S3 --> L1["L1 Identity Verified<br/>Admin KYC Queue Approval"]
    L1 --> L2["L2 Trade Certified<br/>ITI/OEM or Ustad Track"]
    L2 --> FG{"ISO 45001<br/>Fatigue Guard"}
    FG -->|"Shift OK"| ELIG["Eligible for 40/60<br/>Live SOS Dispatch"]
    FG -->|"Fatigue Lock Active"| REST["Auto-Excluded from<br/>Matching Queries"]
```

---

## 6. Domain-Adaptive Technician Matching Engine

Implemented in [`ScoringEngine.java`](backend/src/main/java/com/uptime/modules/matching/ScoringEngine.java) and [`MatchingService.java`](backend/src/main/java/com/uptime/modules/matching/MatchingService.java), UPTIME filters all online, KYC-verified, non-fatigued specialists within radius $R_{\max} = 15\text{ km}$ using PostGIS spatial queries (`ST_DWithin`) and scores every candidate $i$ via:

$$S_i = w_d \cdot \max\left(0,\; 1 - \frac{d_i}{R_{\max}}\right) + w_s \cdot \text{SkillScore}_i$$

| Industry Sector | Distance Weight ($w_d$) | Skill Weight ($w_s$) | Engineering Rationale |
| :--- | :---: | :---: | :--- |
| **Industrial & MSME** | **40%** | **60%** | Prioritizes certified 415V / CNC / PLC mastery to prevent costly repeat failures. |
| **Automobile & Fleets** | **60%** | **40%** | Prioritizes rapid roadside arrival for stranded EVs and commercial trucks. |
| **Electronics & HVAC** | **35%** | **65%** | Prioritizes precision PCB, inverter, and cleanroom diagnostic expertise. |

**Deterministic 4-Level Tie-Breaking Order:** `compositeScore (DESC)` &rarr; `distanceKm (ASC)` &rarr; `fatigueScore (ASC)` &rarr; `technicianId (ASC)`.

### Visual Verification & Worked Numerical Example ($R_{\max} = 15\text{ km}$)

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/assets/scoring-weights.png" alt="Domain-Adaptive Scoring Weights by Sector" width="100%" /><br/>
      <sub><strong>Sector Weight Allocation</strong> across Industrial, Automobile, and Electronics</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/assets/matching-worked-example.png" alt="Worked Matching Example Chart" width="100%" /><br/>
      <sub><strong>Worked Scoring Proof</strong> — How sector weights reorder candidates deterministically</sub>
    </td>
  </tr>
</table>

| Candidate Specialist | Distance ($d_i$) | Proximity Term | Verified Skill | Industrial (`40/60`) | Automobile (`60/40`) | Ranking Insight |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Tech A** (Senior Certified) | `2.0 km` | `0.867` | `0.92` | **89.9** (#1) | **88.8** (#1) | Optimal balance of proximity and high certification |
| **Tech B** (Specialist) | `5.0 km` | `0.667` | `0.88` | **79.5** (#2) | `75.2` (#3) | Beats closer generalist Tech C in **Industrial** mode |
| **Tech C** (Closest Generalist) | `1.2 km` | `0.920` | `0.70` | `78.8` (#3) | **83.2** (#2) | Jumps to #2 in **Automobile** mode where speed dominates |
| **Tech D** (Far Master) | `8.5 km` | `0.433` | `0.95` | `74.3` (#4) | `64.0` (#4) | Distance penalty prevents excessive arrival SLA delay |

---

## 7. Financial Escrow, 18% GST & Blind Mutual Ratings

- **Transparent Escrow Settlement:** Repair totals are locked in Razorpay Escrow before job handover and released immediately upon verified completion (`Before/After Cloudinary proof` + owner confirmation).
- **Automated 18% GST Tax Invoicing:** Every repair generates a compliant tax breakdown (**9% CGST + 9% SGST** for intra-state service, **18% IGST** for inter-state) suitable for MSME Input Tax Credit (ITC).
- **88% Instant IMPS Specialist Payout:** Verified field technicians receive **88%** of the net service labor fee credited directly to their UPI penny-drop verified payout account, while UPTIME retains a transparent **12%** platform operations fee.
- **Blind Mutual Ratings (Simultaneous Reveal):** Neither the Asset Owner nor the Technician can view the other's 5-star review until **both parties submit** (or the reveal window expires), eliminating retaliatory rating bias.

---

## 8. Backend REST API Reference (18 Controllers / 93 Endpoints)

| Controller | Base Route | Endpoints | Core Capabilities |
| :--- | :--- | :---: | :--- |
| `TechnicianController` | `/api/v1/technicians` | **23** | Profile, online/offline duty toggle, DigiLocker KYC, DPDP 12-digit guard, Selfie Liveness, UPI ₹1 penny-drop, skill tracks |
| `JobController` | `/api/v1/jobs` | **14** | Create breakdown, choose/escalate 3 paths, accept, arrive, 415V LOTO, 6-digit Arrival OTP, parts log, complete, disputes |
| `AdminController` | `/api/v1/admin` | **8** | 2-step 2FA login (`TEMP_2FA`), pending KYC approval queue, approve/reject docs, immutable audit logs |
| `AuthController` | `/api/v1/auth` | **6** | Send live OTP, verify OTP, signup, refresh token, logout, `/me` profile |
| `AIController` | `/api/v1/ai` | **6** | Google Gemini fault triage, guided step-by-step AI copilot, cost banding & fallback |
| `UserController` | `/api/v1/users` | **5** | Owner profile management, saved plant/fleet addresses, alert & language preferences |
| `PaymentController` | `/api/v1/payments` | **4** | Razorpay escrow order creation, webhook verification, 18% GST invoice, 88% IMPS payout |
| `RatingController` | `/api/v1/ratings` | **4** | Submit blind mutual 5-star rating, simultaneous reveal check, specialist rating summary |
| `NotificationController` | `/api/v1/notifications` | **4** | List user/technician alerts, unread badge count, mark single/all read |
| `InsuranceController` | `/api/v1/insurance` | **4** | AMC/breakdown protection plans, warranty revisit claims |
| `CallController` | `/api/v1/calls` | **3** | Participant-scoped Agora `006` RTC token generation, end call, live call status |
| `IndustryAssetController` | `/api/v1/assets` | **3** | Register CNC/fleet/electronics assets, health scores, maintenance timeline |
| `MarketplaceController` | `/api/v1/marketplace` | **3** | OEM spare parts catalog, model compatibility checks, procurement orders |
| `WikiController` | `/api/v1/wiki` | **2** | Technical repair articles & machine fault-code knowledge base |
| `MatchingController` | `/api/v1/matching` | **1** | Ranked candidate specialists with full distance/skill composite score breakdown |
| `TrackingController` | `/api/v1/tracking` | **1** | Live PostGIS GPS coordinates & real-time ETA telemetry |
| `VideoConsultationController` | `/api/v1/consultations` | **1** | Scheduled remote diagnostic video consultations |
| `HealthController` | `/api/v1/health` | **1** | Public service liveness & platform tagline heartbeat |

<details>
<summary><strong>Click to view Sample REST API Request & Response Payloads</strong></summary>

#### 1. Send Live OTP (`POST /api/v1/auth/send-otp`)
```json
// Request
{ "phone": "+919876543210", "role": "OWNER" }

// Response (200 OK)
{
  "success": true,
  "message": "OTP sent successfully",
  "data": { "expiresInSeconds": 300, "maskedPhone": "+91******3210" }
}
```

#### 2. Gemini AI Fault Triage (`POST /api/v1/ai/triage`)
```json
// Request
{
  "industry": "INDUSTRIAL",
  "assetName": "Siemens Sinumerik 828D CNC Spindle",
  "symptom": "Spindle over-temperature alarm 700012 with 84 dB high-pitch bearing whine"
}

// Response (200 OK)
{
  "success": true,
  "data": {
    "severity": "CRITICAL",
    "requiresLoto": true,
    "probableCause": "Spindle angular-contact bearing seizure or coolant circulation block",
    "recommendedPath": "PATH_C_DIRECT_DISPATCH",
    "estimatedInrMin": 4500,
    "estimatedInrMax": 12000
  }
}
```

#### 3. Signed Agora Video/Audio Call Token (`POST /api/v1/calls/{jobId}/token`)
```json
// Response (200 OK — verified job owner or assigned technician only)
{
  "success": true,
  "data": {
    "appId": "<AGORA_APP_ID>",
    "channelName": "uptime-job-9821",
    "token": "006...<signed-rtc-token>...",
    "uid": 1042,
    "expiresInSeconds": 3600
  }
}
```

</details>

---

## 9. Database Architecture (Supabase PostgreSQL 17.11 + PostGIS)

Schema evolution is strictly version-controlled via **20 Flyway SQL migrations (`V1`–`V20`)** alongside Supabase managed schemas totaling **148 PostgreSQL tables**, PostGIS GiST spatial indexes, triggers, views, and Supabase Row-Level Security (RLS), accessed through **22 Spring Data JPA repositories**.

| Domain Cluster | Migrations | Representative Tables |
| :--- | :---: | :--- |
| **Identity, Auth & RBAC** | `V1`, `V14`, `V19` | `users`, `otp_verifications`, `refresh_tokens`, `admin_users`, `audit_logs` |
| **Technicians, KYC & Fatigue** | `V2`, `V18` | `technicians`, `technician_skills`, `technician_locations`, `technician_identity_verifications`, `technician_kyc_audit_log` |
| **Jobs, Safety & AI Triage** | `V3`, `V4`, `V5` | `jobs`, `job_path_history`, `job_checklist_items`, `job_media`, `job_disputes`, `matching_scores` |
| **Escrow, GST & Blind Ratings** | `V6`, `V7`, `V9` | `escrow_transactions`, `gst_invoices`, `blind_mutual_ratings`, `warranty_revisit_claims` |
| **Assets, Marketplace & Wiki** | `V8`, `V10`, `V11`, `V12`, `V13` | `asset_records`, `marketplace_products`, `notifications`, `wiki_articles`, `cookie_consents` |
| **PostGIS, Triggers & Supabase RLS** | `V15`, `V16`, `V17`, `V20` | GiST spatial indexes, DB triggers/views, demo industrial cluster seeds, Supabase RLS policies |

<details>
<summary><strong>Click to view all 20 Flyway Migration Files (V1–V20)</strong></summary>

1. `V1__create_users_and_auth.sql` — Core users, roles, OTP logs, refresh tokens
2. `V2__create_technicians.sql` — Specialist profiles, skills, locations, shift fatigue tracking
3. `V3__create_jobs_and_workflow.sql` — Breakdown jobs, 3-path state history, LOTO checklists, media, disputes
4. `V4__create_ai_and_diagnosis.sql` — Gemini AI triage sessions, diagnostic fault trees
5. `V5__create_matching.sql` — Ranked candidate score snapshots & dispatch offers
6. `V6__create_payments.sql` — Razorpay escrow ledger, 18% GST invoices, 88% IMPS payouts
7. `V7__create_ratings.sql` — Blind mutual ratings with simultaneous reveal state
8. `V8__create_industry_specific.sql` — Industrial CNC, Automobile EV/BS-VI, and Electronics asset schemas
9. `V9__create_insurance.sql` — AMC protection plans & warranty revisit claims
10. `V10__create_marketplace.sql` — OEM spare parts catalog, fitment compatibility, orders
11. `V11__create_notifications.sql` — Multi-channel user & technician notifications
12. `V12__create_analytics_and_logs.sql` — Platform telemetry, SLA metrics, DPDP cookie consents
13. `V13__create_wiki.sql` — Technical repair wiki & machine fault codes
14. `V14__create_admin.sql` — Admin accounts, 2FA config, immutable audit trail
15. `V15__add_indexes_and_spatial.sql` — Composite B-Tree & PostGIS GiST spatial indexes
16. `V16__add_triggers_and_views.sql` — Automated timestamp triggers & reporting views
17. `V17__seed_demo_data.sql` — Realistic Peenya / Bengaluru industrial cluster demo records
18. `V18__technician_kyc_and_skill_verification.sql` — 3-step Aadhaar e-KYC, liveness, UPI penny-drop, Ustad MCQ tables
19. `V19__align_admin_users_role.sql` — Standardized RBAC admin role constraints
20. `V20__supabase_rls_postgis_and_84_screen_sync.sql` — Supabase RLS security policies & full cross-screen schema sync

</details>

---

## 10. Security, Privacy & Safety Compliance

| Security / Safety Domain | Control Implemented in UPTIME |
| :--- | :--- |
| **Asymmetric Auth (`RS256`)** | 2048-bit RSA keypair via `JwtTokenProvider`; Admin 2FA uses a strictly scoped `TEMP_2FA` token permitted only on `/api/v1/admin/auth/verify-2fa`. |
| **Distributed OTP & Brute-Force Guard** | `UpstashRedisStore` persists BCrypt-hashed single-use OTPs (`5 min` TTL), enforces `30 min` lockouts after 3 failed attempts, and stores single-use `7-day` refresh tokens. |
| **Authenticated WebSockets** | `WebSocketConfig` intercepts `StompCommand.CONNECT`, validates RS256 Bearer tokens, and enforces origin whitelisting via `CORS_ALLOWED_ORIGINS`. |
| **Strict Access Control & IDOR Guard** | Explicit public auth allowlist (`/me` and `/logout` require valid JWT); `/h2-console/**` & Swagger gated in `prod`; `CallSessionService` verifies job participant ownership on `/api/v1/calls/*`. |
| **DPDP Act 2023 Data Privacy** | Full **12-digit raw Aadhaar numbers are hard-blocked** at Backend, Tech Web, and Tech Mobile layers; only masked last-4 digits are persisted; Owner Web enforces granular cookie consent. |
| **415V LOTO & ISO 45001 Field Safety** | Electrical isolation checklist (3 mandatory steps) + 6-digit plant supervisor Arrival OTP unlock repair start; fatigued technicians are automatically filtered out of matching queries. |
| **Non-Blocking Cloud Email** | `BrevoEmailService` executes asynchronously (`CompletableFuture.runAsync`) so database `@Transactional` login and booking commits never stall on external SMTP/HTTP latency. |

---

## 11. Technology Stack & Live Cloud Integrations

| Layer | Technologies | Role in UPTIME |
| :--- | :--- | :--- |
| **Backend Core** | Java 17 • Spring Boot 3.3.5 • Spring Security • Spring Data JPA • Maven | 18 REST Controllers, 93 APIs, STOMP WebSocket, Flyway |
| **Database & Geospatial** | Supabase PostgreSQL 17.11 • PostGIS • HikariCP | 148 tables (Flyway `V1`–`V20` + Supabase schemas), `ST_DWithin` radius search, RLS |
| **Cache & Session Store** | Upstash Redis REST API (with local TTL fallback) | OTP hashes, brute-force lockouts, refresh tokens, call sessions |
| **Web Portals (3 Apps)** | React 18 • TypeScript • Vite 6 • Tailwind CSS • npm Workspaces | `owner-web`, `tech-web`, `admin-web`, `@uptime/shared` |
| **Mobile Apps (2 APKs)** | Flutter 3.x • Dart • Material 3 • Riverpod 2.x • Dio | Cloud-connected Android Release APKs (Owner & Technician) |
| **AI & Real-Time Media** | Google Gemini API • Agora RTC (`006` Token Builder) • WebRTC | Structured fault triage, live video/audio diagnostic calls |
| **Messaging & OTP** | 2Factor.in (Live) • Twilio SMS (Supported) • Brevo Email v3 • RabbitMQ | Live mobile OTP, async login/booking emails, event bus |
| **Maps, Payments & Proof** | OpenStreetMap (Free) • Razorpay Escrow • Cloudinary | Zero-cost live GPS radar, 18% GST checkout, before/after proof |

<details>
<summary><strong>Click to expand Complete Monorepo Directory Tree</strong></summary>

```text
uptime/
├── backend/                                 # Spring Boot 3.3.5 (Java 17, Maven) — see backend/README.md
│   ├── Dockerfile                           # Multi-stage Maven 3.9.9 + Temurin 17 JRE (512MB Render tuned)
│   ├── pom.xml                              # JPA, Security, Flyway, JJWT, OpenAPI, WebSocket, Actuator
│   ├── .env.example                         # Complete environment variable template
│   ├── run-with-env.ps1                     # Windows PowerShell local launcher
│   └── src/
│       ├── main/java/com/uptime/
│       │   ├── config/                      # SecurityConfig, CorsConfig, WebSocketConfig (STOMP JWT)
│       │   ├── security/                    # JwtTokenProvider (RS256), JwtAuthFilter, UpstashRedisStore
│       │   ├── common/                      # ApiResponse, ErrorCodes, PhoneUtils (DPDP Guard), GeoUtils
│       │   └── modules/                     # 18 modular feature packages (auth, ai, call, job, matching, technician, ...)
│       ├── main/resources/
│       │   ├── application.yml              # Dynamic ${PORT:${SERVER_PORT:8080}} binding
│       │   ├── application-demo.yml         # Supabase PostgreSQL 17.11 + Hikari pool 5 + Flyway V1-V20
│       │   └── db/migration/                # V1__*.sql through V20__supabase_rls_postgis_and_84_screen_sync.sql
│       └── test/java/com/uptime/            # 7 JUnit 5 test suites (18/18 tests passing)
│
├── apps/
│   ├── owner-web/                           # React 18 + TS + Vite (:3000) — 18 pages + LiveCallModal + vercel.json
│   ├── tech-web/                            # React 18 + TS + Vite (:3001) — 7 pages + 3-Step e-KYC + vercel.json
│   ├── admin-web/                           # React 18 + TS + Vite (:3002) — 7 pages + 2FA + Audit + vercel.json
│   ├── owner-app/                           # Flutter 3 Material 3 Android App (Riverpod 2.x, cloud-wired)
│   └── technician-app/                      # Flutter 3 Material 3 Android App (Riverpod 2.x, cloud-wired)
│
├── packages/
│   └── shared/                              # @uptime/shared TypeScript API SDK, AuthProvider & OSM TrackingCard
│
├── design-system/                           # 6 standalone HTML design-system & interactive prototype showcases
├── docs/                                    # PRD, Architecture, Database, API, KYC, Security, Testing + docs/assets/
├── render.yaml                              # 1-click Render Docker Blueprint
├── package.json                             # npm workspaces monorepo root
└── README.md                                # This documentation
```

</details>

---

## 12. Testing & Verification

Every layer of UPTIME has been independently verified with automated unit, widget, build, and live browser tests:

| Verification Suite | Scope Covered | Command | Result |
| :--- | :--- | :--- | :---: |
| **Backend JUnit 5 Suite** | `ScoringEngine`, `AuthFlow`, `CallToken (006)`, `JobLifecycle`, `Payment/GST`, `BlindRating`, `AppContext` | `cd backend && .\mvnw.cmd test -o` | ✅ **18 / 18 PASSED** |
| **Owner Flutter Tests** | OTP auth, fault reporting, AI triage, matching flow | `cd apps/owner-app && flutter test --no-pub` | ✅ **4 / 4 PASSED** |
| **Technician Flutter Tests** | Enforced OTP login, SOS accept, LOTO, Aadhaar e-KYC guard | `cd apps/technician-app && flutter test --no-pub` | ✅ **5 / 5 PASSED** |
| **Web TypeScript + Vite Builds** | Zero TS errors & clean production bundles across all 3 portals | `npm run build` | ✅ **3 / 3 PASSED** |
| **Live Browser E2E Checks** | Owner (`6/6`), Tech (`5/5`), Admin (`8/8`) live flows | Automated browser verification | ✅ **19 / 19 PASSED** |

---

## 13. Quick Start & Local Development

### Prerequisites
- **Java 17+** (JDK 17 or 21) &bull; **Node.js 20+** &bull; **Flutter 3.x** (only required for mobile builds)

### Step 1 — Configure Environment
```bash
git clone https://github.com/PavanCodeNexus/uptime.git
cd uptime
cp backend/.env.example backend/.env
# Fill in your Supabase DB credentials & API keys inside backend/.env (gitignored)
```

### Step 2 — Launch Spring Boot Backend (`http://localhost:8080`)
```powershell
cd backend
.\run-with-env.ps1
```

### Step 3 — Launch All 3 React Web Portals
```bash
npm install
npm run dev:owner   # Owner Web Portal        -> http://localhost:3000
npm run dev:tech    # Technician Workstation  -> http://localhost:3001
npm run dev:admin   # Admin Ops Console       -> http://localhost:3002
```

<details>
<summary><strong>Click to view Complete Environment Variables Matrix (Backend, Web & Mobile)</strong></summary>

| Target | Variable | Purpose |
| :--- | :--- | :--- |
| **Backend** | `SPRING_PROFILES_ACTIVE` | `demo` (Supabase + live APIs) or `prod` (locks H2/Swagger) |
| **Backend** | `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` | Supabase PostgreSQL 17.11 pooler JDBC connection |
| **Backend** | `UPSTASH_REDIS_REST_URL`, `UPSTASH_REDIS_REST_TOKEN` | Distributed OTP hashes, 30-min lockouts & refresh tokens |
| **Backend** | `GEMINI_API_KEY`, `GEMINI_MODEL` | Google Gemini AI fault triage (`gemini-2.0-flash`) |
| **Backend** | `TWOFACTOR_API_KEY` *(or `TWILIO_*`)* | Live 6-digit Indian mobile OTP delivery |
| **Backend** | `AGORA_APP_ID`, `AGORA_APP_CERTIFICATE` | Pure-Java Agora `006` RTC token generation |
| **Backend** | `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET` | Escrow checkout & payment signature verification |
| **Backend** | `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` | Before/After repair evidence & KYC media storage |
| **Backend** | `BREVO_API_KEY`, `BREVO_SENDER_EMAIL`, `BREVO_SENDER_NAME` | Non-blocking async login & booking confirmation emails |
| **Backend** | `CORS_ALLOWED_ORIGINS` | Comma-separated Vercel & localhost frontend origins |
| **Web (x3)** | `VITE_API_BASE_URL`, `VITE_WS_URL` | `https://uptime-backend-38vn.onrender.com` & `/ws` |
| **Mobile (x2)** | `--dart-define=API_URL=...`, `--dart-define=WS_URL=...` | Cloud Render HTTPS REST & WSS STOMP endpoints |

</details>

---

## 14. Cloud Deployment (Render + Vercel + APKs)

### 1. Backend on Render (Docker Blueprint)
- Connect `PavanCodeNexus/uptime` via **Render &rarr; New &rarr; Blueprint** — auto-detects [`render.yaml`](render.yaml) and [`backend/Dockerfile`](backend/Dockerfile) (`maven:3.9.9-eclipse-temurin-17-alpine` build stage + `eclipse-temurin:17-jre-alpine` non-root runtime with `-XX:MaxRAMPercentage=70.0 -XX:+UseSerialGC`).
- Add your environment variables and include all live Vercel URLs inside `CORS_ALLOWED_ORIGINS`.

### 2. Three React Web Portals Live on Vercel
All three portals are deployed on Vercel with pre-configured monorepo `vercel.json` files (`installCommand: "cd ../.. && npm install --include=dev"` + SPA rewrites):

| Vercel Project | Live URL | Root Directory | Required Environment Variables |
| :--- | :--- | :--- | :--- |
| **UPTIME Owner Web** | https://uptime-owner-web.vercel.app/ | `apps/owner-web` | `VITE_API_BASE_URL=https://uptime-backend-38vn.onrender.com`<br>`VITE_WS_URL=https://uptime-backend-38vn.onrender.com/ws` |
| **UPTIME Tech Web** | https://uptime-tech-web.vercel.app/ | `apps/tech-web` | Same 2 variables |
| **UPTIME Admin Console** | https://uptime-admin-web.vercel.app/login | `apps/admin-web` | Same 2 variables |

**Render `CORS_ALLOWED_ORIGINS` Configuration:**
```text
https://uptime-owner-web.vercel.app,https://uptime-tech-web.vercel.app,https://uptime-admin-web.vercel.app,http://localhost:3000,http://localhost:3001,http://localhost:3002
```

### 3. Cloud-Connected Android Release APKs
```bash
# Owner APK (outputs releases/UPTIME-Owner-release.apk)
cd apps/owner-app
flutter build apk --release --dart-define=FLAVOR=production \
  --dart-define=API_URL=https://uptime-backend-38vn.onrender.com/api/v1 \
  --dart-define=WS_URL=wss://uptime-backend-38vn.onrender.com/ws

# Technician APK (outputs releases/UPTIME-Technician-release.apk)
cd ../technician-app
flutter build apk --release --dart-define=FLAVOR=production \
  --dart-define=API_URL=https://uptime-backend-38vn.onrender.com/api/v1 \
  --dart-define=WS_URL=wss://uptime-backend-38vn.onrender.com/ws
```

---

## 15. Documentation Index & Academic Deliverables

- **Module READMEs:** [`backend`](backend/README.md) &bull; [`owner-web`](apps/owner-web/README.md) &bull; [`tech-web`](apps/tech-web/README.md) &bull; [`admin-web`](apps/admin-web/README.md) &bull; [`owner-app`](apps/owner-app/README.md) &bull; [`technician-app`](apps/technician-app/README.md) &bull; [`@uptime/shared`](packages/shared/README.md)
- **Engineering Specs (`/docs`):** [`PRD.md`](docs/PRD.md) &bull; [`ARCHITECTURE.md`](docs/ARCHITECTURE.md) &bull; [`DATABASE.md`](docs/DATABASE.md) &bull; [`API.md`](docs/API.md) &bull; [`TECHNICIAN_VERIFICATION.md`](docs/TECHNICIAN_VERIFICATION.md) &bull; [`SECURITY.md`](docs/SECURITY.md) &bull; [`DESIGN.md`](docs/DESIGN.md) &bull; [`TESTING.md`](docs/TESTING.md)
- **VTU / DSATM PBL Final Report (`BCS306`, 41 Pages):** Complete editable `.docx` & print-ready `.pdf` with 17 original architecture diagrams, 5 real-data Matplotlib charts, and live UI screenshots.
- **Interactive 3D Reveal.js Presentation & 16:9 PDF (`15 Slides`):** `UPTIME_Presentation/index.html` (3D Convex/Concave/Zoom transitions, 3D tilt cards, 4 live Chart.js charts, speaker notes) & `UPTIME_PBL_3D_Presentation.pdf`.
- **IEEE Research Paper Package:** 10-page two-column `IEEEtran` manuscript (`.pdf`, `.docx`, `.tex`, 11 figures, verified BibTeX).

---

## 16. Project Team & Institution

<div align="center">

**Dayananda Sagar Academy of Technology and Management (DSATM), Bengaluru**  
*Affiliated to Visvesvaraya Technological University (VTU), Belagavi*  
**Department of Computer Science and Engineering** &nbsp;&bull;&nbsp; **Project-Based Learning (`BCS306`, 2025–2026)**

</div>

| Sl. No. | Team Member | USN | Role & Contributions |
| :---: | :--- | :---: | :--- |
| 1 | **Pavan B C** | `1DT25CS206` | System Architecture, Spring Boot Backend, Cloud Deployment, Matching Engine |
| 2 | **Rahul Seervi** | `1DT25CS238` | Frontend Portals, Real-Time WebSockets, UI/UX Engineering |
| 3 | **Prashank S C** | `1DT25CS224` | Database Design, PostGIS Spatial Queries, Security & Testing |
| 4 | **Pratwik Patil** | `1DT25CS227` | Flutter Mobile Apps, AI Triage & Cloud API Integrations |

- **Project Guide:** **Swathi A**, Assistant Professor, Dept. of CSE, DSATM
- **Head of Department:** **Dr. C Nandini**, Dept. of CSE, DSATM
- **Principal:** **Dr. M. Ravishankar**, DSATM

---

<div align="center">
  <sub>Built with engineering rigor in Bengaluru, India &nbsp;&bull;&nbsp; <strong>UPTIME — Downtime Ends Here.</strong></sub>
</div>
