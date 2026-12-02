# UPTIME Technician Workstation (`apps/tech-web`)

> Field Specialist & Industrial Technician Web Portal — React 18 + TypeScript + Vite 6 + Tailwind CSS  
> **Brand Palette:** Pine Teal (`#0F766E`) & Signal Copper (`#EA580C`)

---

## 1. Pages & Capabilities (7 Pages)

| Page | File | Core Functionality |
|---|---|---|
| **Specialist Sign-In** | `src/pages/TechLoginPage.tsx` | Live 2Factor.in Mobile OTP login |
| **Field Cockpit & SOS Radar** | `src/pages/HomePage.tsx` | Online/Offline duty toggle, ISO 45001 shift fatigue guard, live SOS dispatch queue |
| **Assigned Jobs** | `src/pages/JobsPage.tsx` | Active & historical repair dispatches |
| **Live Job Execution** | `src/pages/JobWorkPage.tsx` | Free interactive OpenStreetMap navigation, 6-digit Arrival OTP verification, mandatory 3-step 415V LOTO safety interlock, Agora live video call, before/after Cloudinary proof upload |
| **3-Step Aadhaar e-KYC** | `src/pages/VerificationPage.tsx` | DigiLocker Aadhaar verification + DPDP Act 2023 12-digit blocker, Selfie Liveness verification, UPI ₹1 Penny-Drop payout verification |
| **Earnings & Payout Ledger** | `src/pages/EarningsPage.tsx` | 88% instant IMPS payouts, 18% GST breakdown, blind mutual rating summary |
| **Specialist Profile** | `src/pages/ProfilePage.tsx` | Certified skills, verification tier (`L0`–`L2`), equipment readiness |

- **Real-Time Calling Component:** [`src/components/LiveCallModal.tsx`](src/components/LiveCallModal.tsx) — Signed Agora RTC `006` audio/video remote triage modal with 415V safety banner.

---

## 2. Local Development

Run from the monorepo root:
```bash
npm install
npm run dev:tech    # Starts on http://localhost:3001
```

Production TypeScript + Vite build check:
```bash
npm run build --workspace=@uptime/tech-web
```

---

## 3. Vercel Deployment

Pre-configured via [`vercel.json`](vercel.json) (`installCommand: "cd ../.. && npm install"`, SPA rewrites).

- **Root Directory:** `apps/tech-web`
- **Framework Preset:** `Vite`
- **Environment Variables:**
  ```env
  VITE_API_BASE_URL=https://uptime-backend-38vn.onrender.com
  VITE_WS_URL=https://uptime-backend-38vn.onrender.com/ws
  ```
