import { isValidIndianMobile, normalizeIndianMobile, UptimeEmblem } from '@uptime/shared';
import { useState, type FormEvent } from 'react';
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
  const [err, setErr] = useState<string | null>(null);

  function handleSubmit(e: FormEvent) {
    e.preventDefault();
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
      skills: [...selectedSector.skills],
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
    <div className="flex min-h-screen flex-col justify-center bg-[#F4F7F6] px-4 py-8 text-[#102020]">
      <div className="mx-auto w-full max-w-3xl space-y-5">
        <div className="flex items-center justify-between text-xs">
          <Link to="/" className="font-bold text-[#556868] transition-colors hover:text-[#0F4C4C]">
            ← Back to Home
          </Link>
          <Link to="/login" className="font-bold text-[#0F4C4C] hover:underline">
            Already registered? Sign In
          </Link>
        </div>

        <form onSubmit={handleSubmit} className="tech-card space-y-6 p-7 sm:p-9" noValidate>
          <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#E2EAE7] pb-5">
            <div className="flex items-center gap-3">
              <UptimeEmblem size="md" />
              <div>
                <p className="font-mono text-[10px] font-bold uppercase tracking-[0.14em] text-[#D96B27]">
                  New Specialist Registration
                </p>
                <h1 className="font-display text-xl font-bold text-[#102020] sm:text-2xl">
                  Join the UPTIME Field Network
                </h1>
                <p className="text-xs text-[#556868]">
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
              <label htmlFor="reg-name" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#556868]">
                Full Name *
              </label>
              <input
                id="reg-name"
                type="text"
                autoFocus
                value={fullName}
                onChange={(e) => setFullName(e.target.value)}
                placeholder="e.g. Mahesh Kumar"
                className="w-full rounded-xl border border-[#E2EAE7] bg-[#F4F7F6] px-3.5 py-2.5 text-sm font-semibold text-[#102020] outline-none focus:border-[#0F4C4C] focus:bg-white"
              />
            </div>

            <div>
              <label htmlFor="reg-phone" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#556868]">
                Mobile Number (OTP Login) *
              </label>
              <div className="flex items-center overflow-hidden rounded-xl border border-[#E2EAE7] bg-[#F4F7F6] focus-within:border-[#0F4C4C] focus-within:bg-white">
                <span className="border-r border-[#E2EAE7] px-3 py-2.5 font-mono text-xs font-bold text-[#0F4C4C]">
                  +91
                </span>
                <input
                  id="reg-phone"
                  type="tel"
                  inputMode="numeric"
                  value={phone}
                  onChange={(e) => setPhone(e.target.value.replace(/\D/g, '').slice(0, 10))}
                  placeholder="9845099111"
                  className="w-full bg-transparent px-3 py-2.5 font-mono text-sm font-semibold text-[#102020] outline-none"
                />
              </div>
            </div>

            <div>
              <label htmlFor="reg-cluster" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#556868]">
                Primary Industrial Cluster
              </label>
              <select
                id="reg-cluster"
                value={cluster}
                onChange={(e) => setCluster(e.target.value)}
                className="w-full rounded-xl border border-[#E2EAE7] bg-[#F4F7F6] px-3.5 py-2.5 text-sm font-semibold text-[#102020] outline-none focus:border-[#0F4C4C] focus:bg-white"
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
                <label htmlFor="reg-exp" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#556868]">
                  Experience (Yrs)
                </label>
                <input
                  id="reg-exp"
                  type="number"
                  min={0}
                  max={45}
                  value={experienceYears}
                  onChange={(e) => setExperienceYears(e.target.value)}
                  className="w-full rounded-xl border border-[#E2EAE7] bg-[#F4F7F6] px-3.5 py-2.5 font-mono text-sm font-semibold text-[#102020] outline-none focus:border-[#0F4C4C] focus:bg-white"
                />
              </div>
              <div>
                <label htmlFor="reg-radius" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#556868]">
                  Radius (km)
                </label>
                <input
                  id="reg-radius"
                  type="number"
                  min={5}
                  max={40}
                  value={serviceRadiusKm}
                  onChange={(e) => setServiceRadiusKm(e.target.value)}
                  className="w-full rounded-xl border border-[#E2EAE7] bg-[#F4F7F6] px-3.5 py-2.5 font-mono text-sm font-semibold text-[#102020] outline-none focus:border-[#0F4C4C] focus:bg-white"
                />
              </div>
            </div>

            <div className="sm:col-span-2">
              <label htmlFor="reg-upi" className="mb-1.5 block font-mono text-[11px] font-bold uppercase tracking-wider text-[#556868]">
                UPI ID for Instant 88% IMPS Payouts (Optional — Verified via ₹1 Penny-Drop)
              </label>
              <input
                id="reg-upi"
                type="text"
                value={upiId}
                onChange={(e) => setUpiId(e.target.value)}
                placeholder="e.g. mahesh.tech@okhdfcbank"
                className="w-full rounded-xl border border-[#E2EAE7] bg-[#F4F7F6] px-3.5 py-2.5 font-mono text-sm font-semibold text-[#102020] outline-none focus:border-[#0F4C4C] focus:bg-white"
              />
            </div>
          </div>

          {/* Sector Picker */}
          <div className="space-y-2">
            <span className="block font-mono text-[11px] font-bold uppercase tracking-wider text-[#556868]">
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
                      ? 'border-[#0F4C4C] bg-[#EBF3F2] text-[#0F4C4C]'
                      : 'border-[#E2EAE7] bg-white text-[#556868] hover:border-[#0F4C4C]/40'
                  }`}
                >
                  {opt.label}
                </button>
              ))}
            </div>
          </div>

          {/* Verification Track Picker */}
          <div className="space-y-2">
            <span className="block font-mono text-[11px] font-bold uppercase tracking-wider text-[#556868]">
              Skill Verification Track
            </span>
            <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2">
              <button
                type="button"
                onClick={() => setTrack('CERTIFIED')}
                className={`cursor-pointer rounded-2xl border-2 p-3.5 text-left transition-colors ${
                  track === 'CERTIFIED'
                    ? 'border-[#0F4C4C] bg-[#EBF3F2]'
                    : 'border-[#E2EAE7] bg-white hover:border-[#0F4C4C]/40'
                }`}
              >
                <p className="text-xs font-bold text-[#102020]">Track A — ITI / Diploma / OEM Certified</p>
                <p className="mt-1 text-[11px] text-[#556868]">
                  Upload NCVT / Diploma / CEA 415V permit for direct L2/L3 emergency dispatch eligibility.
                </p>
              </button>
              <button
                type="button"
                onClick={() => setTrack('USTAD')}
                className={`cursor-pointer rounded-2xl border-2 p-3.5 text-left transition-colors ${
                  track === 'USTAD'
                    ? 'border-[#0F4C4C] bg-[#EBF3F2]'
                    : 'border-[#E2EAE7] bg-white hover:border-[#0F4C4C]/40'
                }`}
              >
                <p className="text-xs font-bold text-[#102020]">Track B — Experienced Ustad (Hands-On)</p>
                <p className="mt-1 text-[11px] text-[#556868]">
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

          <div className="flex flex-wrap items-center justify-end gap-3 pt-1">
            <Link
              to="/login"
              className="rounded-xl border border-[#E2EAE7] bg-white px-4 py-2.5 text-xs font-bold text-[#556868] hover:border-[#0F4C4C] hover:text-[#0F4C4C]"
            >
              Back to Sign In
            </Link>
            <button
              type="submit"
              className="cursor-pointer rounded-xl bg-[#D96B27] px-6 py-3 text-sm font-bold text-white shadow-sm transition-opacity hover:opacity-95"
            >
              Verify Phone &amp; Activate Account →
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
