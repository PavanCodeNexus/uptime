import { formatDateTime, formatINR, getArrivalCode, jobsApi, StatusBadge, useAuth } from '@uptime/shared';
import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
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
          <h1 className="text-2xl font-display font-black tracking-tight text-[#0F3B2E]">Plant Operations Dashboard</h1>
          <p className="text-xs text-[#4E6B60] mt-0.5">
            {activePlant.name} • {activePlant.address}
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Link to="/ai-triage" className="px-4 py-2.5 rounded-xl border border-[#EBD5BC] bg-white hover:bg-[#F9EAD7] text-xs font-bold text-[#0F3B2E] flex items-center gap-1.5 transition-colors">
            <i className="fa-solid fa-brain text-[#0F3B2E]" aria-hidden="true"></i>
            <span>AI Fault Triage</span>
          </Link>
          <Link to="/report" className="px-4 py-2.5 rounded-xl bg-[#E10600] hover:bg-[#BD0500] text-white text-xs font-bold shadow-sm flex items-center gap-1.5 transition-colors">
            <i className="fa-solid fa-bolt" aria-hidden="true"></i>
            <span>Report Breakdown</span>
          </Link>
        </div>
      </div>

      {/* Quick Actions Strip */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
        <Link to="/report" className="p-4 rounded-2xl bg-[#E10600] hover:bg-[#BD0500] text-white space-y-1 shadow-sm transition-colors">
          <div className="text-[11px] font-mono uppercase text-[#FFE0DE] font-bold">
            <i className="fa-solid fa-bolt mr-1" aria-hidden="true"></i>Emergency SOS
          </div>
          <div className="text-sm font-display font-extrabold">Book Technician</div>
          <div className="text-[11px] text-[#FFE0DE]">15-min arrival SLA</div>
        </Link>

        <Link to="/digital-twin" className="p-4 rounded-2xl bg-[#0F3B2E] hover:bg-[#0A2A21] text-white space-y-1 shadow-sm transition-colors">
          <div className="text-[11px] font-mono uppercase text-[#BFE23A] font-bold">
            <i className="fa-solid fa-wave-square mr-1" aria-hidden="true"></i>Predictive AI
          </div>
          <div className="text-sm font-display font-extrabold">Digital Twin FFT</div>
          <div className="text-[11px] text-[#CBE2D8]">Acoustic vibration monitor</div>
        </Link>

        <Link to="/marketplace" className="p-4 rounded-2xl bg-white border border-[#EBD5BC] hover:border-[#0F3B2E] hover:bg-[#F9EAD7]/50 space-y-1 transition-colors">
          <div className="text-[11px] font-mono uppercase text-[#5E7A6E] font-bold">
            <i className="fa-solid fa-boxes-stacked mr-1" aria-hidden="true"></i>OEM Spares
          </div>
          <div className="text-sm font-display font-extrabold text-[#0F3B2E]">Order Spare Parts</div>
          <div className="text-[11px] text-[#4E6B60]">60-min depot delivery</div>
        </Link>

        <Link to="/wallet" className="p-4 rounded-2xl bg-[#F9EAD7] border border-[#E6CBA8] hover:border-[#0F3B2E] space-y-1 transition-colors">
          <div className="text-[11px] font-mono uppercase text-[#5E7A6E] font-bold">
            <i className="fa-solid fa-wallet mr-1" aria-hidden="true"></i>Corporate Wallet
          </div>
          <div className="text-sm font-display font-extrabold text-[#0F3B2E]">{formatINR(walletBalance)}</div>
          <div className="text-[11px] text-[#0F3B2E] font-bold">{proPassActive ? 'Pro Pass Active' : 'Pay-per-repair'}</div>
        </Link>
      </div>

      {/* Active Dispatch Card */}
      <section className="p-6 rounded-3xl bg-[#0F3B2E] text-white border border-[#1E5D4A] shadow-lg space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#1E5D4A] pb-4">
          <div className="flex items-center gap-3">
            <span className={`w-3 h-3 rounded-full shrink-0 ${activeJobNumber ? 'bg-[#BFE23A] pulse-live' : 'bg-[#6F9687]'}`} aria-hidden="true"></span>
            <div>
              <div className="text-xs font-mono text-[#BFE23A] font-bold">
                {activeJobNumber ? `ACTIVE DISPATCH • ${activeJobNumber}` : 'DISPATCH STANDBY'}
              </div>
              <div className="text-base sm:text-lg font-display font-extrabold text-white">{activeTitle}</div>
            </div>
          </div>
          {activeJobOtp && (
            <div className="px-4 py-2 rounded-2xl bg-[#0A2A21] border border-[#246A55] font-mono text-xs flex items-center gap-2.5">
              <span className="text-[#A8C9BA]">ARRIVAL OTP:</span>
              <span className="text-xl font-black text-[#BFE23A] tracking-widest">{activeJobOtp}</span>
            </div>
          )}
        </div>

        {activeJobNumber && (
          <div className="grid grid-cols-2 sm:grid-cols-5 gap-2 text-center text-[11px] font-mono">
            <div className="p-2.5 rounded-xl bg-[#BFE23A]/15 text-[#BFE23A] border border-[#BFE23A]/35">✓ AI Triage</div>
            <div className="p-2.5 rounded-xl bg-[#BFE23A]/15 text-[#BFE23A] border border-[#BFE23A]/35">✓ Matched</div>
            <div className="p-2.5 rounded-xl bg-[#BFE23A] text-[#0F3B2E] border border-[#BFE23A] font-extrabold">
              ● En-Route ({activeLocal?.etaMinutes ?? 8}m)
            </div>
            <div className="p-2.5 rounded-xl bg-[#164D3C] text-[#9BC0B0]">4. In-Repair</div>
            <div className="p-2.5 rounded-xl bg-[#164D3C] text-[#9BC0B0]">5. Handover</div>
          </div>
        )}

        <div className="flex flex-wrap items-center justify-between gap-3 text-xs pt-1">
          <div className="text-[#D6E8DF]">
            {activeJobNumber
              ? `Assigned Specialist: ${activeLocal?.technicianName ?? 'Verified L2 Specialist'} • 500m Geofence Active`
              : 'Need urgent assistance? Dispatch a verified engineer in under 15 minutes.'}
          </div>
          <Link
            to={activeJobPath}
            className="px-4 py-2.5 rounded-xl bg-[#BFE23A] hover:bg-[#AED12C] text-[#0F3B2E] font-extrabold text-xs flex items-center gap-2 transition-colors shadow-sm"
          >
            <i className="fa-solid fa-map-location-dot" aria-hidden="true"></i>
            <span>{activeJobNumber ? 'Track Live Arrival' : 'Report Breakdown'}</span>
          </Link>
        </div>
      </section>

      {/* Asset Health Summary */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <Link to="/assets?tab=MACHINE" className="p-5 rounded-2xl bg-white border border-[#EBD5BC] hover:border-[#0F3B2E] space-y-1.5 transition-colors">
          <div className="flex justify-between text-xs text-[#5E7A6E] font-mono">
            <span>INDUSTRIAL MACHINES</span>
            <span className="text-[#E10600] font-bold">{machineAssets.length} UNITS</span>
          </div>
          <div className="text-3xl font-display font-black text-[#0F3B2E]">{avgHealth(machineAssets)}%</div>
          <div className="text-xs text-[#4E6B60]">
            {machineAssets.filter((a) => a.status === 'NOMINAL').length} Nominal • {machineAssets.filter((a) => a.status !== 'NOMINAL').length} Needs Attention
          </div>
        </Link>

        <Link to="/assets?tab=VEHICLE" className="p-5 rounded-2xl bg-white border border-[#EBD5BC] hover:border-[#0F3B2E] space-y-1.5 transition-colors">
          <div className="flex justify-between text-xs text-[#5E7A6E] font-mono">
            <span>COMMERCIAL FLEETS</span>
            <span className="text-[#0F3B2E] font-bold">{vehicleAssets.length} VEHICLES</span>
          </div>
          <div className="text-3xl font-display font-black text-[#0F3B2E]">{avgHealth(vehicleAssets)}%</div>
          <div className="text-xs text-[#0F3B2E] font-semibold">OBD-II Telemetry Synchronized</div>
        </Link>

        <Link to="/assets?tab=DEVICE" className="p-5 rounded-2xl bg-white border border-[#EBD5BC] hover:border-[#0F3B2E] space-y-1.5 transition-colors">
          <div className="flex justify-between text-xs text-[#5E7A6E] font-mono">
            <span>POWER &amp; CLEANROOM</span>
            <span className="text-[#0F3B2E] font-bold">{deviceAssets.length} UNITS</span>
          </div>
          <div className="text-3xl font-display font-black text-[#0F3B2E]">{avgHealth(deviceAssets)}%</div>
          <div className="text-xs text-[#0F3B2E] font-semibold">415V UPS &amp; Power Healthy</div>
        </Link>
      </div>

      {/* Predictive Warning Alert */}
      {warningAsset && (
        <div className="p-5 rounded-2xl bg-[#F9EAD7] border border-[#E4C29B] flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3.5">
            <div className="w-10 h-10 rounded-xl bg-[#E10600] text-white flex items-center justify-center text-base shrink-0" aria-hidden="true">
              <i className="fa-solid fa-wave-square"></i>
            </div>
            <div>
              <div className="font-mono text-[10px] font-bold uppercase text-[#E10600]">Predictive Acoustic Advisory</div>
              <div className="text-sm font-display font-extrabold text-[#0F3B2E]">
                {warningAsset.name} — {warningAsset.acousticDb ?? 78} dB vibration drift (Est. RUL: {warningAsset.rulHours ?? 24} hrs)
              </div>
            </div>
          </div>
          <Link to="/digital-twin" className="px-4 py-2 rounded-xl bg-[#0F3B2E] hover:bg-[#0A2A21] text-[#BFE23A] text-xs font-bold transition-colors">
            Inspect Digital Twin →
          </Link>
        </div>
      )}

      {/* Recent Jobs */}
      <section className="rounded-2xl bg-white border border-[#EBD5BC] p-5 space-y-3">
        <div className="flex items-center justify-between">
          <h2 className="text-sm font-display font-black text-[#0F3B2E]">Recent Repair Dispatches</h2>
          <Link to="/jobs" className="text-xs font-bold text-[#0F3B2E] hover:underline">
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
