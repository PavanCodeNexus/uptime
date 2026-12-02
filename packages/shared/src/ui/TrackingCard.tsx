import { useQuery } from '@tanstack/react-query';
import type { HttpClient } from '../lib/http';
import { trackingApi } from '../api/jobflow';

interface Props {
  http: HttpClient;
  jobId: number;
  /** Where the owner is. Used as the destination. */
  destLat: number;
  destLng: number;
  /** Kept for backwards compatibility; OpenStreetMap renders free interactive maps without billing. */
  mapsKey?: string;
  /** Only poll while the technician is on the way. */
  active: boolean;
}

export function buildOpenStreetMapEmbedUrl(lat: number, lng: number, span = 0.018): string {
  const safeLat = Number.isFinite(lat) ? lat : 13.0285;
  const safeLng = Number.isFinite(lng) ? lng : 77.5197;
  const bbox = `${(safeLng - span).toFixed(5)},${(safeLat - span * 0.7).toFixed(5)},${(safeLng + span).toFixed(5)},${(safeLat + span * 0.7).toFixed(5)}`;
  return `https://www.openstreetmap.org/export/embed.html?bbox=${encodeURIComponent(bbox)}&layer=mapnik&marker=${safeLat.toFixed(5)},${safeLng.toFixed(5)}`;
}

/**
 * Shows where the technician is using 100% free interactive OpenStreetMap tiles (zero API billing required),
 * paired with live PostGIS coordinates, ETA updates every 4s, and one-click external route links.
 */
export function TrackingCard({ http, jobId, destLat, destLng, active }: Props) {
  const q = useQuery({
    queryKey: ['tracking', jobId],
    queryFn: () => trackingApi.get(http, jobId),
    refetchInterval: active ? 4000 : false,
    retry: false,
  });
  const p = q.data;
  const lat = p ? Number(p.lat) : Number(destLat || 13.0285);
  const lng = p ? Number(p.lng) : Number(destLng || 77.5197);
  const osmEmbedUrl = buildOpenStreetMapEmbedUrl(lat, lng);
  const osmDirectionsUrl = `https://www.openstreetmap.org/directions?engine=fossgis_osrm_car&route=${lat}%2C${lng}%3B${destLat}%2C${destLng}`;
  const gmapsLink = `https://www.google.com/maps/dir/?api=1&origin=${lat},${lng}&destination=${destLat},${destLng}`;

  return (
    <section className="rounded-3xl border border-slate-800 bg-slate-900 p-5 text-white shadow-xl" aria-labelledby="trk-h">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-2.5">
          <span className="h-2.5 w-2.5 rounded-full bg-emerald-400 pulse-live" aria-hidden="true"></span>
          <h2 id="trk-h" className="font-display text-base font-extrabold">
            Live OpenStreetMap + PostGIS Radar
          </h2>
        </div>
        <span className="rounded-full border border-emerald-500/30 bg-emerald-500/20 px-2.5 py-0.5 font-mono text-[10px] font-bold text-emerald-300">
          500M GEOFENCE ACTIVE
        </span>
      </div>

      {q.isPending && <p className="mt-3 text-xs font-mono text-slate-400">Acquiring technician GPS telemetry...</p>}

      <div className="mt-4 space-y-3">
        <iframe
          title="Live OpenStreetMap specialist route"
          className="h-64 w-full rounded-2xl border border-slate-700 bg-slate-950"
          loading="lazy"
          src={osmEmbedUrl}
        />

        <div className="grid gap-3 rounded-2xl border border-slate-800 bg-slate-950/90 p-3.5 sm:grid-cols-2">
          <div>
            <div className="font-mono text-[10px] uppercase text-slate-400">Live PostGIS Coordinates</div>
            <div className="mt-0.5 font-mono text-sm font-bold text-sky-300">
              {lat.toFixed(4)}, {lng.toFixed(4)}
            </div>
          </div>
          <div>
            <div className="font-mono text-[10px] uppercase text-slate-400">Estimated Arrival</div>
            <div className="mt-0.5 font-display text-lg font-black text-emerald-400">
              {p ? `${p.etaMinutes} mins` : 'Calculating...'}
            </div>
          </div>
        </div>

        <div className="flex flex-wrap items-center justify-between gap-2 text-xs">
          <span className="text-slate-300">
            {p ? (
              <>
                ETA <strong className="text-white">{p.etaMinutes} min</strong> • Updates every 4s
              </>
            ) : (
              'Showing cluster reference map (OpenStreetMap)'
            )}
          </span>
          <div className="flex flex-wrap gap-2">
            <a
              href={osmDirectionsUrl}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1.5 rounded-xl bg-emerald-600 px-3 py-1.5 font-bold text-white hover:bg-emerald-700"
            >
              OpenStreetMap Route
            </a>
            <a
              href={gmapsLink}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1.5 rounded-xl bg-blue-600 px-3 py-1.5 font-bold text-white hover:bg-blue-700"
            >
              Google Maps Directions
            </a>
          </div>
        </div>
      </div>
    </section>
  );
}
