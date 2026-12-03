import {
  ATOZ_SPECIALTIES,
  formatINR,
  matchTechniciansForSpecialty,
  searchAtoZSpecialties,
  useAuth,
  type AtoZSpecialty,
  type CatalogSector,
  type DemoTechnician,
} from '@uptime/shared';
import { useEffect, useMemo, useRef, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';

const SECTOR_STYLE: Record<CatalogSector, { label: string; badge: string; icon: string }> = {
  INDUSTRIAL: {
    label: 'Industries',
    badge: 'bg-purple-50 text-purple-700 border-purple-200',
    icon: 'fa-industry',
  },
  AUTOMOBILE: {
    label: 'Automobile',
    badge: 'bg-rose-50 text-rose-700 border-rose-200',
    icon: 'fa-car-side',
  },
  ELECTRONICS: {
    label: 'Electronics',
    badge: 'bg-cyan-50 text-cyan-700 border-cyan-200',
    icon: 'fa-microchip',
  },
};

export function AtoZSearchWidget({
  compact = false,
  initialSector = 'ALL',
}: {
  compact?: boolean;
  initialSector?: CatalogSector | 'ALL';
}) {
  const { status } = useAuth();
  const navigate = useNavigate();
  const signedIn = status === 'authenticated';

  const [query, setQuery] = useState('');
  const [sector, setSector] = useState<CatalogSector | 'ALL'>(initialSector);
  const [open, setOpen] = useState(false);
  const [selected, setSelected] = useState<AtoZSpecialty | null>(null);
  const boxRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    function handleOutside(e: MouseEvent) {
      if (boxRef.current && !boxRef.current.contains(e.target as Node)) {
        setOpen(false);
      }
    }
    document.addEventListener('mousedown', handleOutside);
    return () => document.removeEventListener('mousedown', handleOutside);
  }, []);

  const results = useMemo(() => searchAtoZSpecialties(query, sector, 10), [query, sector]);
  const matchedTechs = useMemo(() => (selected ? matchTechniciansForSpecialty(selected, 3) : []), [selected]);

  function bookMatchedTech(item: AtoZSpecialty, tech: DemoTechnician) {
    const industry = item.sector === 'AUTOMOBILE' ? 'AUTOMOTIVE' : item.sector;
    const draft = {
      industry,
      equipment: item.title,
      description: `Need ${item.title} (${item.fixes}) — Preferred specialist: ${tech.fullName} (${tech.cluster})`,
      selectedTechnicianName: tech.fullName,
      selectedTechnicianTitle: tech.tradeTitle,
      selectedTechnicianCluster: tech.cluster,
      selectedTechnicianEta: `${tech.etaMinutes} mins`,
      selectedTechnicianDistance: `${tech.distanceKm} km`,
      selectedTechnicianTier: `L${tech.verificationLevel} Verified`,
    };
    if (signedIn) {
      navigate('/report', { state: { draft } });
    } else {
      navigate('/login', {
        state: {
          from: '/report',
          reason: `Sign in with your mobile number to book ${tech.fullName} for ${item.title}.`,
          draft,
        },
      });
    }
  }

  return (
    <div ref={boxRef} className="space-y-3">
      <div className={`rounded-2xl bg-white border border-[#99F6E4] shadow-sm ${compact ? 'p-3' : 'p-4'} space-y-3`}>
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex flex-wrap gap-1.5">
            {(['ALL', 'INDUSTRIAL', 'AUTOMOBILE', 'ELECTRONICS'] as const).map((s) => (
              <button
                key={s}
                type="button"
                onClick={() => setSector(s)}
                className={`px-2.5 py-1 rounded-lg text-[11px] font-bold transition-colors cursor-pointer ${
                  sector === s
                    ? 'bg-[#0D9488] text-white'
                    : 'bg-[#F0FDFA] text-[#0F766E] hover:bg-[#CCFBF1]'
                }`}
              >
                {s === 'ALL'
                  ? `All A–Z (${ATOZ_SPECIALTIES.length})`
                  : `${SECTOR_STYLE[s].label} (${ATOZ_SPECIALTIES.filter((x) => x.sector === s).length})`}
              </button>
            ))}
          </div>
          <Link to="/catalog" className="text-[11px] font-bold text-[#0F766E] hover:underline">
            Browse Full A–Z Directory →
          </Link>
        </div>

        <div className="relative">
          <i className="fa-solid fa-magnifying-glass absolute left-3.5 top-1/2 -translate-y-1/2 text-[#0D9488] text-sm" aria-hidden="true"></i>
          <input
            type="text"
            value={query}
            onFocus={() => setOpen(true)}
            onChange={(e) => {
              setQuery(e.target.value);
              setOpen(true);
            }}
            placeholder="Search any machine, vehicle, or appliance A–Z (e.g. CNC, Boiler, EV Battery, Tractor, Split AC, Laptop)..."
            aria-label="Search A to Z machines, vehicles, and electronics"
            className="w-full pl-10 pr-24 py-3 rounded-xl bg-[#F7FAF9] border border-[#CCE5DF] focus:bg-white focus:border-[#0D9488] outline-none text-xs sm:text-sm font-medium text-[#112A26]"
          />
          {query && (
            <button
              type="button"
              onClick={() => {
                setQuery('');
                setSelected(null);
              }}
              className="absolute right-3 top-1/2 -translate-y-1/2 px-2 py-1 rounded-lg bg-slate-200 hover:bg-slate-300 text-[10px] font-bold text-slate-700 cursor-pointer"
            >
              Clear
            </button>
          )}

          {open && (
            <div className="absolute left-0 right-0 top-full mt-2 z-50 rounded-2xl bg-white border border-[#99F6E4] shadow-xl max-h-80 overflow-y-auto divide-y divide-slate-100">
              {results.length === 0 ? (
                <div className="p-4 text-xs text-slate-500">
                  No direct match for &ldquo;{query}&rdquo;. Try CNC, Boiler, Forklift, EV, Bike, AC, Fridge, Laptop, or Solar.
                </div>
              ) : (
                results.map((item) => {
                  const st = SECTOR_STYLE[item.sector];
                  return (
                    <button
                      key={item.id}
                      type="button"
                      onClick={() => {
                        setSelected(item);
                        setQuery(item.title);
                        setOpen(false);
                      }}
                      className="w-full px-4 py-3 text-left hover:bg-[#F0FDFA] transition-colors flex items-center justify-between gap-3 cursor-pointer"
                    >
                      <div className="min-w-0">
                        <div className="flex items-center gap-2 flex-wrap">
                          <span className="w-5 h-5 rounded-md bg-[#0D9488] text-white font-mono text-[10px] font-black inline-flex items-center justify-center shrink-0">
                            {item.letter}
                          </span>
                          <span className="text-xs sm:text-sm font-bold text-[#112A26] truncate">{item.title}</span>
                          <span className={`px-2 py-0.5 rounded-md border text-[10px] font-bold ${st.badge}`}>{st.label}</span>
                        </div>
                        <p className="text-[11px] text-[#526B66] truncate mt-0.5">{item.fixes}</p>
                      </div>
                      <div className="text-right shrink-0">
                        <div className="font-mono text-xs font-black text-[#0F766E]">{formatINR(item.baseRateInr)}</div>
                        <div className="text-[10px] text-emerald-700 font-semibold">{item.nearbyCount} techs</div>
                      </div>
                    </button>
                  );
                })
              )}
            </div>
          )}
        </div>
      </div>

      {/* Instant Matched Technicians Card for the Selected Machine / Vehicle / Appliance */}
      {selected && (
        <div className="rounded-2xl bg-white border-2 border-[#0D9488] p-4 sm:p-5 shadow-md space-y-4">
          <div className="flex flex-wrap items-start justify-between gap-2 border-b border-slate-100 pb-3">
            <div>
              <div className="flex items-center gap-2 flex-wrap">
                <span className={`px-2 py-0.5 rounded-md border text-[10px] font-bold ${SECTOR_STYLE[selected.sector].badge}`}>
                  {SECTOR_STYLE[selected.sector].label} • {selected.letter}
                </span>
                <span className="font-mono text-[10px] font-bold text-[#0F766E]">
                  {matchedTechs.length} SAMPLE DIRECTORY SPECIALISTS • LIVE ROSTER ON DISPATCH
                </span>
              </div>
              <h3 className="text-base font-display font-black text-[#112A26] mt-1">{selected.title}</h3>
              <p className="text-xs text-[#526B66] mt-0.5">{selected.fixes}</p>
            </div>
            <button
              type="button"
              onClick={() => setSelected(null)}
              className="text-xs font-bold text-slate-400 hover:text-slate-700 cursor-pointer"
            >
              ✕ Close
            </button>
          </div>

          {matchedTechs.length === 0 ? (
            <div className="rounded-xl border border-dashed border-amber-300 bg-amber-50/70 p-4 text-xs text-amber-900 space-y-2">
              <div className="font-bold">Mandatory credential required: {selected.certification}</div>
              <p className="text-[11px] text-amber-800">
                No sample directory profile currently holds {selected.certification}. Submit a fault request to assign a licensed specialist via live compliance dispatch.
              </p>
            </div>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
              {matchedTechs.map((tech) => (
                <div key={tech.id} className="rounded-xl bg-[#F7FAF9] border border-[#DCEAE6] p-3.5 flex flex-col justify-between gap-3">
                  <div className="space-y-1.5">
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-xs font-extrabold text-[#112A26]">{tech.fullName}</span>
                      <div className="flex items-center gap-1">
                        <span className="px-1.5 py-0.5 rounded bg-amber-50 text-amber-800 border border-amber-200 font-mono text-[9px] font-bold">
                          {tech.matchScore}% • {tech.weightProfile}
                        </span>
                        <span className="px-1.5 py-0.5 rounded bg-[#CCFBF1] text-[#0F766E] font-mono text-[10px] font-bold">
                          L{tech.verificationLevel}
                        </span>
                      </div>
                    </div>
                    <p className="text-[11px] text-[#526B66] leading-snug">{tech.tradeTitle}</p>
                    <div className="text-[11px] font-semibold text-amber-700">
                      ★ {tech.rating} ({tech.jobsCompleted} jobs) • {tech.distanceKm} km • {tech.etaMinutes} min ETA
                    </div>
                    <div className="text-[10px] text-slate-500">{tech.cluster}</div>
                  </div>
                  <div className="flex items-center justify-between pt-2 border-t border-slate-200/70">
                    <div>
                      <div className="font-mono text-xs font-black text-[#112A26]">{formatINR(tech.baseRateInr)}</div>
                      <div className="text-[9px] text-slate-400">base visit</div>
                    </div>
                    <button
                      type="button"
                      onClick={() => bookMatchedTech(selected, tech)}
                      className="px-3 py-1.5 rounded-lg bg-[#0D9488] hover:bg-[#0F766E] text-white text-[11px] font-bold cursor-pointer"
                    >
                      Book Tech →
                    </button>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      )}
    </div>
  );
}
