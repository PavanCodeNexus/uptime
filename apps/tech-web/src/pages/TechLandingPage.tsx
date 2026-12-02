import { UptimeEmblem, useAuth } from '@uptime/shared';
import { Link } from 'react-router-dom';

const SECTORS = [
  {
    badge: '40% Distance • 60% Skill',
    title: 'Industrial CNC & 415V Panels',
    payout: '₹3,500 – ₹9,500 / job',
    desc: 'Siemens & Fanuc CNC spindles, PLC fault codes, hydraulic presses, air compressors, and 415V three-phase panels.',
    skills: ['Siemens CNC', '415V LOTO', 'PLC / VFD', 'Hydraulics'],
  },
  {
    badge: '60% Distance • 40% Skill',
    title: 'EV Chargers & Commercial Fleets',
    payout: '₹2,400 – ₹6,500 / job',
    desc: 'Rapid roadside & depot diagnostics for BS-VI trucks, EV fast chargers, battery BMS faults, and ECU scans.',
    skills: ['EV Chargers', 'BMS / HV', 'OBD-II ECU', 'BS-VI Fleet'],
  },
  {
    badge: '35% Distance • 65% Skill',
    title: 'Power UPS, HVAC & Electronics',
    payout: '₹2,800 – ₹7,200 / job',
    desc: 'Three-phase online UPS banks, inverter chillers, PCB micro-diagnostics, and cleanroom utility maintenance.',
    skills: ['3-Phase UPS', 'Inverter HVAC', 'PCB Repair', 'Thermal Audit'],
  },
];

const STEPS = [
  {
    num: '01',
    title: 'Register & Verify Mobile OTP',
    desc: 'Create your specialist profile in 60 seconds with your trade track, cluster, and primary sector.',
  },
  {
    num: '02',
    title: '3-Step DPDP Aadhaar e-KYC',
    desc: 'Complete DigiLocker verification (no 12-digit Aadhaar stored), selfie liveness, and ₹1 UPI penny-drop.',
  },
  {
    num: '03',
    title: 'Go Online & Accept SOS Offers',
    desc: 'Get matched deterministically by verified skill and proximity with upfront INR payout & AI fault brief.',
  },
  {
    num: '04',
    title: 'LOTO, Repair & 88% Instant IMPS',
    desc: 'Verify 6-digit Arrival OTP + 415V LOTO checklist, upload before/after proof, and withdraw earnings instantly.',
  },
];

const GUARANTEES = [
  {
    title: '88% Direct Take-Home Share',
    detail: 'Zero hidden lead-buying credits. Keep 88% of every verified repair fee released straight from Razorpay Escrow via IMPS.',
    tag: 'PAYOUTS',
  },
  {
    title: 'ISO 45001 Shift Fatigue Protection',
    detail: 'Smart 12-hour shift tracking protects you from burnout on hazardous 415V panels and high-voltage EV systems.',
    tag: 'SAFETY',
  },
  {
    title: 'DPDP Act 2023 Privacy First',
    detail: 'Raw 12-digit Aadhaar numbers are hard-blocked on both app and server — only masked last-4 digits are retained.',
    tag: 'PRIVACY',
  },
  {
    title: 'Blind Mutual 5-Star Ratings',
    detail: 'Ratings stay hidden until both plant owner and technician submit — eliminating unfair retaliatory reviews.',
    tag: 'FAIRNESS',
  },
];

export default function TechLandingPage() {
  const { status } = useAuth();
  const signedIn = status === 'authenticated';

  return (
    <div className="min-h-screen bg-[#F4F7F6] text-[#102020]">
      {/* Sticky Top Header */}
      <header className="sticky top-0 z-40 border-b border-[#E2EAE7] bg-white/90 backdrop-blur-md">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-4 px-4 py-3.5 sm:px-6">
          <Link to="/" className="flex items-center gap-3">
            <UptimeEmblem size="md" />
            <div>
              <span className="font-display text-lg font-bold tracking-tight text-[#0F4C4C]">UPTIME</span>
              <span className="ml-2 rounded-full bg-[#EBF3F2] px-2.5 py-0.5 font-mono text-[10px] font-bold text-[#0F4C4C]">
                SPECIALIST
              </span>
            </div>
          </Link>

          <nav className="hidden items-center gap-6 text-xs font-semibold text-[#556868] md:flex" aria-label="Main">
            <a href="#sectors" className="transition-colors hover:text-[#0F4C4C]">Sectors &amp; Payouts</a>
            <a href="#how-it-works" className="transition-colors hover:text-[#0F4C4C]">How It Works</a>
            <a href="#safety" className="transition-colors hover:text-[#0F4C4C]">Safety &amp; e-KYC</a>
          </nav>

          <div className="flex items-center gap-2.5">
            {signedIn ? (
              <Link
                to="/dashboard"
                className="rounded-xl bg-[#0F4C4C] px-4 py-2.5 text-xs font-bold text-white transition-colors hover:bg-[#0A3535]"
              >
                Open Dispatch Cockpit →
              </Link>
            ) : (
              <>
                <Link
                  to="/login"
                  className="rounded-xl border border-[#E2EAE7] bg-white px-4 py-2 text-xs font-bold text-[#0F4C4C] transition-colors hover:border-[#0F4C4C] hover:bg-[#EBF3F2]"
                >
                  Sign In
                </Link>
                <Link
                  to="/signup"
                  className="rounded-xl bg-[#D96B27] px-4 py-2 text-xs font-bold text-white shadow-sm transition-opacity hover:opacity-95"
                >
                  Join as Specialist
                </Link>
              </>
            )}
          </div>
        </div>
      </header>

      {/* Hero Section */}
      <section className="mx-auto max-w-6xl px-4 pb-16 pt-12 sm:px-6 sm:pt-16">
        <div className="grid items-center gap-10 lg:grid-cols-12">
          <div className="animate-tech-in space-y-6 lg:col-span-7">
            <span className="inline-flex items-center gap-2 rounded-full border border-[#CBE0DD] bg-white px-3.5 py-1.5 text-xs font-semibold text-[#0F4C4C]">
              <span className="h-2 w-2 rounded-full bg-[#10B981]" />
              India&apos;s Certified Field Technician Network • Bengaluru &amp; Industrial Corridors
            </span>

            <h1 className="font-display text-4xl font-bold leading-[1.12] tracking-tight text-[#102020] sm:text-5xl">
              Turn your technical mastery into{' '}
              <span className="text-[#0F4C4C]">instant IMPS earnings.</span>
            </h1>

            <p className="max-w-xl text-base leading-relaxed text-[#556868]">
              Accept AI-triaged CNC, EV fleet, and 415V power breakdowns matched to your verified skill level. No
              bidding wars, no unpaid travel — enjoy transparent upfront payouts, digital LOTO safety checklists, and{' '}
              <strong className="text-[#102020]">88% direct take-home pay</strong>.
            </p>

            <div className="flex flex-wrap items-center gap-3 pt-1">
              <Link
                to={signedIn ? '/dashboard' : '/signup'}
                className="inline-flex items-center justify-center rounded-xl bg-[#D96B27] px-6 py-3.5 text-sm font-bold text-white shadow-md transition-opacity hover:opacity-95"
              >
                {signedIn ? 'Go to Dispatch Cockpit →' : 'Register as a New Specialist →'}
              </Link>
              {!signedIn && (
                <Link
                  to="/login"
                  className="inline-flex items-center justify-center rounded-xl border border-[#0F4C4C]/25 bg-white px-6 py-3.5 text-sm font-bold text-[#0F4C4C] transition-colors hover:bg-[#EBF3F2]"
                >
                  Existing Specialist Sign In
                </Link>
              )}
            </div>

            {/* KPI Strip */}
            <div className="grid grid-cols-2 gap-3 pt-3 sm:grid-cols-4">
              <div className="tech-card p-3.5">
                <p className="font-mono text-xl font-bold text-[#0F4C4C]">88%</p>
                <p className="text-[11px] font-medium text-[#556868]">Direct Payout Share</p>
              </div>
              <div className="tech-card p-3.5">
                <p className="font-mono text-xl font-bold text-[#D96B27]">Instant</p>
                <p className="text-[11px] font-medium text-[#556868]">Escrow IMPS Release</p>
              </div>
              <div className="tech-card p-3.5">
                <p className="font-mono text-xl font-bold text-[#10B981]">415V</p>
                <p className="text-[11px] font-medium text-[#556868]">Digital LOTO Guard</p>
              </div>
              <div className="tech-card p-3.5">
                <p className="font-mono text-xl font-bold text-[#0F4C4C]">3-Step</p>
                <p className="text-[11px] font-medium text-[#556868]">DPDP Aadhaar e-KYC</p>
              </div>
            </div>
          </div>

          {/* Live SOS Dispatch Preview Card */}
          <div className="lg:col-span-5">
            <div className="rounded-3xl border border-[#0F4C4C]/15 bg-[#0F4C4C] p-6 text-white shadow-2xl">
              <div className="flex items-center justify-between border-b border-white/10 pb-4">
                <div className="flex items-center gap-2">
                  <span className="h-2.5 w-2.5 animate-pulse rounded-full bg-[#10B981]" />
                  <span className="font-mono text-[11px] font-bold uppercase tracking-wider text-[#A8C9C6]">
                    Live SOS Dispatch Preview
                  </span>
                </div>
                <span className="rounded-full bg-[#D96B27] px-2.5 py-0.5 font-mono text-[10px] font-bold text-white">
                  94% SKILL MATCH
                </span>
              </div>

              <div className="mt-4 space-y-3">
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <p className="font-mono text-[11px] text-[#A8C9C6]">JOB-9948 • PEENYA PHASE 2</p>
                    <h2 className="mt-0.5 font-display text-lg font-bold text-white">
                      Siemens Sinumerik 828D CNC
                    </h2>
                  </div>
                  <div className="text-right">
                    <p className="font-mono text-2xl font-bold text-[#10B981]">₹4,850</p>
                    <p className="text-[10px] text-[#A8C9C6]">Guaranteed Escrow</p>
                  </div>
                </div>

                <div className="rounded-2xl bg-white/8 p-3.5 text-xs leading-relaxed text-[#E2F1EF]">
                  <p className="font-mono text-[10px] font-bold uppercase tracking-wider text-[#FDBA74]">
                    Gemini AI Pre-Dispatch Brief
                  </p>
                  <p className="mt-1">
                    DC Link Overvoltage F30002 during 6000 RPM deceleration. Carry 415V clamp meter &amp; 47Ω braking
                    resistor. LOTO mandatory.
                  </p>
                </div>

                <div className="grid grid-cols-3 gap-2 text-center">
                  <div className="rounded-xl bg-white/8 p-2.5">
                    <p className="font-mono text-sm font-bold text-white">3.4 km</p>
                    <p className="text-[10px] text-[#A8C9C6]">Distance</p>
                  </div>
                  <div className="rounded-xl bg-white/8 p-2.5">
                    <p className="font-mono text-sm font-bold text-white">11 min</p>
                    <p className="text-[10px] text-[#A8C9C6]">OSM ETA</p>
                  </div>
                  <div className="rounded-xl bg-white/8 p-2.5">
                    <p className="font-mono text-sm font-bold text-[#10B981]">Agora HD</p>
                    <p className="text-[10px] text-[#A8C9C6]">Video Triage</p>
                  </div>
                </div>

                <Link
                  to={signedIn ? '/dashboard' : '/signup'}
                  className="mt-2 flex w-full items-center justify-center rounded-xl bg-[#10B981] py-3 text-xs font-bold text-[#052E24] transition-opacity hover:opacity-95"
                >
                  {signedIn ? 'View Live Jobs in Cockpit →' : 'Register to Receive Jobs Like This →'}
                </Link>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Sectors & Payouts */}
      <section id="sectors" className="border-y border-[#E2EAE7] bg-white py-16">
        <div className="mx-auto max-w-6xl px-4 sm:px-6">
          <div className="max-w-2xl">
            <p className="font-mono text-xs font-bold uppercase tracking-[0.14em] text-[#D96B27]">
              Domain-Adaptive Dispatch
            </p>
            <h2 className="mt-1.5 font-display text-3xl font-bold text-[#102020]">
              High-value breakdowns across 3 core engineering sectors
            </h2>
            <p className="mt-2 text-sm text-[#556868]">
              Our Matching Engine rewards certified expertise — not just who clicks fastest — so skilled technicians
              win higher-margin repairs consistently.
            </p>
          </div>

          <div className="mt-8 grid gap-5 md:grid-cols-3">
            {SECTORS.map((s) => (
              <div key={s.title} className="tech-card flex flex-col justify-between p-6">
                <div>
                  <span className="inline-block rounded-full bg-[#EBF3F2] px-3 py-1 font-mono text-[10px] font-bold text-[#0F4C4C]">
                    {s.badge}
                  </span>
                  <h3 className="mt-3 font-display text-lg font-bold text-[#102020]">{s.title}</h3>
                  <p className="mt-1 font-mono text-sm font-bold text-[#D96B27]">{s.payout}</p>
                  <p className="mt-2.5 text-xs leading-relaxed text-[#556868]">{s.desc}</p>
                </div>
                <div className="mt-4 flex flex-wrap gap-1.5 border-t border-[#E2EAE7] pt-4">
                  {s.skills.map((skill) => (
                    <span
                      key={skill}
                      className="rounded-lg bg-[#F4F7F6] px-2.5 py-1 font-mono text-[10px] font-semibold text-[#0F4C4C]"
                    >
                      {skill}
                    </span>
                  ))}
                </div>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* 4-Step Onboarding Journey */}
      <section id="how-it-works" className="mx-auto max-w-6xl px-4 py-16 sm:px-6">
        <div className="max-w-2xl">
          <p className="font-mono text-xs font-bold uppercase tracking-[0.14em] text-[#0F4C4C]">
            Fast Onboarding
          </p>
          <h2 className="mt-1.5 font-display text-3xl font-bold text-[#102020]">
            From registration to your first IMPS payout in 4 clear steps
          </h2>
        </div>

        <div className="mt-8 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          {STEPS.map((st) => (
            <div key={st.num} className="tech-card p-5">
              <span className="font-mono text-2xl font-bold text-[#D96B27]">{st.num}</span>
              <h3 className="mt-2 font-display text-base font-bold text-[#102020]">{st.title}</h3>
              <p className="mt-2 text-xs leading-relaxed text-[#556868]">{st.desc}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Safety, Privacy & Fairness Guarantees */}
      <section id="safety" className="border-t border-[#E2EAE7] bg-white py-16">
        <div className="mx-auto max-w-6xl px-4 sm:px-6">
          <div className="flex flex-wrap items-end justify-between gap-4">
            <div className="max-w-2xl">
              <p className="font-mono text-xs font-bold uppercase tracking-[0.14em] text-[#10B981]">
                Built for Field Professionals
              </p>
              <h2 className="mt-1.5 font-display text-3xl font-bold text-[#102020]">
                Safety, privacy, and fair payouts engineered into every job
              </h2>
            </div>
            <Link
              to={signedIn ? '/verification' : '/signup'}
              className="rounded-xl bg-[#0F4C4C] px-5 py-2.5 text-xs font-bold text-white transition-colors hover:bg-[#0A3535]"
            >
              {signedIn ? 'Check My KYC Status →' : 'Start Specialist Registration →'}
            </Link>
          </div>

          <div className="mt-8 grid gap-5 sm:grid-cols-2">
            {GUARANTEES.map((g) => (
              <div key={g.title} className="rounded-2xl border border-[#E2EAE7] bg-[#F4F7F6] p-6">
                <span className="rounded-full bg-white px-2.5 py-1 font-mono text-[10px] font-bold text-[#0F4C4C]">
                  {g.tag}
                </span>
                <h3 className="mt-3 font-display text-lg font-bold text-[#102020]">{g.title}</h3>
                <p className="mt-1.5 text-xs leading-relaxed text-[#556868]">{g.detail}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Bottom CTA Banner */}
      <section className="mx-auto max-w-6xl px-4 py-14 sm:px-6">
        <div className="flex flex-col items-start justify-between gap-6 rounded-3xl bg-[#0F4C4C] p-8 text-white sm:flex-row sm:items-center sm:p-10">
          <div className="max-w-xl">
            <p className="font-mono text-xs font-bold uppercase tracking-[0.14em] text-[#10B981]">
              ITI / Diploma Certified OR Experienced Ustad
            </p>
            <h2 className="mt-1.5 font-display text-2xl font-bold sm:text-3xl">
              Ready to join the UPTIME Specialist Network?
            </h2>
            <p className="mt-2 text-xs leading-relaxed text-[#CBE0DD] sm:text-sm">
              Register your phone number now, complete 3-step DPDP Aadhaar e-KYC, and start receiving verified
              breakdowns in your industrial cluster.
            </p>
          </div>
          <div className="flex flex-wrap gap-3">
            <Link
              to="/signup"
              className="rounded-xl bg-[#D96B27] px-6 py-3.5 text-sm font-bold text-white shadow-md transition-opacity hover:opacity-95"
            >
              Create Specialist Account →
            </Link>
            <Link
              to="/login"
              className="rounded-xl border border-white/25 bg-white/10 px-5 py-3.5 text-sm font-bold text-white transition-colors hover:bg-white/20"
            >
              Sign In
            </Link>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-[#E2EAE7] bg-white py-6">
        <div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-4 px-4 text-xs text-[#556868] sm:px-6">
          <span className="font-mono text-[11px]">
            UPTIME Specialist Workstation &bull; Verified 415V &amp; Industrial Field Network
          </span>
          <div className="flex items-center gap-4 font-semibold">
            <Link to="/signup" className="hover:text-[#0F4C4C]">Register</Link>
            <Link to="/login" className="hover:text-[#0F4C4C]">Sign In</Link>
            <Link to="/status" className="hover:text-[#0F4C4C]">System Status</Link>
          </div>
        </div>
      </footer>
    </div>
  );
}
