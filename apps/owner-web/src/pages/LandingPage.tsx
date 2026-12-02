import { useAuth } from '@uptime/shared';
import { useState, type FormEvent } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { PublicFooter, PublicHeader } from '../components/PublicHeaderFooter';
import type { SectorKind } from '../store/ownerStore';

const INDUSTRIES_DATA: Record<
  SectorKind,
  {
    label: string;
    icon: string;
    headline: string;
    desc: string;
    mttr: string;
    examples: string[];
    badgeColor: string;
  }
> = {
  INDUSTRIAL: {
    label: 'Industrial CNC & Machinery',
    icon: 'fa-industry',
    headline: 'Keep 415V CNC Spindles, Lathes & Presses Running 24/7',
    desc: 'Certified L2/L3 industrial specialists equipped with Fluke 87V CAT IV multimeters, OSHA 415V LOTO safety kits, and genuine SKF/Siemens spares.',
    mttr: '47 min avg MTTR',
    examples: ['Siemens Sinumerik 828D / 840D', 'Fanuc & Haas CNC Mills', 'Hydraulic Presses & Boilers', '3-Phase Servo & VFD Drives'],
    badgeColor: 'text-emerald-800 bg-emerald-50 border-emerald-200',
  },
  AUTOMOTIVE: {
    label: 'Commercial Auto & EV Fleets',
    icon: 'fa-truck-moving',
    headline: 'Highway SOS & Depot Diagnostics for Diesel & EV Fleets',
    desc: 'Instant OBD-II fault scanning, BS-VI DEF injector service, battery thermal management, and roadside recovery across major freight corridors.',
    mttr: '38 min avg MTTR',
    examples: ['Tata Prima & Ashok Leyland BS-VI', 'BharatBenz Heavy Commercial', 'Commercial EV Delivery Vans', 'Electric Warehouse Forklifts'],
    badgeColor: 'text-zinc-800 bg-zinc-100 border-zinc-200',
  },
  ELECTRONICS: {
    label: 'Cleanroom & Power Electronics',
    icon: 'fa-microchip',
    headline: 'Precision Power Protection for Server Rooms & SMT Lines',
    desc: 'Zero-downtime servicing for online UPS arrays, 3-phase transformers, harmonic filters, and automated cleanroom manufacturing equipment.',
    mttr: '44 min avg MTTR',
    examples: ['APC & Eaton 40–250kVA UPS', '3-Phase Power Transformers', 'SMT Pick-and-Place Lines', 'Power Factor Capacitor Banks'],
    badgeColor: 'text-emerald-800 bg-emerald-50 border-emerald-200',
  },
};

const TESTIMONIALS = [
  {
    quote: 'Our Siemens 828D spindle tripped mid-shift. UPTIME AI pinpointed the bearing seizure in 20 seconds and an L2 specialist arrived at Peenya Bay 2 in 11 minutes.',
    author: 'Rajeshwar Rao',
    role: 'Plant Director, Apex Precision Tools (Peenya)',
    metric: 'Saved ₹2.4L in shift downtime',
  },
  {
    quote: 'With 54 BS-VI trucks running daily, transparent escrow billing and 18% GST ITC invoices completely eliminated roadside repair fraud for our fleet.',
    author: 'Meenakshi Sundaram',
    role: 'VP Operations, Karnataka Logistics Hub',
    metric: '98.9% fleet uptime',
  },
  {
    quote: 'Digital Twin acoustic monitoring caught a capacitor bank drift 48 hours before our cleanroom UPS could fail. Preventive dispatch paid for our AMC ten times over.',
    author: 'Karthik Subramanian',
    role: 'Facilities Lead, Vidyut Cleanroom Systems',
    metric: 'Zero power outages in 14 months',
  },
];

export default function LandingPage() {
  const { status } = useAuth();
  const navigate = useNavigate();
  const signedIn = status === 'authenticated';

  const [heroSector, setHeroSector] = useState<SectorKind>('INDUSTRIAL');
  const [heroEquipment, setHeroEquipment] = useState('');
  const [heroProblem, setHeroProblem] = useState('');
  const [activeTab, setActiveTab] = useState<SectorKind>('INDUSTRIAL');
  const [testimonialIdx, setTestimonialIdx] = useState(0);

  function goToProtectedFlow(
    targetPath: '/report' | '/ai-triage' | '/dashboard' | '/digital-twin' | '/protection' | '/wallet',
    reason: string,
  ) {
    const draft =
      heroEquipment.trim() || heroProblem.trim()
        ? { industry: heroSector, equipment: heroEquipment.trim(), description: heroProblem.trim() }
        : undefined;

    if (signedIn) {
      navigate(targetPath, { state: draft ? { draft } : undefined });
    } else {
      navigate('/login', { state: { from: targetPath, reason, draft } });
    }
  }

  function handleHeroSubmit(e: FormEvent) {
    e.preventDefault();
    goToProtectedFlow('/report', 'Sign in with your mobile number to book a verified technician for your equipment.');
  }

  const sectorInfo = INDUSTRIES_DATA[activeTab];
  const currentTestimonial = TESTIMONIALS[testimonialIdx];

  return (
    <div className="min-h-screen bg-[#FAFAFA] text-zinc-950 flex flex-col">
      <PublicHeader />

      <main className="flex-1">
        {/* 1. HERO + FLOATING INSTANT TRIAGE CARD */}
        <section className="hero-carbon-glow text-white border-b border-zinc-800">
          <div className="mx-auto max-w-7xl px-4 sm:px-6 py-16 lg:py-24 grid grid-cols-1 lg:grid-cols-12 gap-12 items-center">
            <div className="lg:col-span-7 space-y-6">
              <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-white/5 border border-white/10 text-emerald-400 font-mono text-[11px] font-semibold tracking-wide">
                <span className="w-2 h-2 rounded-full bg-emerald-400 pulse-live" aria-hidden="true"></span>
                15-MINUTE EMERGENCY DISPATCH SLA • BENGALURU &amp; CHENNAI CLUSTERS
              </div>

              <h1 className="text-4xl sm:text-5xl lg:text-[54px] font-display font-black tracking-tight leading-[1.06] text-white">
                Zero Unplanned Downtime.{' '}
                <span className="text-emerald-400">Verified Engineers</span> on Site in Minutes.
              </h1>

              <p className="text-base text-zinc-400 leading-relaxed max-w-2xl">
                Report a breakdown, run instant Gemini AI fault triage with 415V safety advisories, dispatch L0–L3 certified technicians, track live GPS arrival, and pay with 100% escrow protection &amp; 18% GST ITC invoices.
              </p>

              <div className="flex flex-wrap items-center gap-3 pt-1">
                <button
                  type="button"
                  onClick={() => goToProtectedFlow('/report', 'Sign in to report a breakdown and dispatch a verified specialist.')}
                  className="min-h-tap px-6 py-3.5 rounded-xl bg-white hover:bg-zinc-200 text-zinc-950 text-sm font-bold shadow-lg transition-colors cursor-pointer flex items-center gap-2"
                >
                  <i className="fa-solid fa-bolt text-emerald-600" aria-hidden="true"></i>
                  <span>Book Emergency Technician</span>
                </button>
                <button
                  type="button"
                  onClick={() => goToProtectedFlow('/ai-triage', 'Sign in to run Gemini 2.5 AI multimodal fault diagnostics on your asset.')}
                  className="min-h-tap px-6 py-3.5 rounded-xl bg-white/8 hover:bg-white/14 border border-white/15 text-white text-sm font-semibold transition-colors cursor-pointer flex items-center gap-2"
                >
                  <i className="fa-solid fa-brain text-emerald-400" aria-hidden="true"></i>
                  <span>Try AI Fault Triage</span>
                </button>
              </div>

              <div className="pt-6 grid grid-cols-2 sm:grid-cols-4 gap-5 border-t border-zinc-800/90">
                <div>
                  <div className="text-2xl font-display font-black text-emerald-400">11.4 min</div>
                  <div className="text-xs text-zinc-400">Median arrival time</div>
                </div>
                <div>
                  <div className="text-2xl font-display font-black text-white">98.4%</div>
                  <div className="text-xs text-zinc-400">On-time SLA rate</div>
                </div>
                <div>
                  <div className="text-2xl font-display font-black text-white">2,840+</div>
                  <div className="text-xs text-zinc-400">Certified engineers</div>
                </div>
                <div>
                  <div className="text-2xl font-display font-black text-emerald-400">100%</div>
                  <div className="text-xs text-zinc-400">Escrow protected</div>
                </div>
              </div>
            </div>

            <div className="lg:col-span-5">
              <form onSubmit={handleHeroSubmit} className="rounded-3xl bg-white text-zinc-950 p-6 sm:p-7 shadow-2xl border border-zinc-200 space-y-5">
                <div className="flex items-center justify-between gap-2">
                  <div>
                    <h2 className="text-lg font-display font-bold text-zinc-950">Instant Breakdown Triage</h2>
                    <p className="text-xs text-zinc-500">Describe what stopped working — get AI diagnosis or dispatch now.</p>
                  </div>
                  <span className="px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-700 border border-emerald-200 font-mono text-[10px] font-bold shrink-0">
                    LIVE 24/7
                  </span>
                </div>

                <div className="space-y-1.5">
                  <span className="block text-[11px] font-mono font-semibold uppercase tracking-wider text-zinc-500">Select Sector</span>
                  <div className="grid grid-cols-3 gap-2">
                    {(
                      [
                        { id: 'INDUSTRIAL', label: 'Industrial', icon: 'fa-industry' },
                        { id: 'AUTOMOTIVE', label: 'Fleet / Auto', icon: 'fa-truck-moving' },
                        { id: 'ELECTRONICS', label: 'Power / UPS', icon: 'fa-microchip' },
                      ] as const
                    ).map((sec) => (
                      <button
                        key={sec.id}
                        type="button"
                        onClick={() => setHeroSector(sec.id)}
                        className={`py-2.5 px-2 rounded-xl border text-xs font-semibold flex flex-col items-center gap-1 transition-colors cursor-pointer ${
                          heroSector === sec.id
                            ? 'border-zinc-950 bg-zinc-950 text-white'
                            : 'border-zinc-200 bg-zinc-50 text-zinc-600 hover:border-zinc-400'
                        }`}
                      >
                        <i className={`fa-solid ${sec.icon}`} aria-hidden="true"></i>
                        <span>{sec.label}</span>
                      </button>
                    ))}
                  </div>
                </div>

                <div className="space-y-1.5">
                  <label htmlFor="hero-equip" className="block text-[11px] font-mono font-semibold uppercase tracking-wider text-zinc-500">
                    Machine, Vehicle or Device
                  </label>
                  <input
                    id="hero-equip"
                    type="text"
                    value={heroEquipment}
                    onChange={(e) => setHeroEquipment(e.target.value)}
                    placeholder="e.g. Siemens 828D CNC, Tata Prima BS-VI, 40kVA UPS"
                    className="w-full min-h-[44px] rounded-xl border border-zinc-200 bg-zinc-50/70 px-3.5 text-sm text-zinc-950 placeholder:text-zinc-400 outline-none focus:bg-white focus:border-zinc-950 focus:ring-2 focus:ring-zinc-950/10"
                  />
                </div>

                <div className="space-y-1.5">
                  <label htmlFor="hero-desc" className="block text-[11px] font-mono font-semibold uppercase tracking-wider text-zinc-500">
                    Symptom or Error Code
                  </label>
                  <textarea
                    id="hero-desc"
                    rows={3}
                    value={heroProblem}
                    onChange={(e) => setHeroProblem(e.target.value)}
                    placeholder="e.g. Spindle vibration alarm F30002 above 4000 RPM..."
                    className="w-full rounded-xl border border-zinc-200 bg-zinc-50/70 px-3.5 py-2.5 text-sm text-zinc-950 placeholder:text-zinc-400 outline-none focus:bg-white focus:border-zinc-950 focus:ring-2 focus:ring-zinc-950/10"
                  />
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
                  <button
                    type="button"
                    onClick={() => goToProtectedFlow('/ai-triage', 'Sign in to run Gemini AI Fault Triage and view repair cost estimates.')}
                    className="min-h-tap py-3 px-4 rounded-xl border border-zinc-200 bg-white hover:bg-zinc-100 text-zinc-950 text-xs font-semibold transition-colors cursor-pointer flex items-center justify-center gap-2"
                  >
                    <i className="fa-solid fa-wand-magic-sparkles text-emerald-600" aria-hidden="true"></i>
                    <span>Run AI Triage</span>
                  </button>
                  <button
                    type="submit"
                    className="min-h-tap py-3 px-4 rounded-xl bg-zinc-950 hover:bg-zinc-800 text-white text-xs font-semibold shadow-sm transition-colors cursor-pointer flex items-center justify-center gap-2"
                  >
                    <i className="fa-solid fa-user-gear text-emerald-400" aria-hidden="true"></i>
                    <span>Book Technician</span>
                  </button>
                </div>

                <p className="text-[11px] text-zinc-500 text-center">
                  {signedIn
                    ? 'Signed in — your request dispatches directly from your plant account.'
                    : 'No upfront fee. You will sign in with OTP before confirming dispatch.'}
                </p>
              </form>
            </div>
          </div>
        </section>

        {/* 2. HOW IT WORKS */}
        <section id="how-it-works" className="mx-auto max-w-7xl px-4 sm:px-6 py-20 space-y-10">
          <div className="text-center max-w-2xl mx-auto space-y-2">
            <span className="font-mono text-xs font-semibold uppercase tracking-widest text-emerald-700">How UPTIME Works</span>
            <h2 className="text-3xl font-display font-black tracking-tight text-zinc-950">From Breakdown to Running Again in 3 Steps</h2>
            <p className="text-sm text-zinc-500">Built for factory floors, highway logistics, and critical server infrastructure.</p>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            <div className="rounded-2xl bg-white border border-zinc-200/90 p-6 space-y-3 shadow-xs hover:shadow-md transition-shadow">
              <div className="w-10 h-10 rounded-xl bg-zinc-950 text-white flex items-center justify-center font-mono font-bold text-xs">
                01
              </div>
              <h3 className="text-base font-display font-bold text-zinc-950">AI Multimodal Diagnosis</h3>
              <p className="text-sm text-zinc-500 leading-relaxed">
                Describe the symptom, record machine noise, or enter the controller error code. Gemini AI delivers root-cause probability, 415V LOTO warnings, and cost bounds instantly.
              </p>
            </div>

            <div className="rounded-2xl bg-white border border-zinc-200/90 p-6 space-y-3 shadow-xs hover:shadow-md transition-shadow">
              <div className="w-10 h-10 rounded-xl bg-zinc-950 text-white flex items-center justify-center font-mono font-bold text-xs">
                02
              </div>
              <h3 className="text-base font-display font-bold text-zinc-950">40/60 Verified Specialist Match</h3>
              <p className="text-sm text-zinc-500 leading-relaxed">
                Our PostGIS dispatch engine ranks KYC-verified L2/L3 engineers using 40% proximity + 60% OEM trade skill — excluding fatigued technicians automatically (ISO 45001).
              </p>
            </div>

            <div className="rounded-2xl bg-white border border-zinc-200/90 p-6 space-y-3 shadow-xs hover:shadow-md transition-shadow">
              <div className="w-10 h-10 rounded-xl bg-emerald-600 text-white flex items-center justify-center font-mono font-bold text-xs">
                03
              </div>
              <h3 className="text-base font-display font-bold text-zinc-950">500m OTP Handover &amp; Escrow</h3>
              <p className="text-sm text-zinc-500 leading-relaxed">
                Track arrival live on GPS, verify the 6-digit arrival code at your plant gate, pay via 100% protected Razorpay escrow, and receive a 30-day warranty + 18% GST ITC invoice.
              </p>
            </div>
          </div>
        </section>

        {/* 3. CORE PLATFORM FEATURES */}
        <section id="features" className="bg-white border-y border-zinc-200/80 py-20">
          <div className="mx-auto max-w-7xl px-4 sm:px-6 space-y-10">
            <div className="flex flex-wrap items-end justify-between gap-4">
              <div className="max-w-2xl space-y-2">
                <span className="font-mono text-xs font-semibold uppercase tracking-widest text-emerald-700">Complete Maintenance Operating System</span>
                <h2 className="text-3xl font-display font-black tracking-tight text-zinc-950">Everything Your Plant &amp; Fleet Needs in One Portal</h2>
              </div>
              <button
                type="button"
                onClick={() => goToProtectedFlow('/dashboard', 'Sign in to access your plant operations dashboard.')}
                className="text-sm font-semibold text-zinc-950 hover:text-emerald-700 cursor-pointer flex items-center gap-1.5 transition-colors"
              >
                <span>Open Operations Dashboard</span>
                <i className="fa-solid fa-arrow-right text-xs" aria-hidden="true"></i>
              </button>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
              {[
                {
                  icon: 'fa-brain text-emerald-700 bg-emerald-50 border border-emerald-100',
                  title: 'Gemini AI Fault Triage & Copilot',
                  desc: 'Instant root-cause detection, step-by-step guided self-repair copilot, mandatory 415V electrical safety alerts, and upfront ₹ cost range.',
                  cta: 'Start AI Triage',
                  onClick: () => goToProtectedFlow('/ai-triage', 'Sign in to run Gemini AI Fault Triage on your equipment.'),
                },
                {
                  icon: 'fa-map-location-dot text-zinc-900 bg-zinc-100 border border-zinc-200',
                  title: 'Live PostGIS GPS Tracking & OTP',
                  desc: 'Watch your assigned specialist approach in real time with ETA updates, 500m geofence arrival lock, and tamper-proof before/after handover evidence.',
                  cta: 'Book Technician',
                  onClick: () => goToProtectedFlow('/report', 'Sign in to book and track a verified field specialist.'),
                },
                {
                  icon: 'fa-wave-square text-emerald-700 bg-emerald-50 border border-emerald-100',
                  title: 'Digital Twin & Acoustic FFT',
                  desc: 'Monitor spindle vibration spectrograms, subsystem health scores, and remaining useful life (RUL) to fix bearings before catastrophic failure.',
                  cta: 'View Digital Twin',
                  onClick: () => goToProtectedFlow('/digital-twin', 'Sign in to view your plant Digital Twin acoustic telemetry.'),
                },
                {
                  icon: 'fa-boxes-stacked text-zinc-900 bg-zinc-100 border border-zinc-200',
                  title: 'OEM Spare Parts Store (60-Min)',
                  desc: 'Order QR-authenticated SKF bearings, Siemens 415V contactors, Bosch DEF injectors, and ABB VFDs with 60-minute cluster runner delivery.',
                  cta: 'Browse Spare Parts',
                  onClick: () => navigate('/marketplace'),
                },
                {
                  icon: 'fa-shield-halved text-emerald-700 bg-emerald-50 border border-emerald-100',
                  title: '30-Day Warranty, Insurance & AMC',
                  desc: 'Every repair includes a 30-day warranty with zero-fee revisit claims, optional ₹15 micro-insurance (₹1L cover), and multi-plant AMC contracts.',
                  cta: 'View Protection Plans',
                  onClick: () => goToProtectedFlow('/protection', 'Sign in to view your warranties, claims, and AMC plans.'),
                },
                {
                  icon: 'fa-book-open text-zinc-900 bg-zinc-100 border border-zinc-200',
                  title: '415V Repair Wiki & GST Escrow Wallet',
                  desc: 'Search verified Siemens/Fanuc wiring pinouts, pre-fund your corporate wallet for 1-click SOS dispatch, and download 18% GST ITC invoices.',
                  cta: 'Explore Repair Wiki',
                  onClick: () => navigate('/wiki'),
                },
              ].map((feat) => (
                <article key={feat.title} className="rounded-2xl border border-zinc-200/90 bg-[#FAFAFA] p-6 flex flex-col justify-between gap-4 hover:border-zinc-400 hover:bg-white transition-all">
                  <div className="space-y-3">
                    <div className={`w-10 h-10 rounded-xl flex items-center justify-center text-base ${feat.icon}`} aria-hidden="true">
                      <i className={`fa-solid ${feat.icon.split(' ')[0]}`}></i>
                    </div>
                    <h3 className="text-base font-display font-bold text-zinc-950">{feat.title}</h3>
                    <p className="text-sm text-zinc-500 leading-relaxed">{feat.desc}</p>
                  </div>
                  <button
                    type="button"
                    onClick={feat.onClick}
                    className="self-start text-xs font-semibold text-zinc-950 hover:text-emerald-700 flex items-center gap-1.5 cursor-pointer transition-colors"
                  >
                    <span>{feat.cta}</span>
                    <i className="fa-solid fa-arrow-right text-[10px]" aria-hidden="true"></i>
                  </button>
                </article>
              ))}
            </div>
          </div>
        </section>

        {/* 4. INDUSTRIES TABS */}
        <section id="industries" className="mx-auto max-w-7xl px-4 sm:px-6 py-20 space-y-8">
          <div className="text-center max-w-2xl mx-auto space-y-2">
            <span className="font-mono text-xs font-semibold uppercase tracking-widest text-emerald-700">Specialized Verticals</span>
            <h2 className="text-3xl font-display font-black tracking-tight text-zinc-950">Dedicated Specialists for Every Asset Class</h2>
          </div>

          <div className="flex flex-wrap justify-center gap-2" role="tablist" aria-label="Industries">
            {(Object.keys(INDUSTRIES_DATA) as SectorKind[]).map((key) => {
              const item = INDUSTRIES_DATA[key];
              const active = activeTab === key;
              return (
                <button
                  key={key}
                  type="button"
                  role="tab"
                  aria-selected={active}
                  onClick={() => setActiveTab(key)}
                  className={`min-h-[44px] px-5 py-2.5 rounded-xl text-xs sm:text-sm font-semibold flex items-center gap-2 transition-colors cursor-pointer ${
                    active ? 'bg-zinc-950 text-white shadow-sm' : 'bg-white border border-zinc-200 text-zinc-700 hover:bg-zinc-100'
                  }`}
                >
                  <i className={`fa-solid ${item.icon}`} aria-hidden="true"></i>
                  <span>{item.label}</span>
                </button>
              );
            })}
          </div>

          <div className="rounded-3xl bg-white border border-zinc-200 p-7 sm:p-9 grid grid-cols-1 lg:grid-cols-12 gap-8 items-center shadow-xs">
            <div className="lg:col-span-7 space-y-4">
              <span className={`inline-block px-3 py-1 rounded-full border font-mono text-xs font-semibold ${sectorInfo.badgeColor}`}>
                {sectorInfo.mttr}
              </span>
              <h3 className="text-2xl font-display font-bold text-zinc-950">{sectorInfo.headline}</h3>
              <p className="text-sm text-zinc-500 leading-relaxed">{sectorInfo.desc}</p>
              <button
                type="button"
                onClick={() => {
                  setHeroSector(activeTab);
                  goToProtectedFlow('/report', `Sign in to dispatch a certified ${sectorInfo.label} specialist.`);
                }}
                className="min-h-tap px-5 py-3 rounded-xl bg-zinc-950 hover:bg-zinc-800 text-white text-xs sm:text-sm font-semibold cursor-pointer inline-flex items-center gap-2 transition-colors"
              >
                <span>Request {sectorInfo.label} Engineer</span>
                <i className="fa-solid fa-arrow-right text-xs text-emerald-400" aria-hidden="true"></i>
              </button>
            </div>
            <div className="lg:col-span-5 grid grid-cols-1 sm:grid-cols-2 gap-3">
              {sectorInfo.examples.map((ex) => (
                <div key={ex} className="p-4 rounded-2xl bg-zinc-50 border border-zinc-200/80 flex items-center gap-2.5 text-xs font-semibold text-zinc-800">
                  <i className="fa-solid fa-circle-check text-emerald-600 shrink-0" aria-hidden="true"></i>
                  <span>{ex}</span>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* 5. PRICING */}
        <section id="pricing" className="bg-white border-y border-zinc-200/80 py-20">
          <div className="mx-auto max-w-7xl px-4 sm:px-6 space-y-10">
            <div className="text-center max-w-2xl mx-auto space-y-2">
              <span className="font-mono text-xs font-semibold uppercase tracking-widest text-emerald-700">Transparent Pricing</span>
              <h2 className="text-3xl font-display font-black tracking-tight text-zinc-950">Start Free or Lock Guaranteed 15-Minute SLAs</h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
              <div className="rounded-3xl border border-zinc-200 bg-[#FAFAFA] p-7 flex flex-col justify-between space-y-6">
                <div className="space-y-3">
                  <div className="font-mono text-xs font-semibold text-zinc-500 uppercase">Pay-Per-Repair</div>
                  <div className="text-3xl font-display font-black text-zinc-950">
                    ₹0 <span className="text-sm font-normal text-zinc-500">/ month</span>
                  </div>
                  <p className="text-xs text-zinc-500">Ideal for single-machine workshops and individual vehicle owners.</p>
                  <ul className="space-y-2 pt-3 text-xs text-zinc-700">
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-600" aria-hidden="true"></i>Free Gemini AI Fault Triage &amp; Copilot</li>
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-600" aria-hidden="true"></i>100% Escrow payment protection</li>
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-600" aria-hidden="true"></i>30-Day Repair Warranty on every job</li>
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-600" aria-hidden="true"></i>18% GST ITC invoices</li>
                  </ul>
                </div>
                <Link to="/signup" className="w-full py-3 rounded-xl border border-zinc-300 bg-white hover:bg-zinc-100 text-center text-xs font-semibold text-zinc-950 transition-colors">
                  Create Free Account
                </Link>
              </div>

              <div className="hero-carbon-glow rounded-3xl border border-zinc-800 text-white p-7 flex flex-col justify-between space-y-6 shadow-2xl ring-1 ring-emerald-500/30">
                <div className="space-y-3">
                  <div className="flex items-center justify-between">
                    <span className="font-mono text-xs font-semibold text-emerald-400 uppercase">UPTIME Pro Pass</span>
                    <span className="px-2.5 py-0.5 rounded-full bg-emerald-500/15 text-emerald-400 border border-emerald-500/30 font-mono text-[10px] font-bold">MOST POPULAR</span>
                  </div>
                  <div className="text-3xl font-display font-black">
                    ₹999 <span className="text-sm font-normal text-zinc-400">/ month</span>
                  </div>
                  <p className="text-xs text-zinc-400">Built for MSME factories and active commercial fleets.</p>
                  <ul className="space-y-2 pt-3 text-xs text-zinc-200">
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-400" aria-hidden="true"></i>₹0 Platform booking &amp; express runner fees</li>
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-400" aria-hidden="true"></i>Priority 15-Minute Emergency SOS SLA</li>
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-400" aria-hidden="true"></i>5 Free Digital Twin Acoustic FFT slots</li>
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-400" aria-hidden="true"></i>Pre-funded Corporate Wallet + 1-click dispatch</li>
                  </ul>
                </div>
                <button
                  type="button"
                  onClick={() => goToProtectedFlow('/wallet', 'Sign in to activate your 30-day free UPTIME Pro Pass trial.')}
                  className="w-full py-3 rounded-xl bg-white hover:bg-zinc-200 text-zinc-950 text-xs font-bold cursor-pointer transition-colors"
                >
                  Start 30-Day Free Trial
                </button>
              </div>

              <div className="rounded-3xl border border-zinc-200 bg-[#FAFAFA] p-7 flex flex-col justify-between space-y-6">
                <div className="space-y-3">
                  <div className="font-mono text-xs font-semibold text-zinc-500 uppercase">Enterprise Multi-Plant AMC</div>
                  <div className="text-3xl font-display font-black text-zinc-950">
                    Custom <span className="text-sm font-normal text-zinc-500">/ plant</span>
                  </div>
                  <p className="text-xs text-zinc-500">For multi-facility industrial estates and 50+ vehicle fleets.</p>
                  <ul className="space-y-2 pt-3 text-xs text-zinc-700">
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-600" aria-hidden="true"></i>Dedicated L3 cluster lead engineer</li>
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-600" aria-hidden="true"></i>Quarterly thermography &amp; acoustic audits</li>
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-600" aria-hidden="true"></i>Pre-stocked critical OEM spares at cluster depot</li>
                    <li className="flex items-center gap-2"><i className="fa-solid fa-check text-emerald-600" aria-hidden="true"></i>PO-based Net-30 corporate billing</li>
                  </ul>
                </div>
                <button
                  type="button"
                  onClick={() => goToProtectedFlow('/protection', 'Sign in to configure multi-plant Annual Maintenance Contracts.')}
                  className="w-full py-3 rounded-xl bg-zinc-950 hover:bg-zinc-800 text-white text-xs font-semibold cursor-pointer transition-colors"
                >
                  Configure AMC Plan
                </button>
              </div>
            </div>
          </div>
        </section>

        {/* 6. TESTIMONIALS */}
        <section className="mx-auto max-w-7xl px-4 sm:px-6 py-20">
          <div className="rounded-3xl bg-white border border-zinc-200 p-8 sm:p-10 shadow-xs space-y-6">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div>
                <span className="font-mono text-xs font-semibold uppercase tracking-widest text-emerald-700">Verified Plant Outcomes</span>
                <h2 className="text-2xl font-display font-bold text-zinc-950 mt-1">Trusted Across Peenya, Whitefield &amp; E-City</h2>
              </div>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  aria-label="Previous testimonial"
                  onClick={() => setTestimonialIdx((i) => (i - 1 + TESTIMONIALS.length) % TESTIMONIALS.length)}
                  className="w-10 h-10 rounded-xl border border-zinc-200 bg-white hover:bg-zinc-950 hover:text-white flex items-center justify-center text-zinc-700 cursor-pointer transition-colors"
                >
                  <i className="fa-solid fa-chevron-left text-xs" aria-hidden="true"></i>
                </button>
                <span className="font-mono text-xs text-zinc-600 font-semibold px-1">
                  {testimonialIdx + 1} / {TESTIMONIALS.length}
                </span>
                <button
                  type="button"
                  aria-label="Next testimonial"
                  onClick={() => setTestimonialIdx((i) => (i + 1) % TESTIMONIALS.length)}
                  className="w-10 h-10 rounded-xl border border-zinc-200 bg-white hover:bg-zinc-950 hover:text-white flex items-center justify-center text-zinc-700 cursor-pointer transition-colors"
                >
                  <i className="fa-solid fa-chevron-right text-xs" aria-hidden="true"></i>
                </button>
              </div>
            </div>

            <blockquote className="text-lg sm:text-xl font-medium text-zinc-800 leading-relaxed max-w-4xl">
              &ldquo;{currentTestimonial.quote}&rdquo;
            </blockquote>

            <div className="flex flex-wrap items-center justify-between gap-3 pt-4 border-t border-zinc-100">
              <div>
                <div className="text-sm font-display font-bold text-zinc-950">{currentTestimonial.author}</div>
                <div className="text-xs text-zinc-500">{currentTestimonial.role}</div>
              </div>
              <span className="px-3.5 py-1.5 rounded-full bg-emerald-50 border border-emerald-200 text-emerald-800 font-mono text-xs font-semibold">
                {currentTestimonial.metric}
              </span>
            </div>
          </div>
        </section>
      </main>

      <PublicFooter />
    </div>
  );
}
