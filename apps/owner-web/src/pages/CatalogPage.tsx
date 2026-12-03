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
import { useMemo, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';

const LETTERS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');

const SECTOR_META: Record<CatalogSector, { label: string; chip: string; icon: string }> = {
  INDUSTRIAL: { label: 'Industries', chip: 'bg-purple-50 text-purple-700 border-purple-200', icon: 'fa-industry' },
  AUTOMOBILE: { label: 'Automobile', chip: 'bg-rose-50 text-rose-700 border-rose-200', icon: 'fa-car-side' },
  ELECTRONICS: { label: 'Electronics', chip: 'bg-cyan-50 text-cyan-700 border-cyan-200', icon: 'fa-microchip' },
};

export default function CatalogPage() {
  const { status } = useAuth();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const signedIn = status === 'authenticated';

  const initialQuery = searchParams.get('q') ?? '';
  const initialSectorParam = (searchParams.get('sector') ?? 'ALL').toUpperCase();
  const initialSector: CatalogSector | 'ALL' =
    initialSectorParam === 'INDUSTRIAL' || initialSectorParam === 'AUTOMOBILE' || initialSectorParam === 'ELECTRONICS'
      ? initialSectorParam
      : 'ALL';

  const [query, setQuery] = useState(initialQuery);
  const [sector, setSector] = useState<CatalogSector | 'ALL'>(initialSector);
  const [letter, setLetter] = useState<string>('ALL');
  const [selected, setSelected] = useState<AtoZSpecialty>(() => ATOZ_SPECIALTIES[0]);

  const filtered = useMemo(() => {
    const base = query.trim()
      ? searchAtoZSpecialties(query, sector, 250)
      : sector === 'ALL'
        ? ATOZ_SPECIALTIES
        : ATOZ_SPECIALTIES.filter((x) => x.sector === sector);
    return letter === 'ALL' ? base : base.filter((x) => x.letter === letter);
  }, [query, sector, letter]);

  const matchedTechs = useMemo(() => matchTechniciansForSpecialty(selected, 4), [selected]);

  function bookTechnician(item: AtoZSpecialty, tech: DemoTechnician) {
    const industry = item.sector === 'AUTOMOBILE' ? 'AUTOMOTIVE' : item.sector;
    const draft = {
      industry,
      equipment: item.title,
      description: `${item.title} — ${item.fixes}. Preferred verified specialist: ${tech.fullName} (${tech.cluster})`,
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
          reason: `Sign in to book ${tech.fullName} for ${item.title} with 100% Razorpay Escrow protection.`,
          draft,
        },
      });
    }
  }

  return (
    <div className="space-y-6">
      <div className="rounded-3xl bg-gradient-to-br from-[#F0FDFA] via-white to-[#FFFBEB] border border-[#99F6E4] p-6 sm:p-7 space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <span className="px-2.5 py-1 rounded-full bg-white border border-[#99F6E4] font-mono text-[10px] font-bold text-[#0F766E]">
              COMPLETE A–Z DIRECTORY • {ATOZ_SPECIALTIES.length} SPECIALTIES
            </span>
            <h1 className="text-2xl sm:text-3xl font-display font-black text-[#112A26] mt-2">
              A to Z Machines, Vehicles &amp; Electronics Technician Finder
            </h1>
            <p className="text-xs sm:text-sm text-[#4B635E] mt-1">
              Type any industrial machine, vehicle, or electronic appliance — click a result to immediately view matched verified Bengaluru engineers and book.
            </p>
          </div>
        </div>

        {/* Search Input + Sector Filter */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-3">
          <div className="lg:col-span-7 relative">
            <i className="fa-solid fa-magnifying-glass absolute left-4 top-1/2 -translate-y-1/2 text-[#0D9488]" aria-hidden="true"></i>
            <input
              type="text"
              value={query}
              onChange={(e) => {
                setQuery(e.target.value);
                setLetter('ALL');
              }}
              placeholder="Search CNC, Boiler, Hydraulic Press, Tractor, EV Battery, Royal Enfield, Split AC, Washing Machine, Laptop, Solar..."
              className="w-full pl-11 pr-4 py-3 rounded-xl bg-white border border-[#CCE5DF] focus:border-[#0D9488] outline-none text-sm font-medium text-[#112A26]"
            />
          </div>
          <div className="lg:col-span-5 flex flex-wrap items-center gap-2">
            {(['ALL', 'INDUSTRIAL', 'AUTOMOBILE', 'ELECTRONICS'] as const).map((s) => (
              <button
                key={s}
                type="button"
                onClick={() => setSector(s)}
                className={`px-3.5 py-2.5 rounded-xl text-xs font-bold border transition-colors cursor-pointer ${
                  sector === s
                    ? 'bg-[#0D9488] text-white border-[#0D9488]'
                    : 'bg-white text-[#4B635E] border-[#DCEAE6] hover:bg-[#F0FDFA]'
                }`}
              >
                {s === 'ALL' ? `All (${ATOZ_SPECIALTIES.length})` : SECTOR_META[s].label}
              </button>
            ))}
          </div>
        </div>

        {/* A to Z Alphabet Filter Strip */}
        <div className="flex flex-wrap gap-1 pt-1">
          <button
            type="button"
            onClick={() => setLetter('ALL')}
            className={`px-2.5 py-1 rounded-lg font-mono text-[11px] font-bold cursor-pointer ${
              letter === 'ALL' ? 'bg-[#112A26] text-white' : 'bg-white border border-slate-200 text-slate-600 hover:bg-slate-100'
            }`}
          >
            ALL
          </button>
          {LETTERS.map((ch) => (
            <button
              key={ch}
              type="button"
              onClick={() => setLetter(ch)}
              className={`w-7 h-7 rounded-lg font-mono text-[11px] font-bold cursor-pointer ${
                letter === ch ? 'bg-[#0D9488] text-white' : 'bg-white border border-slate-200 text-slate-700 hover:bg-[#F0FDFA]'
              }`}
            >
              {ch}
            </button>
          ))}
        </div>
      </div>

      {/* Main Split: Left A-Z List | Right Matched Verified Technicians */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
        <section className="lg:col-span-7 space-y-2.5">
          <div className="flex items-center justify-between text-xs text-[#526B66]">
            <span className="font-bold">Showing {filtered.length} A–Z specialties</span>
            <span>Click any machine or device to match technicians →</span>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5 max-h-[760px] overflow-y-auto pr-1">
            {filtered.length === 0 ? (
              <div className="sm:col-span-2 rounded-2xl border border-dashed border-[#99F6E4] bg-[#F0FDFA]/50 p-8 text-center space-y-2">
                <p className="text-sm font-bold text-[#112A26]">No specialties matched &ldquo;{query || letter}&rdquo;</p>
                <p className="text-xs text-[#526B66]">
                  Try another machine, vehicle, or appliance keyword or reset the sector and A–Z filters.
                </p>
                <button
                  type="button"
                  onClick={() => {
                    setQuery('');
                    setSector('ALL');
                    setLetter('ALL');
                  }}
                  className="mt-1 inline-flex cursor-pointer rounded-xl bg-[#0D9488] px-4 py-2 text-xs font-bold text-white hover:bg-[#0F766E]"
                >
                  Reset Filters
                </button>
              </div>
            ) : (
              filtered.map((item) => {
                const active = selected.id === item.id;
                const meta = SECTOR_META[item.sector];
                return (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => setSelected(item)}
                    className={`p-3.5 rounded-2xl text-left border transition-all cursor-pointer space-y-1.5 ${
                      active
                        ? 'bg-[#F0FDFA] border-[#0D9488] ring-1 ring-[#0D9488] shadow-sm'
                        : 'bg-white border-[#E2ECE9] hover:border-[#99F6E4]'
                    }`}
                  >
                    <div className="flex items-center justify-between gap-2">
                      <span className={`px-2 py-0.5 rounded-md border text-[10px] font-bold ${meta.chip}`}>
                        {item.letter} • {meta.label}
                      </span>
                      <span className="font-mono text-xs font-black text-[#0F766E]">{formatINR(item.baseRateInr)}</span>
                    </div>
                    <div className="text-xs sm:text-sm font-extrabold text-[#112A26] leading-snug">{item.title}</div>
                    <p className="text-[11px] text-[#526B66] line-clamp-2">{item.fixes}</p>
                    <div className="text-[10px] font-semibold text-emerald-700">● {item.nearbyCount} technicians available</div>
                  </button>
                );
              })
            )}
          </div>
        </section>

        {/* Sticky Matched Technicians Sidebar */}
        <aside className="lg:col-span-5 lg:sticky lg:top-20 rounded-3xl bg-white border border-[#99F6E4] p-5 shadow-md space-y-4">
          <div className="border-b border-slate-100 pb-3 space-y-1">
            <span className={`inline-block px-2.5 py-0.5 rounded-md border text-[10px] font-bold ${SECTOR_META[selected.sector].chip}`}>
              {SECTOR_META[selected.sector].label}
              {selected.certification ? ` • ${selected.certification}` : ''}
            </span>
            <h2 className="text-lg font-display font-black text-[#112A26]">{selected.title}</h2>
            <p className="text-xs text-[#526B66]">{selected.fixes}</p>
          </div>

          <div className="space-y-3">
            <div className="flex items-center justify-between gap-2 flex-wrap">
              <div>
                <span className="text-xs font-extrabold uppercase tracking-wider text-[#0F766E]">
                  Matched Verified Technicians ({matchedTechs.length})
                </span>
                <div className="text-[10px] font-medium text-slate-500">
                  Sample Verified Directory (Bengaluru) • Live roster assigned on dispatch
                </div>
              </div>
              <span className="text-[10px] font-mono font-bold text-amber-700 bg-amber-50 px-2 py-0.5 rounded-md border border-amber-200">
                {selected.sector === 'AUTOMOBILE'
                  ? '60% Dist • 40% Skill'
                  : selected.sector === 'ELECTRONICS'
                    ? '35% Dist • 65% Skill'
                    : '40% Dist • 60% Skill'}
              </span>
            </div>

            {matchedTechs.length === 0 ? (
              <div className="rounded-2xl border border-dashed border-amber-300 bg-amber-50/70 p-4 space-y-2 text-xs text-amber-900">
                <div className="font-bold">Mandatory credential required: {selected.certification}</div>
                <p className="text-[11px] text-amber-800">
                  No technicians in this sample directory currently carry the mandatory {selected.certification} licence. Submit a direct dispatch request so our compliance desk assigns a licensed specialist.
                </p>
                <button
                  type="button"
                  onClick={() => {
                    const industry = selected.sector === 'AUTOMOBILE' ? 'AUTOMOTIVE' : selected.sector;
                    const draft = {
                      industry,
                      equipment: selected.title,
                      description: `${selected.title} — ${selected.fixes}. Mandatory certification required: ${selected.certification}`,
                    };
                    navigate(signedIn ? '/report' : '/login', {
                      state: signedIn
                        ? { draft }
                        : { from: '/report', reason: `Sign in to request a ${selected.certification} specialist.`, draft },
                    });
                  }}
                  className="w-full py-2 rounded-xl bg-[#0D9488] hover:bg-[#0F766E] text-white text-xs font-bold cursor-pointer"
                >
                  Request Certified Specialist Dispatch →
                </button>
              </div>
            ) : (
              matchedTechs.map((tech) => (
                <div key={tech.id} className="rounded-2xl bg-[#F7FAF9] border border-[#DCEAE6] p-4 space-y-2.5">
                  <div className="flex items-start justify-between gap-2">
                    <div>
                      <div className="flex items-center gap-1.5 flex-wrap">
                        <span className="text-sm font-extrabold text-[#112A26]">{tech.fullName}</span>
                        <span className="px-1.5 py-0.5 rounded bg-[#CCFBF1] text-[#0F766E] font-mono text-[10px] font-bold">
                          L{tech.verificationLevel}
                        </span>
                        <span className="px-1.5 py-0.5 rounded bg-amber-50 text-amber-800 border border-amber-200 font-mono text-[10px] font-bold">
                          {tech.matchScore}% Match ({tech.weightProfile})
                        </span>
                      </div>
                      <p className="text-xs text-[#526B66]">{tech.tradeTitle}</p>
                    </div>
                    <div className="text-right shrink-0">
                      <div className="font-mono text-sm font-black text-[#112A26]">{formatINR(tech.baseRateInr)}</div>
                      <div className="text-[10px] text-slate-400">base visit</div>
                    </div>
                  </div>

                  <div className="flex flex-wrap items-center gap-2 text-[11px] font-semibold">
                    <span className="text-amber-700">★ {tech.rating} ({tech.jobsCompleted} jobs)</span>
                    <span className="text-slate-300">•</span>
                    <span className="text-[#0F766E]">{tech.distanceKm} km ({tech.etaMinutes} min ETA)</span>
                    <span className="text-slate-300">•</span>
                    <span className="text-slate-500">{tech.cluster}</span>
                  </div>

                  <div className="flex flex-wrap gap-1.5">
                    {tech.badges.map((b) => (
                      <span key={b} className="px-2 py-0.5 rounded-md bg-white border border-slate-200 text-[10px] font-semibold text-slate-700">
                        {b}
                      </span>
                    ))}
                  </div>

                  <button
                    type="button"
                    onClick={() => bookTechnician(selected, tech)}
                    className="w-full py-2.5 rounded-xl bg-[#0D9488] hover:bg-[#0F766E] text-white text-xs font-bold shadow-xs cursor-pointer transition-colors"
                  >
                    {signedIn ? `Book ${tech.fullName} Now →` : `Sign In & Book ${tech.fullName} →`}
                  </button>
                </div>
              ))
            )}
          </div>
        </aside>
      </div>
    </div>
  );
}
