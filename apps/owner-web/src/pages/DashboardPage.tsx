import { formatDateTime, formatINR, getArrivalCode, jobsApi, StatusBadge, useAuth } from '@uptime/shared';
import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import { AtoZSearchWidget } from '../components/AtoZSearchWidget';
import { http } from '../lib/api';
import { useOwnerStore } from '../store/ownerStore';

export default function DashboardPage() {
  const { isDemo } = useAuth();
  const { activePlant, assets, localJobs, walletBalance, proPassActive } = useOwnerStore();

  const q = useQuery({
    queryKey: ['jobs'],
    queryFn: () => jobsApi.list(http),
    enabled: !isDemo,
    refetchInterval: 15000,
    retry: false,
  });

  const liveJobs = q.data ?? [];
  const activeLive = liveJobs.find((j) => !['COMPLETED', 'CANCELLED'].includes(j.status.toUpperCase()));
  const activeLocal = localJobs.find((j) => !['COMPLETED', 'CANCELLED'].includes(j.status.toUpperCase()));

  const machineAssets = assets.filter((a) => a.category === 'MACHINE');
  const vehicleAssets = assets.filter((a) => a.category === 'VEHICLE');
  const deviceAssets = assets.filter((a) => a.category === 'DEVICE');

  const avgHealth = (list: typeof assets) =>
    list.length === 0 ? 100 : Math.round((list.reduce((s, a) => s + a.healthScore, 0) / list.length) * 10) / 10;

  const warningAsset = assets.find((a) => a.status === 'WARNING' || a.status === 'IN_REPAIR');

  const activeTitle = activeLive
    ? activeLive.equipmentSummary
    : activeLocal
      ? activeLocal.equipmentSummary
      : 'All systems nominal — no active emergency breakdown';
  const activeJobNumber = activeLive ? activeLive.jobNumber : activeLocal?.jobNumber;
  const activeJobOtp = activeLive ? getArrivalCode(activeLive.id) : activeLocal?.arrivalOtp;
  const activeJobPath = activeLive ? `/jobs/${activeLive.id}` : activeLocal ? `/jobs/${activeLocal.id}` : '/report';

  const recentRows =
    liveJobs.length > 0
      ? liveJobs.slice(0, 4).map((j) => ({
          id: j.id,
          jobNumber: j.jobNumber,
          equipmentSummary: j.equipmentSummary ?? 'Equipment Repair',
          createdAt: j.createdAt,
          status: j.status,
          totalAmount: j.totalAmount,
        }))
      : localJobs.slice(0, 4).map((j) => ({
          id: j.id,
          jobNumber: j.jobNumber,
          equipmentSummary: j.equipmentSummary,
          createdAt: j.createdAt,
          status: j.status,
          totalAmount: j.totalAmount,
        }));

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-display font-black tracking-tight text-[#112A26]">Plant Operations Dashboard</h1>
          <p className="text-xs text-[#526B66] mt-0.5">
            {activePlant.name} • {activePlant.address}
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Link to="/ai-triage" className="px-4 py-2.5 rounded-xl border border-[#CCE5DF] bg-white hover:bg-[#F0FDFA] text-xs font-bold text-[#0F766E] flex items-center gap-1.5 transition-colors">
            <i className="fa-solid fa-brain text-[#0D9488]" aria-hidden="true"></i>
            <span>AI Fault Triage</span>
          </Link>
          <Link to="/report" className="px-4 py-2.5 rounded-xl bg-[#D97706] hover:bg-[#B45309] text-white text-xs font-bold shadow-sm flex items-center gap-1.5 transition-colors">
            <i className="fa-solid fa-bolt" aria-hidden="true"></i>
            <span>Report Breakdown</span>
          </Link>
        </div>
      </div>

      {/* Live A-to-Z Machine, Vehicle & Electronics Search Bar */}
      <AtoZSearchWidget compact />

      {/* Unified Light & Airy Quick Actions Strip */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3.5">
        <Link to="/report" className="group p-4 rounded-2xl bg-white border border-[#E2ECE9] hover:border-[#F59E0B] hover:shadow-md space-y-2 transition-all">
          <div className="flex items-center justify-between">
            <span className="text-[10px] font-mono uppercase tracking-wider text-[#B45309] font-bold">Emergency SOS</span>
            <span className="w-8 h-8 rounded-xl bg-[#FEF3C7] text-[#D97706] flex items-center justify-center text-xs">
              <i className="fa-solid fa-bolt" aria-hidden="true"></i>
            </span>
          </div>
          <div className="text-sm font-display font-extrabold text-[#112A26]">Book Technician</div>
          <div className="text-[11px] text-[#526B66]">15-min guaranteed arrival SLA</div>
        </Link>

        <Link to="/digital-twin" className="group p-4 rounded-2xl bg-white border border-[#E2ECE9] hover:border-[#0D9488] hover:shadow-md space-y-2 transition-all">
          <div className="flex items-center justify-between">
            <span className="text-[10px] font-mono uppercase tracking-wider text-[#0F766E] font-bold">Predictive AI</span>
            <span className="w-8 h-8 rounded-xl bg-[#CCFBF1] text-[#0D9488] flex items-center justify-center text-xs">
              <i className="fa-solid fa-wave-square" aria-hidden="true"></i>
            </span>
          </div>
          <div className="text-sm font-display font-extrabold text-[#112A26]">Digital Twin FFT</div>
          <div className="text-[11px] text-[#526B66]">Acoustic vibration monitor</div>
        </Link>

        <Link to="/marketplace" className="group p-4 rounded-2xl bg-white border border-[#E2ECE9] hover:border-[#0D9488] hover:shadow-md space-y-2 transition-all">
          <div className="flex items-center justify-between">
            <span className="text-[10px] font-mono uppercase tracking-wider text-[#526B66] font-bold">OEM Spares</span>
            <span className="w-8 h-8 rounded-xl bg-[#F0FDFA] text-[#0F766E] flex items-center justify-center text-xs">
              <i className="fa-solid fa-boxes-stacked" aria-hidden="true"></i>
            </span>
          </div>
          <div className="text-sm font-display font-extrabold text-[#112A26]">Order Spare Parts</div>
          <div className="text-[11px] text-[#526B66]">60-min depot delivery</div>
        </Link>

        <Link to="/wallet" className="group p-4 rounded-2xl bg-white border border-[#E2ECE9] hover:border-[#0D9488] hover:shadow-md space-y-2 transition-all">
          <div className="flex items-center justify-between">
            <span className="text-[10px] font-mono uppercase tracking-wider text-[#526B66] font-bold">Corporate Wallet</span>
            <span className="w-8 h-8 rounded-xl bg-[#ECFDF5] text-[#059669] flex items-center justify-center text-xs">
              <i className="fa-solid fa-wallet" aria-hidden="true"></i>
            </span>
          </div>
          <div className="text-sm font-display font-extrabold text-[#112A26]">{formatINR(walletBalance)}</div>
          <div className="text-[11px] text-[#0D9488] font-bold">{proPassActive ? 'Pro Pass Active' : 'Pay-per-repair'}</div>
        </Link>
      </div>

      {/* Light & Airy Active Dispatch Centerpiece Card (Zero Black!) */}
      <section className="p-6 rounded-3xl bg-white border border-[#99F6E4] shadow-md shadow-teal-900/5 space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#E2ECE9] pb-4">
          <div className="flex items-center gap-3">
            <span className={`w-3 h-3 rounded-full shrink-0 ${activeJobNumber ? 'bg-[#0D9488] pulse-live' : 'bg-[#CBD5E1]'}`} aria-hidden="true"></span>
            <div>
              <div className="text-[11px] font-mono text-[#0D9488] font-bold tracking-wider">
                {activeJobNumber ? `ACTIVE DISPATCH • ${activeJobNumber}` : 'DISPATCH STANDBY'}
              </div>
              <div className="text-base sm:text-lg font-display font-extrabold text-[#112A26]">{activeTitle}</div>
            </div>
          </div>
          {activeJobOtp && (
            <div className="px-4 py-2 rounded-2xl bg-[#FFFBEB] border border-[#FDE68A] font-mono text-xs flex items-center gap-2.5">
              <span className="text-[#92400E] font-semibold">ARRIVAL OTP:</span>
              <span className="text-xl font-black text-[#B45309] tracking-widest">{activeJobOtp}</span>
            </div>
          )}
        </div>

        {activeJobNumber && (
          <div className="grid grid-cols-2 sm:grid-cols-5 gap-2 text-center text-[11px] font-mono">
            <div className="p-2.5 rounded-xl bg-[#F0FDFA] text-[#0F766E] border border-[#99F6E4] font-semibold">✓ AI Triage</div>
            <div className="p-2.5 rounded-xl bg-[#F0FDFA] text-[#0F766E] border border-[#99F6E4] font-semibold">✓ Matched</div>
            <div className="p-2.5 rounded-xl bg-[#0D9488] text-white border border-[#0D9488] font-bold shadow-xs">
              ● En-Route ({activeLocal?.etaMinutes ?? 8}m)
            </div>
            <div className="p-2.5 rounded-xl bg-[#F7FAF9] text-[#7A948E] border border-[#E2ECE9]">4. In-Repair</div>
            <div className="p-2.5 rounded-xl bg-[#F7FAF9] text-[#7A948E] border border-[#E2ECE9]">5. Handover</div>
          </div>
        )}

        <div className="flex flex-wrap items-center justify-between gap-3 text-xs pt-1">
          <div className="text-[#526B66]">
            {activeJobNumber
              ? `Assigned Specialist: ${activeLocal?.technicianName ?? 'Verified L2 Specialist'} • 500m Geofence Active`
              : 'Need urgent assistance? Dispatch a verified engineer in under 15 minutes.'}
          </div>
          <Link
            to={activeJobPath}
            className="px-4 py-2.5 rounded-xl bg-[#0D9488] hover:bg-[#0F766E] text-white font-bold text-xs flex items-center gap-2 transition-colors shadow-xs"
          >
            <i className="fa-solid fa-map-location-dot" aria-hidden="true"></i>
            <span>{activeJobNumber ? 'Track Live Arrival' : 'Report Breakdown'}</span>
          </Link>
        </div>
      </section>

      {/* Asset Health Summary */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <Link to="/assets?tab=MACHINE" className="p-5 rounded-2xl bg-white border border-[#E2ECE9] hover:border-[#0D9488] hover:shadow-sm space-y-1.5 transition-all">
          <div className="flex justify-between text-[11px] text-[#526B66] font-mono">
            <span>INDUSTRIAL MACHINES</span>
            <span className="text-[#0F766E] font-bold">{machineAssets.length} UNITS</span>
          </div>
          <div className="text-3xl font-display font-black tracking-tight text-[#112A26]">{avgHealth(machineAssets)}%</div>
          <div className="text-xs text-[#526B66]">
            {machineAssets.filter((a) => a.status === 'NOMINAL').length} Nominal • {machineAssets.filter((a) => a.status !== 'NOMINAL').length} Needs Attention
          </div>
        </Link>

        <Link to="/assets?tab=VEHICLE" className="p-5 rounded-2xl bg-white border border-[#E2ECE9] hover:border-[#0D9488] hover:shadow-sm space-y-1.5 transition-all">
          <div className="flex justify-between text-[11px] text-[#526B66] font-mono">
            <span>COMMERCIAL FLEETS</span>
            <span className="text-[#0F766E] font-bold">{vehicleAssets.length} VEHICLES</span>
          </div>
          <div className="text-3xl font-display font-black tracking-tight text-[#112A26]">{avgHealth(vehicleAssets)}%</div>
          <div className="text-xs text-[#0D9488] font-semibold">OBD-II Telemetry Synchronized</div>
        </Link>

        <Link to="/assets?tab=DEVICE" className="p-5 rounded-2xl bg-white border border-[#E2ECE9] hover:border-[#0D9488] hover:shadow-sm space-y-1.5 transition-all">
          <div className="flex justify-between text-[11px] text-[#526B66] font-mono">
            <span>POWER &amp; CLEANROOM</span>
            <span className="text-[#0F766E] font-bold">{deviceAssets.length} UNITS</span>
          </div>
          <div className="text-3xl font-display font-black tracking-tight text-[#112A26]">{avgHealth(deviceAssets)}%</div>
          <div className="text-xs text-[#0D9488] font-semibold">415V UPS &amp; Power Healthy</div>
        </Link>
      </div>

      {/* Predictive Warning Alert */}
      {warningAsset && (
        <div className="p-5 rounded-2xl bg-[#FFFBEB] border border-[#FDE68A] flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3.5">
            <div className="w-10 h-10 rounded-xl bg-[#D97706] text-white flex items-center justify-center text-base shrink-0 shadow-xs" aria-hidden="true">
              <i className="fa-solid fa-wave-square"></i>
            </div>
            <div>
              <div className="font-mono text-[10px] font-bold uppercase tracking-wider text-[#B45309]">Predictive Acoustic Advisory</div>
              <div className="text-sm font-display font-bold text-[#112A26]">
                {warningAsset.name} — {warningAsset.acousticDb ?? 78} dB vibration drift (Est. RUL: {warningAsset.rulHours ?? 24} hrs)
              </div>
            </div>
          </div>
          <Link to="/digital-twin" className="px-4 py-2 rounded-xl bg-[#0D9488] hover:bg-[#0F766E] text-white text-xs font-bold transition-colors">
            Inspect Digital Twin →
          </Link>
        </div>
      )}

      {/* Recent Jobs */}
      <section className="rounded-2xl bg-white border border-[#E2ECE9] p-5 space-y-3">
        <div className="flex items-center justify-between">
          <h2 className="text-sm font-display font-bold text-[#112A26]">Recent Repair Dispatches</h2>
          <Link to="/jobs" className="text-xs font-bold text-zinc-950 hover:underline">
            View All Jobs →
          </Link>
        </div>
        <div className="divide-y divide-slate-100">
          {recentRows.map((j) => (
            <Link key={j.id} to={`/jobs/${j.id}`} className="py-3 px-2 rounded-xl hover:bg-slate-50 flex flex-wrap items-center justify-between gap-2 transition-colors">
              <div>
                <div className="text-xs font-bold text-slate-900">
                  {j.jobNumber} • {j.equipmentSummary}
                </div>
                <div className="text-[11px] font-mono text-slate-500">{formatDateTime(j.createdAt)}</div>
              </div>
              <div className="flex items-center gap-3">
                <StatusBadge status={j.status} />
                <span className="font-mono text-xs font-bold text-slate-800">{j.totalAmount > 0 ? formatINR(j.totalAmount) : 'Pending'}</span>
              </div>
            </Link>
          ))}
        </div>
      </section>
    </div>
  );
}
