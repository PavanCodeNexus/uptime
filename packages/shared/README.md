# `@uptime/shared` — Shared TypeScript SDK & UI Kit

Shared npm workspace library consumed by all three UPTIME web portals (`apps/owner-web`, `apps/tech-web`, and `apps/admin-web`).

---

## Structure (`src/`)

```text
packages/shared/src/
├── api/                 # Typed REST clients (auth, health, jobs, jobflow, technicians) + Vitest unit tests
├── auth/                # AuthProvider.tsx & RS256 JWT session persistence (session.ts)
├── constants/           # Centralized API route table (apiRoutes.ts), error codes, job state machine
├── design/              # Shared Tailwind preset (tailwind-preset.cjs) & CSS design tokens (tokens.css)
├── lib/                 # HTTP fetch wrapper (http.ts), authenticated STOMP client (stomp.ts), formatters, arrivalCode
├── types/               # Unified domain TypeScript interfaces (AllTypes.ts, api.ts, models.ts)
└── ui/                  # Reusable UI primitives, PhoneLoginPage, AdminLoginPage, TrackingCard (OpenStreetMap + PostGIS)
```

## Highlights

- **Zero-Cost Live Maps (`src/ui/TrackingCard.tsx`):** Interactive OpenStreetMap embed + PostGIS live technician marker & ETA polling without Google Maps billing keys.
- **Authenticated STOMP Helper (`src/lib/stomp.ts`):** Attaches `Authorization: Bearer <token>` on WebSocket `CONNECT` frames for real-time dispatch and telemetry streams.
- **Shared Build Validation:** Type-checked automatically whenever any portal runs `npm run build`.
