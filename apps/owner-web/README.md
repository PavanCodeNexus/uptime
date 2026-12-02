# UPTIME Owner Web Portal (`apps/owner-web`)

> Asset Owner & Factory Supervisor Web Application — React 18 + TypeScript + Vite 6 + Tailwind CSS  
> **Brand Palette:** Precision Cobalt (`#1E3A8A`) & Signal Orange (`#F97316`)

---

## 1. Pages & Capabilities (18 Pages)

| Page | File | Core Functionality |
|---|---|---|
| **Landing** | `src/pages/LandingPage.tsx` | Multi-sector showcase (Industrial, Automobile, Electronics) & CTAs |
| **Authentication** | `src/pages/OwnerLoginPage.tsx`, `SignupPage.tsx` | Live 2Factor.in Mobile OTP sign-in & registration |
| **Command Dashboard** | `src/pages/DashboardPage.tsx` | Active breakdowns, fleet/plant KPIs, quick emergency dispatch |
| **AI Fault Triage** | `src/pages/AiTriagePage.tsx` | Google Gemini diagnostic analysis, severity, LOTO safety flag & INR cost band |
| **Report Breakdown** | `src/pages/ReportFaultPage.tsx` | 3-path intake (AI Copilot / Video Triage / Direct Dispatch) + 40/60 ranked technicians |
| **Active Job & Live Tracking** | `src/pages/JobsPage.tsx`, `JobDetailPage.tsx` | Interactive OpenStreetMap + PostGIS live GPS radar, 6-digit Arrival OTP, Agora video call, before/after Cloudinary proof, blind mutual rating |
| **Asset Registry & Digital Twin** | `src/pages/AssetsPage.tsx`, `DigitalTwinPage.tsx` | Machine/vehicle lifecycle health, repair history, predictive risk indicators |
| **Spare Parts & Checkout** | `src/pages/MarketplacePage.tsx`, `CartCheckoutPage.tsx` | OEM parts catalog, fitment check, Razorpay escrow checkout |
| **Protection, Wallet & Wiki** | `src/pages/ProtectionPage.tsx`, `WalletPage.tsx`, `WikiPage.tsx` | AMC warranties, 18% GST invoices, technical repair knowledge base |
| **Notifications & Settings** | `src/pages/NotificationsPage.tsx`, `SettingsPage.tsx`, `LegalPages.tsx` | Real-time alerts, profile preferences, DPDP Act 2023 legal & cookie compliance |

- **Real-Time Calling Component:** [`src/components/LiveCallModal.tsx`](src/components/LiveCallModal.tsx) — Signed Agora RTC `006` audio/video diagnostic session with WebRTC camera/mic controls.

---

## 2. Local Development

Run from the monorepo root:
```bash
npm install
npm run dev:owner   # Starts on http://localhost:3000
```

Production TypeScript + Vite build check:
```bash
npm run build --workspace=@uptime/owner-web
```

---

## 3. Vercel Deployment

Pre-configured via [`vercel.json`](vercel.json) (`installCommand: "cd ../.. && npm install"`, SPA rewrites).

- **Root Directory:** `apps/owner-web`
- **Framework Preset:** `Vite`
- **Environment Variables:**
  ```env
  VITE_API_BASE_URL=https://uptime-backend-38vn.onrender.com
  VITE_WS_URL=https://uptime-backend-38vn.onrender.com/ws
  ```
