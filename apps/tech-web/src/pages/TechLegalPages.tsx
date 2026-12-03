import { UptimeEmblem } from '@uptime/shared';
import { Link } from 'react-router-dom';

function TechLegalShell({ title, updated, children }: { title: string; updated: string; children: React.ReactNode }) {
  return (
    <div className="min-h-screen bg-[#F7FAF9] text-[#112A26]">
      <header className="border-b border-[#E2ECE9] bg-white px-4 py-4">
        <div className="mx-auto flex max-w-4xl items-center justify-between">
          <Link to="/" className="flex items-center gap-2.5">
            <UptimeEmblem size="md" />
            <span className="font-display text-lg font-bold text-[#0F766E]">UPTIME Specialist</span>
          </Link>
          <div className="flex items-center gap-4 text-xs font-bold">
            <Link to="/login" className="text-[#526B66] hover:text-[#0F766E]">Sign In</Link>
            <Link to="/signup" className="rounded-xl bg-[#0D9488] px-3.5 py-2 text-white">Register</Link>
          </div>
        </div>
      </header>
      <main className="mx-auto max-w-4xl px-4 py-10">
        <article className="tech-card space-y-5 p-7 sm:p-10">
          <div className="border-b border-[#E2ECE9] pb-4">
            <p className="font-mono text-[11px] font-bold uppercase tracking-wider text-[#0F766E]">UPTIME Field Specialist Legal</p>
            <h1 className="mt-1 font-display text-2xl font-black text-[#112A26] sm:text-3xl">{title}</h1>
            <p className="mt-1 text-xs text-[#526B66]">Last updated: {updated}</p>
          </div>
          <div className="space-y-4 text-sm leading-relaxed text-[#334155]">{children}</div>
        </article>
      </main>
    </div>
  );
}

export function TechTermsPage() {
  return (
    <TechLegalShell title="Specialist Terms & Conditions" updated="December 2026">
      <p>
        By signing in or registering as an UPTIME Field Specialist, you agree to operate safely and professionally across
        Industrial Machinery, Automobile &amp; EV Fleet, and Electronics &amp; HVAC service dispatches.
      </p>
      <h2 className="font-display text-base font-bold text-[#112A26]">1. 88% Instant IMPS Payouts &amp; Escrow</h2>
      <p>
        Customer payments are held safely in Razorpay Escrow. Upon verified Arrival OTP, completed LOTO checklist, and
        owner handover approval, 88% of service charges (net of applicable 1% TDS &amp; 12% platform fee) settle to your
        verified UPI / bank account.
      </p>
      <h2 className="font-display text-base font-bold text-[#112A26]">2. Mandatory 415V LOTO &amp; ISO 45001 Safety</h2>
      <p>
        Specialists performing high-voltage (415V / 11kV), IBR Boiler, or EV HV battery work must hold valid statutory
        licenses (Track A), complete the digital Lockout-Tagout (LOTO) checklist before energized work, and respect
        automatic 8-hour rest locks after 10 shift hours or 6 consecutive jobs.
      </p>
      <h2 className="font-display text-base font-bold text-[#112A26]">3. 30-Day Workmanship &amp; Fraud Protection</h2>
      <p>
        All completed repairs carry a SHA-256 tamper-locked service certificate and 30-day workmanship warranty. Dual-factor
        arrival verification (6-digit OTP + 500m PostGIS geofence) is mandatory before starting every job clock.
      </p>
    </TechLegalShell>
  );
}

export function TechPrivacyPage() {
  return (
    <TechLegalShell title="Specialist Privacy Policy (DPDP Act 2023)" updated="December 2026">
      <p>
        UPTIME strictly complies with India&apos;s Digital Personal Data Protection (DPDP) Act 2023 for all specialist
        onboarding, KYC verification, and live dispatch telemetry.
      </p>
      <h2 className="font-display text-base font-bold text-[#112A26]">1. Masked Aadhaar &amp; Zero Full-Number Storage</h2>
      <p>
        Full 12-digit Aadhaar numbers are automatically blocked and never stored on UPTIME servers. Only masked last-4
        digits (`XXXX-XXXX-4829`) and DigiLocker verification references are retained for L1–L3 badge issuance.
      </p>
      <h2 className="font-display text-base font-bold text-[#112A26]">2. Live GPS Dispatch &amp; Financial Data</h2>
      <p>
        Location coordinates are used exclusively when you toggle <strong>ONLINE</strong> to calculate domain-adaptive
        40/60 (Industrial), 60/40 (Automobile), and 35/65 (Electronics) dispatch scores and 500m arrival geofences.
      </p>
    </TechLegalShell>
  );
}
