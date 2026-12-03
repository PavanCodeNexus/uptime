import { isValidIndianMobile, normalizeIndianMobile, searchAtoZSpecialties, UptimeEmblem } from '@uptime/shared';
import { useMemo, useState, type FormEvent } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useTechStore } from '../store/techStore';

const CLUSTERS = [
  'Peenya Industrial Area, Bengaluru',
  'Whitefield & Hoodi Tech Corridor',
  'Bommasandra & Jigani Industrial Area',
  'Electronic City Phase 1 & 2',
  'Bidadi & Mysore Road Auto Cluster',
  'Hosur & Attibele Manufacturing Belt',
];

const SECTOR_OPTIONS = [
  { id: 'INDUSTRIAL', label: 'Industrial CNC & 415V Panels', skills: ['Siemens CNC', '415V Panels', 'PLC / VFD', 'Hydraulics'] },
  { id: 'AUTOMOBILE', label: 'EV Chargers & Commercial Fleets', skills: ['EV Chargers', 'BMS / HV', 'OBD-II ECU', 'BS-VI Fleet'] },
  { id: 'ELECTRONICS', label: 'Power UPS, HVAC & Electronics', skills: ['APC UPS', 'Inverter HVAC', 'PCB Diagnostics', 'Thermal Audit'] },
] as const;

export default function TechSignupPage() {
  const navigate = useNavigate();
  const { updateProfile } = useTechStore();

  const [fullName, setFullName] = useState('');
  const [phone, setPhone] = useState('');
  const [cluster, setCluster] = useState(CLUSTERS[0]);
  const [sector, setSector] = useState<(typeof SECTOR_OPTIONS)[number]['id']>('INDUSTRIAL');
  const [track, setTrack] = useState<'CERTIFIED' | 'USTAD'>('CERTIFIED');
  const [experienceYears, setExperienceYears] = useState('4');
  const [upiId, setUpiId] = useState('');
  const [serviceRadiusKm, setServiceRadiusKm] = useState('15');
  const [tradeQuery, setTradeQuery] = useState('');
  const [selectedTrade, setSelectedTrade] = useState<string>('CNC Operator / Technician');
  const [acceptedTerms, setAcceptedTerms] = useState(false);
  const [err, setErr] = useState<string | null>(null);

  const matchingTrades = useMemo(() => searchAtoZSpecialties(tradeQuery, sector, 8), [tradeQuery, sector]);

  function handleSubmit(e: FormEvent) {
    e.preventDefault();
    if (!acceptedTerms) {
      setErr('Please accept the Specialist Terms & Conditions and Privacy Policy to register.');
      return;
    }
    if (fullName.trim().length < 2) {
      setErr('Please enter your full name.');
      return;
    }
    if (!isValidIndianMobile(phone)) {
      setErr('Enter a valid 10-digit Indian mobile number.');
      return;
    }
    if (upiId.trim() && !upiId.includes('@')) {
      setErr('Enter a valid UPI ID (e.g. name@okhdfcbank) or leave blank to add during e-KYC.');
      return;
    }

    setErr(null);
    const cleanPhone = normalizeIndianMobile(phone);
    const selectedSector = SECTOR_OPTIONS.find((s) => s.id === sector) ?? SECTOR_OPTIONS[0];
    const parsedRadius = Math.min(40, Math.max(5, Number(serviceRadiusKm) || 15));

    updateProfile({
      fullName: fullName.trim(),
      phone: `+91 ${cleanPhone}`,
      cluster,
      serviceRadiusKm: parsedRadius,
      tier: track === 'CERTIFIED' && Number(experienceYears) >= 5 ? 'L3 Master 415V' : 'L2 Senior Specialist',
      upiId: upiId.trim() || `${fullName.trim().toLowerCase().replace(/\s+/g, '.')}@upi`,
      skills: [selectedTrade, ...selectedSector.skills.filter((s) => s !== selectedTrade)],
    });

    navigate('/login', {
      state: {
        from: '/verification',
        prefillPhone: cleanPhone,
        prefillName: fullName.trim(),
        reason: `Welcome ${fullName.trim()}! Verify +91 ${cleanPhone} with a 6-digit OTP to activate your Specialist account and complete 3-step Aadhaar e-KYC.`,
      },
    });
  }

  return (
    <div className="flex min-h-screen flex-col justify-center bg-[#F7FAF9] px-4 py-8 text-[#112A26]">
      <div className="mx-auto w-full max-w-3xl space-y-5">
        <div className="flex items-center justify-between text-xs">
          <Link to="/" className="font-bold text-[#526B66] transition-colors hover:text-[#0F766E]">
            ← Back to Home
          </Link>
          <Link to="/login" className="font-bold text-[#0F766E] hover:underline">
            Already registered? Sign In
          </Link>
        </div>

        <form onSubmit={handleSubmit} className="tech-card space-y-6 p-7 sm:p-9" noValidate>
          <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#E2ECE9] pb-5">
            <div className="flex items-center gap-3">
              <UptimeEmblem size="md" />
              <div>
                <p className="font-mono text-[10px] font-bold uppercase tracking-[0.14em] text-[#D97706]">
                  New Specialist Registration
                </p>
                <h1 className="font-display text-xl font-bold text-[#112A26] sm:text-2xl">
                  Join the UPTIME Field Network
                </h1>
                <p className="text-xs text-[#526B66]">
                  Earn 88% instant IMPS payouts with verified industrial, EV fleet &amp; electronics dispatches.
                </p>
              </div>
            </div>
          </div>

          {err && (
            <div className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-xs font-semibold text-red-700">
              {err}
            </div>
          )}

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label htmlFor="reg-name" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#526B66]">
                Full Name *
              </label>
              <input
                id="reg-name"
                type="text"
                autoFocus
                value={fullName}
                onChange={(e) => setFullName(e.target.value)}
                placeholder="e.g. Mahesh Kumar"
                className="w-full rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] px-3.5 py-2.5 text-sm font-semibold text-[#112A26] outline-none focus:border-[#0D9488] focus:bg-white"
              />
            </div>

            <div>
              <label htmlFor="reg-phone" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#526B66]">
                Mobile Number (OTP Login) *
              </label>
              <div className="flex items-center overflow-hidden rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] focus-within:border-[#0D9488] focus-within:bg-white">
                <span className="border-r border-[#E2ECE9] px-3 py-2.5 font-mono text-xs font-bold text-[#0F766E]">
                  +91
                </span>
                <input
                  id="reg-phone"
                  type="tel"
                  inputMode="numeric"
                  value={phone}
                  onChange={(e) => setPhone(e.target.value.replace(/\D/g, '').slice(0, 10))}
                  placeholder="9845099111"
                  className="w-full bg-transparent px-3 py-2.5 font-mono text-sm font-semibold text-[#112A26] outline-none"
                />
              </div>
            </div>

            <div>
              <label htmlFor="reg-cluster" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#526B66]">
                Primary Industrial Cluster
              </label>
              <select
                id="reg-cluster"
                value={cluster}
                onChange={(e) => setCluster(e.target.value)}
                className="w-full rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] px-3.5 py-2.5 text-sm font-semibold text-[#112A26] outline-none focus:border-[#0D9488] focus:bg-white"
              >
                {CLUSTERS.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </select>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label htmlFor="reg-exp" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#526B66]">
                  Experience (Yrs)
                </label>
                <input
                  id="reg-exp"
                  type="number"
                  min={0}
                  max={45}
                  value={experienceYears}
                  onChange={(e) => setExperienceYears(e.target.value)}
                  className="w-full rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] px-3.5 py-2.5 font-mono text-sm font-semibold text-[#112A26] outline-none focus:border-[#0D9488] focus:bg-white"
                />
              </div>
              <div>
                <label htmlFor="reg-radius" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#526B66]">
                  Radius (km)
                </label>
                <input
                  id="reg-radius"
                  type="number"
                  min={5}
                  max={40}
                  value={serviceRadiusKm}
                  onChange={(e) => setServiceRadiusKm(e.target.value)}
                  className="w-full rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] px-3.5 py-2.5 font-mono text-sm font-semibold text-[#112A26] outline-none focus:border-[#0D9488] focus:bg-white"
                />
              </div>
            </div>

            <div className="sm:col-span-2">
              <label htmlFor="reg-upi" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#526B66]">
                UPI ID for Instant 88% IMPS Payouts (Optional — Verified via ₹1 Penny-Drop)
              </label>
              <input
                id="reg-upi"
                type="text"
                value={upiId}
                onChange={(e) => setUpiId(e.target.value)}
                placeholder="e.g. mahesh.tech@okhdfcbank"
                className="w-full rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] px-3.5 py-2.5 font-mono text-sm font-semibold text-[#112A26] outline-none focus:border-[#0D9488] focus:bg-white"
              />
            </div>
          </div>

          {/* Sector Picker */}
          <div className="space-y-2">
            <span className="block font-mono text-[11px] font-bold uppercase tracking-wider text-[#526B66]">
              Primary Equipment Sector
            </span>
            <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-3">
              {SECTOR_OPTIONS.map((opt) => (
                <button
                  key={opt.id}
                  type="button"
                  onClick={() => setSector(opt.id)}
                  className={`cursor-pointer rounded-2xl border-2 p-3.5 text-left text-xs font-bold transition-colors ${
                    sector === opt.id
                      ? 'border-[#0D9488] bg-[#F0FDFA] text-[#0F766E]'
                      : 'border-[#E2ECE9] bg-white text-[#526B66] hover:border-[#0D9488]/40'
                  }`}
                >
                  {opt.label}
                </button>
              ))}
            </div>
          </div>

          {/* Searchable A-Z Trade Specialty Picker (233 specialties) */}
          <div className="space-y-2">
            <label htmlFor="reg-trade-search" className="block font-mono text-[11px] font-bold uppercase tracking-wider text-[#526B66]">
              Your Exact A–Z Trade Specialty ({selectedTrade})
            </label>
            <input
              id="reg-trade-search"
              type="text"
              value={tradeQuery}
              onChange={(e) => setTradeQuery(e.target.value)}
              placeholder="Search your exact trade (e.g. Boiler, CNC, Forklift, EV Battery, Royal Enfield, Split AC, Laptop)..."
              className="w-full rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] px-3.5 py-2.5 text-xs font-semibold text-[#112A26] outline-none focus:border-[#0D9488] focus:bg-white"
            />
            <div className="flex flex-wrap gap-1.5">
              {matchingTrades.map((t) => (
                <button
                  key={t.id}
                  type="button"
                  onClick={() => setSelectedTrade(t.title)}
                  className={`cursor-pointer rounded-lg border px-2.5 py-1 text-[11px] font-bold transition-colors ${
                    selectedTrade === t.title
                      ? 'border-[#0D9488] bg-[#0D9488] text-white'
                      : 'border-[#DCEAE6] bg-white text-[#4B635E] hover:bg-[#F0FDFA]'
                  }`}
                >
                  {t.title}
                </button>
              ))}
            </div>
          </div>

          {/* Verification Track Picker */}
          <div className="space-y-2">
            <span className="block font-mono text-[11px] font-bold uppercase tracking-wider text-[#526B66]">
              Skill Verification Track
            </span>
            <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2">
              <button
                type="button"
                onClick={() => setTrack('CERTIFIED')}
                className={`cursor-pointer rounded-2xl border-2 p-3.5 text-left transition-colors ${
                  track === 'CERTIFIED'
                    ? 'border-[#0D9488] bg-[#F0FDFA]'
                    : 'border-[#E2ECE9] bg-white hover:border-[#0D9488]/40'
                }`}
              >
                <p className="text-xs font-bold text-[#112A26]">Track A — ITI / Diploma / OEM Certified</p>
                <p className="mt-1 text-[11px] text-[#526B66]">
                  Upload NCVT / Diploma / CEA 415V permit for direct L2/L3 emergency dispatch eligibility.
                </p>
              </button>
              <button
                type="button"
                onClick={() => setTrack('USTAD')}
                className={`cursor-pointer rounded-2xl border-2 p-3.5 text-left transition-colors ${
                  track === 'USTAD'
                    ? 'border-[#0D9488] bg-[#F0FDFA]'
                    : 'border-[#E2ECE9] bg-white hover:border-[#0D9488]/40'
                }`}
              >
                <p className="text-xs font-bold text-[#112A26]">Track B — Experienced Ustad (Hands-On)</p>
                <p className="mt-1 text-[11px] text-[#526B66]">
                  No formal degree needed — qualify via Trade + Safety check &amp; practical skill proof.
                </p>
              </button>
            </div>
          </div>

          <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-[#10B981]/30 bg-[#ECFDF5] px-4 py-3 text-xs text-[#065F46]">
            <span className="font-semibold">
              DPDP Act 2023 Compliant • Complete 3-step Aadhaar e-KYC right after OTP verification.
            </span>
            <span className="font-mono font-bold text-[#059669]">ZERO FEES</span>
          </div>

          <label className="flex cursor-pointer items-start gap-2.5 rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] p-3.5 text-xs text-[#4B635E]">
            <input
              type="checkbox"
              checked={acceptedTerms}
              onChange={(e) => {
                setAcceptedTerms(e.target.checked);
                if (e.target.checked && err?.includes('Terms')) setErr(null);
              }}
              className="mt-0.5 h-4 w-4 shrink-0 cursor-pointer rounded accent-[#0D9488]"
            />
            <span className="leading-relaxed">
              I agree to the{' '}
              <Link to="/terms" target="_blank" rel="noopener noreferrer" className="font-bold text-[#0F766E] underline hover:text-[#0D9488]">
                Specialist Terms &amp; Conditions
              </Link>{' '}
              and{' '}
              <Link to="/privacy" target="_blank" rel="noopener noreferrer" className="font-bold text-[#0F766E] underline hover:text-[#0D9488]">
                Privacy Policy
              </Link>{' '}
              (88% Instant IMPS Payouts, Mandatory 415V LOTO Safety, ISO 45001 Shift Rest &amp; DPDP Act 2023).
            </span>
          </label>

          <div className="flex flex-wrap items-center justify-end gap-3 pt-1">
            <Link
              to="/login"
              className="rounded-xl border border-[#E2ECE9] bg-white px-4 py-2.5 text-xs font-bold text-[#526B66] hover:border-[#0D9488] hover:text-[#0F766E]"
            >
              Back to Sign In
            </Link>
            <button
              type="submit"
              className="cursor-pointer rounded-xl bg-[#D97706] px-6 py-3 text-sm font-bold text-white shadow-sm transition-opacity hover:opacity-95"
            >
              Verify Phone &amp; Activate Account →
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
