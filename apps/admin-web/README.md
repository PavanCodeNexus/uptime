# UPTIME Admin Operations Console (`apps/admin-web`)

> Executive Operations, KYC Governance & Escrow Audit Console — React 18 + TypeScript + Vite 6 + Tailwind CSS  
> **Live Production URL (Vercel):** https://uptime-admin-web.vercel.app/login  
> **Brand Palette:** Minimal White Surface, Obsidian Black (`#111827`), Olive & Brass Accents

---

## 1. Pages & Capabilities (7 Pages)

| Page | File | Core Functionality |
|---|---|---|
| **2-Step 2FA Admin Auth** | `src/pages/AdminAuthPage.tsx` | Credential check (`TEMP_2FA` scoped token) + 2FA verification |
| **Executive Overview** | `src/pages/OverviewPage.tsx` | Real-time platform KPIs, interactive SVG throughput/dispatch analytics |
| **Dispatch Control** | `src/pages/DispatchesPage.tsx` | Live active jobs, SLA monitoring, manual reassignment & escalation override |
| **Technician KYC Queue** | `src/pages/KycQueuePage.tsx` | Review DigiLocker, selfie liveness, and trade certificates; approve/reject with audit trail |
| **Specialist Roster** | `src/pages/TechniciansPage.tsx` | Online status, fatigue-lock monitoring, verification tier management |
| **Finance & Escrow Ledger** | `src/pages/FinancePage.tsx` | Razorpay escrow holds, 18% GST invoices, 88% IMPS technician payouts |
| **System Settings & Audit** | `src/pages/AdminSettingsPage.tsx` | Immutable administrative audit logs & governance controls |

---

## 2. Local Development

Run from the monorepo root:
```bash
npm install
npm run dev:admin   # Starts on http://localhost:3002
```

Production TypeScript + Vite build check:
```bash
npm run build --workspace=@uptime/admin-web
```

---

## 3. Vercel Deployment

Pre-configured via [`vercel.json`](vercel.json) (`installCommand: "cd ../.. && npm install"`, SPA rewrites).

- **Root Directory:** `apps/admin-web`
- **Framework Preset:** `Vite`
- **Environment Variables:**
  ```env
  VITE_API_BASE_URL=https://uptime-backend-38vn.onrender.com
  VITE_WS_URL=https://uptime-backend-38vn.onrender.com/ws
  ```
