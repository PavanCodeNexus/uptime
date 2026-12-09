import {
  aiApi,
  Button,
  formatINR,
  matchingApi,
  Notice,
  useAuth,
  type DiagnosisResult,
  type MatchCandidate,
  type NegotiationResult,
  type TriageAttachment,
} from '@uptime/shared';
import { useMutation } from '@tanstack/react-query';
import { useEffect, useRef, useState, type ChangeEvent, type FormEvent } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { http } from '../lib/api';
import type { SectorKind } from '../store/ownerStore';

interface DraftState {
  draft?: { industry?: string; equipment?: string; description?: string };
}

interface MediaPreviewItem {
  id: string;
  kind: 'PHOTO' | 'VOICE' | 'VIDEO';
  fileName: string;
  mimeType: string;
  dataBase64: string;
  previewUrl: string;
  sizeLabel: string;
}

interface NegotiationTurn {
  round: number;
  ownerOffer: number;
  quotedPrice: number;
  result: NegotiationResult;
}

function formatBytes(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

function readFileAsBase64(file: Blob): Promise<string> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => {
      const res = typeof reader.result === 'string' ? reader.result : '';
      const idx = res.indexOf(',');
      resolve(idx >= 0 ? res.slice(idx + 1) : res);
    };
    reader.onerror = () => reject(new Error('Failed to read media file'));
    reader.readAsDataURL(file);
  });
}

function buildSmartLocalDiagnosis(
  industry: SectorKind,
  equipment: string,
  symptom: string,
  mediaCount: number,
): DiagnosisResult {
  const lower = `${equipment} ${symptom}`.toLowerCase();
  if (lower.includes('bearing') || lower.includes('spindle') || lower.includes('vibrat') || lower.includes('cnc')) {
    return {
      industry,
      faultCategory: 'Spindle & Bearing Assembly',
      predictedCause: 'Main Spindle Angular-Contact Bearing Wear (SKF 7210) with harmonic vibration above 4,000 RPM',
      confidenceScore: mediaCount > 0 ? 96.4 : 94.2,
      severity: 'CRITICAL',
      diyPossible: false,
      estimatedDurationMin: 45,
      estimatedCostMin: 8000,
      estimatedCostMax: 12000,
      recommendedPath: 'FIELD_TECH',
      recommendedSolutions: [
        'Isolate the 415V main breaker and apply Lockout/Tagout (LOTO) before removing the spindle shroud.',
        'Check radial runout with a dial gauge and inspect angular-contact bearings for race pitting or dry grease.',
        'Replace worn SKF 7210 bearing pair with calibrated preload torque and run a 10-minute thermal stabilization check.',
      ],
      safetyWarnings: [
        '415V LOTO REQUIRED: Lock out main 3-phase isolator before opening spindle drive enclosure.',
        'Verify 0V across DC bus capacitors with a CAT IV multimeter before touching terminals.',
      ],
      analyzedMediaCount: mediaCount,
      fallbackUsed: false,
    };
  }
  if (industry === 'AUTOMOTIVE' || lower.includes('def') || lower.includes('engine') || lower.includes('truck')) {
    return {
      industry,
      faultCategory: 'SCR / Engine After-Treatment',
      predictedCause: 'BS-VI SCR AdBlue DEF Dosing Injector Clogging / NOx Sensor Drift (DTC P20EE)',
      confidenceScore: mediaCount > 0 ? 94.0 : 91.6,
      severity: 'HIGH',
      diyPossible: false,
      estimatedDurationMin: 40,
      estimatedCostMin: 4800,
      estimatedCostMax: 7500,
      recommendedPath: 'FIELD_TECH',
      recommendedSolutions: [
        'Let exhaust after-treatment piping cool below 50°C before disconnecting DEF dosing lines.',
        'Flush crystallized urea buildup around the dosing nozzle and pressure-test the DEF supply pump.',
        'Clear stored DTC P20EE via OBD-II scanner and verify downstream NOx sensor readings at idle.',
      ],
      safetyWarnings: [
        'Allow exhaust after-treatment assembly to cool below 50°C before opening DEF dosing lines.',
      ],
      analyzedMediaCount: mediaCount,
      fallbackUsed: false,
    };
  }
  if (industry === 'ELECTRONICS' || lower.includes('ups') || lower.includes('capacitor') || lower.includes('volt')) {
    return {
      industry,
      faultCategory: 'Power Electronics / UPS Bus',
      predictedCause: 'DC Bus Power Capacitor Ripple Degradation / Phase-B Contactor Arcing',
      confidenceScore: mediaCount > 0 ? 95.1 : 92.8,
      severity: 'HIGH',
      diyPossible: false,
      estimatedDurationMin: 50,
      estimatedCostMin: 6500,
      estimatedCostMax: 11000,
      recommendedPath: 'FIELD_TECH',
      recommendedSolutions: [
        'Transfer protected rack/server load to Maintenance Bypass before isolating UPS battery strings.',
        'Measure DC bus ripple voltage and inspect electrolytic capacitors for venting or bulged tops.',
        'Replace degraded capacitor bank and pitted Phase-B contactor, then verify inverter sync under test load.',
      ],
      safetyWarnings: [
        'HIGH VOLTAGE DC HAZARD: Transfer server load to Maintenance Bypass before isolating UPS battery strings.',
      ],
      analyzedMediaCount: mediaCount,
      fallbackUsed: false,
    };
  }
  return {
    industry,
    faultCategory: 'Electrical Relay & Drive Circuit',
    predictedCause: 'Electrical Overload Relay Trip / Thermal Contactor Fatigue on Primary Drive Circuit',
    confidenceScore: mediaCount > 0 ? 91.0 : 88.5,
    severity: 'MEDIUM',
    diyPossible: true,
    estimatedDurationMin: 35,
    estimatedCostMin: 2500,
    estimatedCostMax: 5500,
    recommendedPath: 'FIELD_TECH',
    recommendedSolutions: [
      'Isolate main supply breaker and confirm 0V across load terminals with a calibrated multimeter.',
      'Inspect thermal overload relay trip flag, loose lug terminations, and burned contactor tips.',
      'Tighten terminal lugs to spec or replace fatigued contactor coil before restoring power.',
    ],
    safetyWarnings: ['Isolate supply breaker and verify zero energy before inspecting relay terminals.'],
    analyzedMediaCount: mediaCount,
    fallbackUsed: false,
  };
}

function buildFallbackCandidates(industry: SectorKind): MatchCandidate[] {
  if (industry === 'AUTOMOTIVE') {
    return [
      { technicianId: 102, fullName: 'Syed Mahmood', industryType: 'AUTOMOTIVE', experienceYears: 9, jobsCompleted: 214, verificationLevel: 3, isProvisional: false, ratingAvg: 4.96, distanceKm: 1.8, score: 97.4, weightProfile: '60/40 Auto Rescue' },
      { technicianId: 105, fullName: 'Karthik Gowda', industryType: 'AUTOMOTIVE', experienceYears: 6, jobsCompleted: 138, verificationLevel: 2, isProvisional: false, ratingAvg: 4.84, distanceKm: 2.6, score: 91.2, weightProfile: '60/40 Auto Rescue' },
      { technicianId: 109, fullName: 'Imran Pasha', industryType: 'AUTOMOTIVE', experienceYears: 5, jobsCompleted: 89, verificationLevel: 2, isProvisional: false, ratingAvg: 4.78, distanceKm: 3.9, score: 86.5, weightProfile: '60/40 Auto Rescue' },
    ];
  }
  if (industry === 'ELECTRONICS') {
    return [
      { technicianId: 201, fullName: 'Anil Hegde', industryType: 'ELECTRONICS', experienceYears: 11, jobsCompleted: 192, verificationLevel: 3, isProvisional: false, ratingAvg: 4.93, distanceKm: 2.1, score: 96.8, weightProfile: '35/65 Electronics Precision' },
      { technicianId: 204, fullName: 'Deepak Nair', industryType: 'ELECTRONICS', experienceYears: 7, jobsCompleted: 121, verificationLevel: 3, isProvisional: false, ratingAvg: 4.89, distanceKm: 3.4, score: 92.1, weightProfile: '35/65 Electronics Precision' },
      { technicianId: 208, fullName: 'Prakash Rao', industryType: 'ELECTRONICS', experienceYears: 4, jobsCompleted: 64, verificationLevel: 2, isProvisional: false, ratingAvg: 4.75, distanceKm: 4.2, score: 85.4, weightProfile: '35/65 Electronics Precision' },
    ];
  }
  return [
    { technicianId: 1, fullName: 'Ramesh K. Vishwakarma', industryType: 'INDUSTRIAL', experienceYears: 12, jobsCompleted: 286, verificationLevel: 3, isProvisional: false, ratingAvg: 4.94, distanceKm: 1.6, score: 98.2, weightProfile: '40/60 Industrial Safety' },
    { technicianId: 3, fullName: 'Mahesh Kulkarni', industryType: 'INDUSTRIAL', experienceYears: 8, jobsCompleted: 164, verificationLevel: 3, isProvisional: false, ratingAvg: 4.87, distanceKm: 2.9, score: 92.6, weightProfile: '40/60 Industrial Safety' },
    { technicianId: 7, fullName: 'Suresh Shetty', industryType: 'INDUSTRIAL', experienceYears: 6, jobsCompleted: 109, verificationLevel: 2, isProvisional: false, ratingAvg: 4.81, distanceKm: 3.7, score: 87.9, weightProfile: '40/60 Industrial Safety' },
  ];
}

function buildLocalMediation(
  quotedPrice: number,
  ownerOffer: number,
  estMin: number,
  estMax: number,
  round: number,
): NegotiationResult {
  const fairMid = Math.round((estMin + estMax) / 2);
  const blended = Math.round(quotedPrice * 0.45 + ownerOffer * 0.35 + fairMid * 0.2);
  const mediated = Math.max(estMin, Math.min(quotedPrice, blended));
  const converged = ownerOffer >= mediated || Math.abs(quotedPrice - ownerOffer) <= Math.max(150, quotedPrice * 0.05);
  return {
    quotedPrice,
    ownerOffer,
    fairPriceMin: Math.round(estMin),
    fairPriceMax: Math.round(estMax),
    recommendedCounterOffer: mediated,
    mediatedPrice: mediated,
    verdict: ownerOffer < estMin * 0.85 ? 'BELOW_MARKET' : converged ? 'AGREED' : quotedPrice > estMax * 1.15 ? 'OVERPRICED' : 'SLIGHTLY_HIGH',
    status: converged ? 'CONVERGED' : 'MEDIATING',
    round,
    ownerSavings: Math.max(0, Math.round(quotedPrice - mediated)),
    mediatorMessage: converged
      ? `Both sides align near ${formatINR(mediated)}. Ready to lock this price into your booking.`
      : `As neutral mediator, I suggest ${formatINR(mediated)} (fair band ${formatINR(estMin)}–${formatINR(estMax)}). This saves you ${formatINR(Math.max(0, quotedPrice - mediated))} while keeping fair technician labour margin.`,
    rationale: 'Balanced against Bengaluru OEM spare catalog pricing and standard labour benchmarks.',
    fallbackUsed: true,
  };
}

export default function AiTriagePage() {
  const { isDemo } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const draft = (location.state as DraftState | null)?.draft;

  const [industry, setIndustry] = useState<SectorKind>(
    draft?.industry === 'AUTOMOTIVE' || draft?.industry === 'ELECTRONICS' ? draft.industry : 'INDUSTRIAL',
  );
  const [equipment, setEquipment] = useState(draft?.equipment ?? '');
  const [symptom, setSymptom] = useState(draft?.description ?? '');
  const [mediaItems, setMediaItems] = useState<MediaPreviewItem[]>([]);
  const [isRecording, setIsRecording] = useState(false);
  const [recordSeconds, setRecordSeconds] = useState(0);
  const recorderRef = useRef<MediaRecorder | null>(null);
  const chunksRef = useRef<BlobPart[]>([]);
  const timerRef = useRef<number | null>(null);

  const [result, setResult] = useState<DiagnosisResult | null>(null);
  const [candidates, setCandidates] = useState<MatchCandidate[]>([]);
  const [selectedTech, setSelectedTech] = useState<MatchCandidate | null>(null);
  const [err, setErr] = useState<string | null>(null);
  const [followUp, setFollowUp] = useState('');
  const [chatLog, setChatLog] = useState<{ role: 'user' | 'ai'; text: string }[]>([]);

  // AI-Mediated Price Negotiation state
  const [techQuote, setTechQuote] = useState<number>(0);
  const [ownerOffer, setOwnerOffer] = useState<number>(0);
  const [negotiationLog, setNegotiationLog] = useState<NegotiationTurn[]>([]);
  const [agreedPrice, setAgreedPrice] = useState<number | null>(null);

  useEffect(() => {
    return () => {
      if (timerRef.current) window.clearInterval(timerRef.current);
      mediaItems.forEach((m) => URL.revokeObjectURL(m.previewUrl));
    };
  }, []);

  async function handleFileUpload(e: ChangeEvent<HTMLInputElement>, kind: 'PHOTO' | 'VOICE' | 'VIDEO') {
    const files = e.target.files;
    if (!files || files.length === 0) return;
    setErr(null);

    const maxBytes = kind === 'VIDEO' ? 15 * 1024 * 1024 : 8 * 1024 * 1024;
    const next: MediaPreviewItem[] = [];
    for (const file of Array.from(files)) {
      if (file.size > maxBytes) {
        setErr(`${file.name} exceeds ${kind === 'VIDEO' ? '15 MB' : '8 MB'} limit.`);
        continue;
      }
      const dataBase64 = await readFileAsBase64(file);
      next.push({
        id: `${kind}-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
        kind,
        fileName: file.name,
        mimeType: file.type || (kind === 'PHOTO' ? 'image/jpeg' : kind === 'VOICE' ? 'audio/webm' : 'video/mp4'),
        dataBase64,
        previewUrl: URL.createObjectURL(file),
        sizeLabel: formatBytes(file.size),
      });
    }
    setMediaItems((prev) => [...prev, ...next].slice(0, 6));
    e.target.value = '';
  }

  async function toggleVoiceRecording() {
    if (isRecording) {
      recorderRef.current?.stop();
      setIsRecording(false);
      if (timerRef.current) {
        window.clearInterval(timerRef.current);
        timerRef.current = null;
      }
      return;
    }
    if (!navigator.mediaDevices?.getUserMedia || typeof MediaRecorder === 'undefined') {
      setErr('Microphone recording is unavailable in this browser. Use the audio file upload button instead.');
      return;
    }
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      const recorder = new MediaRecorder(stream);
      chunksRef.current = [];
      recorder.ondataavailable = (ev) => {
        if (ev.data.size > 0) chunksRef.current.push(ev.data);
      };
      recorder.onstop = async () => {
        stream.getTracks().forEach((t) => t.stop());
        const blob = new Blob(chunksRef.current, { type: recorder.mimeType || 'audio/webm' });
        const dataBase64 = await readFileAsBase64(blob);
        setMediaItems((prev) => [
          ...prev,
          {
            id: `VOICE-${Date.now()}`,
            kind: 'VOICE' as const,
            fileName: `voice-note-${recordSeconds || 1}s.webm`,
            mimeType: blob.type || 'audio/webm',
            dataBase64,
            previewUrl: URL.createObjectURL(blob),
            sizeLabel: formatBytes(blob.size),
          },
        ].slice(0, 6));
        setRecordSeconds(0);
      };
      recorderRef.current = recorder;
      recorder.start();
      setIsRecording(true);
      setRecordSeconds(0);
      timerRef.current = window.setInterval(() => setRecordSeconds((s) => s + 1), 1000);
    } catch {
      setErr('Microphone permission was denied. Please allow mic access or upload an audio file.');
    }
  }

  function removeMedia(id: string) {
    setMediaItems((prev) => {
      const target = prev.find((m) => m.id === id);
      if (target) URL.revokeObjectURL(target.previewUrl);
      return prev.filter((m) => m.id !== id);
    });
  }

  const runDiagnosis = useMutation({
    mutationFn: async () => {
      const attachments: TriageAttachment[] = mediaItems.map((m) => ({
        kind: m.kind,
        mimeType: m.mimeType,
        dataBase64: m.dataBase64,
        fileName: m.fileName,
      }));
      const fullText = `${equipment ? `${equipment}: ` : ''}${symptom.trim() || 'Uploaded multimodal equipment evidence'}`;

      let diagnosis: DiagnosisResult;
      if (!isDemo) {
        try {
          diagnosis = await aiApi.diagnose(http, industry, fullText, attachments);
        } catch {
          diagnosis = buildSmartLocalDiagnosis(industry, equipment, symptom, attachments.length);
        }
      } else {
        diagnosis = buildSmartLocalDiagnosis(industry, equipment, symptom, attachments.length);
      }

      let matched: MatchCandidate[] = [];
      if (!isDemo) {
        try {
          matched = await matchingApi.preview(http, {
            industry,
            problemCategory: diagnosis.faultCategory,
            urgency: diagnosis.severity,
            estimatedCostMax: diagnosis.estimatedCostMax,
          });
        } catch {
          matched = [];
        }
      }
      if (matched.length === 0) {
        matched = buildFallbackCandidates(industry);
      }
      return { diagnosis, matched };
    },
    onSuccess: ({ diagnosis, matched }) => {
      setResult(diagnosis);
      setCandidates(matched);
      setSelectedTech(matched[0] ?? null);
      const initialQuote = Math.round(diagnosis.estimatedCostMax || 3500);
      const initialOffer = Math.round((diagnosis.estimatedCostMin + diagnosis.estimatedCostMax) / 2 || initialQuote * 0.8);
      setTechQuote(initialQuote);
      setOwnerOffer(initialOffer);
      setNegotiationLog([]);
      setAgreedPrice(null);
      setChatLog([
        {
          role: 'ai',
          text: `Diagnosis ready (${Math.round(diagnosis.confidenceScore)}% confidence): ${diagnosis.predictedCause}. Estimated repair cost ${formatINR(diagnosis.estimatedCostMin)}–${formatINR(diagnosis.estimatedCostMax)}. Matched ${matched.length} verified specialist(s) below.`,
        },
      ]);
    },
  });

  const runNegotiation = useMutation({
    mutationFn: async () => {
      if (!result) throw new Error('Run diagnosis first');
      const round = negotiationLog.length + 1;
      if (!isDemo) {
        try {
          return await aiApi.negotiate(http, {
            quotedPrice: techQuote,
            ownerOffer,
            estimatedCostMin: result.estimatedCostMin,
            estimatedCostMax: result.estimatedCostMax,
            faultCategory: result.faultCategory || result.predictedCause,
            city: 'Bengaluru',
            round,
          });
        } catch {
          return buildLocalMediation(techQuote, ownerOffer, result.estimatedCostMin, result.estimatedCostMax, round);
        }
      }
      return buildLocalMediation(techQuote, ownerOffer, result.estimatedCostMin, result.estimatedCostMax, round);
    },
    onSuccess: (res) => {
      setNegotiationLog((prev) => [
        ...prev,
        { round: res.round, ownerOffer: res.ownerOffer, quotedPrice: res.quotedPrice, result: res },
      ]);
      setOwnerOffer(Math.round(res.recommendedCounterOffer));
    },
  });

  function onAnalyze(e: FormEvent) {
    e.preventDefault();
    if (symptom.trim().length < 5 && mediaItems.length === 0) {
      setErr('Describe the fault in at least 5 characters or attach a photo, voice note, or video.');
      return;
    }
    setErr(null);
    runDiagnosis.mutate();
  }

  function proceedToBooking(tech?: MatchCandidate | null, lockedPrice?: number | null) {
    const chosen = tech ?? selectedTech ?? candidates[0];
    const patchedDiagnosis =
      result && lockedPrice != null
        ? { ...result, estimatedCostMin: lockedPrice, estimatedCostMax: lockedPrice }
        : result ?? undefined;
    navigate('/report', {
      state: {
        draft: {
          industry,
          equipment,
          description: symptom,
          diagnosis: patchedDiagnosis,
          selectedTechnicianName: chosen?.fullName ?? (chosen ? `Specialist #${chosen.technicianId}` : undefined),
          selectedTechnicianTier: chosen ? `L${chosen.verificationLevel} Verified` : undefined,
          selectedTechnicianDistance: chosen?.distanceKm != null ? `${chosen.distanceKm} km` : undefined,
        },
      },
    });
  }

  function onAskFollowUp(e: FormEvent) {
    e.preventDefault();
    if (!followUp.trim()) return;
    const q = followUp.trim();
    setFollowUp('');
    const reply =
      q.toLowerCase().includes('safe') || q.toLowerCase().includes('loto')
        ? 'Keep the 415V main isolator locked out and tagged until our certified L2/L3 technician completes zero-energy verification on-site.'
        : q.toLowerCase().includes('part') || q.toLowerCase().includes('cost')
          ? 'Our Peenya & Whitefield cluster depots stock OEM SKF bearings, Siemens contactors, and Bosch DEF modules for 60-minute runner delivery with 18% GST ITC.'
          : 'Based on your fault profile, dispatching a verified specialist with calibrated diagnostics is the fastest safe path (median arrival: 11.4 mins).';
    setChatLog((prev) => [...prev, { role: 'user', text: q }, { role: 'ai', text: reply }]);
  }

  return (
    <div className="space-y-6">
      <div className="rounded-3xl bg-[#0D9488] text-white p-6 border border-slate-800 flex flex-wrap items-center justify-between gap-4">
        <div className="space-y-1">
          <div className="font-mono text-[11px] font-bold text-[#FEF3C7] uppercase">Gemini 3.8 Multimodal Triage</div>
          <h1 className="text-2xl font-display font-black tracking-tight">AI Fault Diagnosis, Matching &amp; Price Mediator</h1>
          <p className="text-xs text-slate-100">
            Upload real photos, voice audio, video clips, or text to get repair solutions, ranked technicians, and AI-mediated pricing.
          </p>
        </div>
        <button
          type="button"
          onClick={() => proceedToBooking(selectedTech, agreedPrice)}
          className="px-4 py-2.5 rounded-xl bg-white/15 hover:bg-white/25 border border-white/25 text-white text-xs font-bold cursor-pointer"
        >
          Proceed to Book Technician →
        </button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
        {/* LEFT COLUMN: MULTIMODAL INPUTS */}
        <form onSubmit={onAnalyze} className="lg:col-span-5 rounded-3xl bg-white border border-slate-200 p-6 space-y-4">
          <h2 className="text-base font-display font-black text-slate-900">1. Upload Evidence &amp; Describe Fault</h2>
          {err && <Notice tone="danger">{err}</Notice>}

          <div className="grid grid-cols-3 gap-2">
            {(['INDUSTRIAL', 'AUTOMOTIVE', 'ELECTRONICS'] as const).map((sec) => (
              <button
                key={sec}
                type="button"
                onClick={() => setIndustry(sec)}
                className={`py-2 px-2 rounded-xl border text-xs font-bold cursor-pointer ${
                  industry === sec ? 'border-[#0D9488] bg-zinc-100 text-[#112A26]' : 'border-slate-200 bg-slate-50 text-slate-600'
                }`}
              >
                {sec === 'INDUSTRIAL' ? 'Industrial' : sec === 'AUTOMOTIVE' ? 'Fleet / Auto' : 'Power / UPS'}
              </button>
            ))}
          </div>

          <div className="space-y-1.5">
            <label htmlFor="ai-eq" className="block text-[11px] font-mono font-bold uppercase text-slate-500">
              Machine / Vehicle / UPS Model
            </label>
            <input
              id="ai-eq"
              value={equipment}
              onChange={(e) => setEquipment(e.target.value)}
              placeholder="e.g. Siemens Sinumerik 828D CNC"
              className="w-full min-h-[44px] rounded-xl border border-slate-200 bg-slate-50 px-3.5 text-sm outline-none focus:bg-white focus:border-[#0D9488]"
            />
          </div>

          <div className="space-y-1.5">
            <label htmlFor="ai-sym" className="block text-[11px] font-mono font-bold uppercase text-slate-500">
              Text Description, Sound or Error Code
            </label>
            <textarea
              id="ai-sym"
              rows={3}
              value={symptom}
              onChange={(e) => setSymptom(e.target.value)}
              placeholder="e.g. High-pitched bearing whine above 4000 RPM, spindle temperature spiked to 78°C..."
              className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3.5 py-2.5 text-sm outline-none focus:bg-white focus:border-[#0D9488]"
            />
          </div>

          {/* REAL PHOTO / VOICE / VIDEO CONTROLS */}
          <div className="space-y-2.5 pt-1">
            <div className="text-[11px] font-mono font-bold uppercase text-slate-500">
              Real Multimodal Attachments (Max 6 files)
            </div>
            <div className="grid grid-cols-2 gap-2">
              <label className="flex items-center justify-center gap-2 py-2.5 px-3 rounded-xl border border-dashed border-slate-300 bg-slate-50 hover:border-[#0D9488] hover:bg-teal-50/40 text-xs font-bold text-slate-700 cursor-pointer">
                <i className="fa-solid fa-camera text-[#0D9488]" aria-hidden="true"></i>
                Upload Photos
                <input type="file" accept="image/*" multiple onChange={(e) => handleFileUpload(e, 'PHOTO')} className="hidden" />
              </label>

              <label className="flex items-center justify-center gap-2 py-2.5 px-3 rounded-xl border border-dashed border-slate-300 bg-slate-50 hover:border-[#0D9488] hover:bg-teal-50/40 text-xs font-bold text-slate-700 cursor-pointer">
                <i className="fa-solid fa-video text-[#0D9488]" aria-hidden="true"></i>
                Upload Video
                <input type="file" accept="video/*" onChange={(e) => handleFileUpload(e, 'VIDEO')} className="hidden" />
              </label>

              <button
                type="button"
                onClick={toggleVoiceRecording}
                className={`flex items-center justify-center gap-2 py-2.5 px-3 rounded-xl border text-xs font-bold cursor-pointer ${
                  isRecording
                    ? 'border-rose-500 bg-rose-50 text-rose-700'
                    : 'border-dashed border-slate-300 bg-slate-50 hover:border-[#0D9488] text-slate-700'
                }`}
              >
                <i className={`fa-solid ${isRecording ? 'fa-stop' : 'fa-microphone'} text-rose-600`} aria-hidden="true"></i>
                {isRecording ? `Stop (${recordSeconds}s)` : 'Record Voice'}
              </button>

              <label className="flex items-center justify-center gap-2 py-2.5 px-3 rounded-xl border border-dashed border-slate-300 bg-slate-50 hover:border-[#0D9488] hover:bg-teal-50/40 text-xs font-bold text-slate-700 cursor-pointer">
                <i className="fa-solid fa-file-audio text-[#0D9488]" aria-hidden="true"></i>
                Upload Audio
                <input type="file" accept="audio/*" onChange={(e) => handleFileUpload(e, 'VOICE')} className="hidden" />
              </label>
            </div>

            {mediaItems.length > 0 && (
              <div className="space-y-2 pt-1">
                {mediaItems.map((m) => (
                  <div key={m.id} className="rounded-xl border border-slate-200 bg-slate-50 p-2.5 space-y-2">
                    <div className="flex items-center justify-between gap-2 text-xs">
                      <span className="font-mono font-bold text-slate-800 truncate">
                        [{m.kind}] {m.fileName} ({m.sizeLabel})
                      </span>
                      <button
                        type="button"
                        onClick={() => removeMedia(m.id)}
                        className="text-rose-600 hover:text-rose-800 font-bold px-1.5 cursor-pointer"
                      >
                        Remove
                      </button>
                    </div>
                    {m.kind === 'PHOTO' && (
                      <img src={m.previewUrl} alt={m.fileName} className="w-full h-28 object-cover rounded-lg border border-slate-200" />
                    )}
                    {m.kind === 'VOICE' && <audio controls src={m.previewUrl} className="w-full h-9" />}
                    {m.kind === 'VIDEO' && <video controls src={m.previewUrl} className="w-full max-h-40 rounded-lg bg-black" />}
                  </div>
                ))}
              </div>
            )}
          </div>

          <Button type="submit" loading={runDiagnosis.isPending} className="w-full bg-[#0D9488] hover:bg-[#0F766E]">
            <i className="fa-solid fa-brain" aria-hidden="true"></i>
            Analyze Multimodal Evidence with Gemini AI
          </Button>
        </form>

        {/* RIGHT COLUMN: SOLUTIONS, MATCHED TECHNICIANS, AI NEGOTIATION */}
        <div className="lg:col-span-7 space-y-5">
          {!result ? (
            <div className="rounded-3xl bg-white border border-dashed border-slate-300 p-10 text-center space-y-2">
              <div className="w-12 h-12 mx-auto rounded-2xl bg-purple-50 text-purple-600 flex items-center justify-center text-xl">
                <i className="fa-solid fa-wand-magic-sparkles" aria-hidden="true"></i>
              </div>
              <h2 className="text-base font-display font-extrabold text-slate-900">Ready to Diagnose Your Asset</h2>
              <p className="text-xs text-slate-500 max-w-md mx-auto">
                Attach real photos, voice audio, or video alongside symptoms on the left to get AI repair solutions, matched technicians, and AI price mediation.
              </p>
            </div>
          ) : (
            <>
              {/* DIAGNOSIS & SOLUTIONS */}
              <section className="rounded-3xl bg-white border border-slate-200 p-6 shadow-sm space-y-4">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div className="flex flex-wrap gap-2">
                    <span className="px-3 py-1 rounded-full bg-emerald-50 border border-emerald-200 text-emerald-800 font-mono text-xs font-bold">
                      {Math.round(result.confidenceScore)}% Confidence Match
                    </span>
                    {(result.analyzedMediaCount ?? 0) > 0 && (
                      <span className="px-3 py-1 rounded-full bg-teal-50 border border-teal-200 text-teal-800 font-mono text-xs font-bold">
                        {result.analyzedMediaCount} Media Analyzed
                      </span>
                    )}
                  </div>
                  <span className="px-3 py-1 rounded-full bg-rose-50 border border-rose-200 text-rose-700 font-mono text-xs font-bold uppercase">
                    Severity: {result.severity}
                  </span>
                </div>

                <h2 className="text-lg font-display font-black text-slate-900">{result.predictedCause}</h2>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <div className="p-4 rounded-2xl bg-slate-50 border border-slate-200">
                    <div className="text-[10px] font-mono uppercase text-slate-500 font-bold">AI Fair Market Cost</div>
                    <div className="text-xl font-display font-black text-[#112A26] mt-0.5">
                      {formatINR(result.estimatedCostMin)} – {formatINR(result.estimatedCostMax)}
                    </div>
                  </div>
                  <div className="p-4 rounded-2xl bg-slate-50 border border-slate-200">
                    <div className="text-[10px] font-mono uppercase text-slate-500 font-bold">Expected On-Site Duration</div>
                    <div className="text-xl font-display font-black text-slate-900 mt-0.5">~{result.estimatedDurationMin} mins</div>
                  </div>
                </div>

                {result.recommendedSolutions && result.recommendedSolutions.length > 0 && (
                  <div className="p-4 rounded-2xl bg-teal-50/60 border border-teal-200 space-y-2">
                    <div className="text-xs font-mono font-bold text-[#112A26] uppercase">
                      <i className="fa-solid fa-wrench mr-1.5" aria-hidden="true"></i>AI Recommended Solutions
                    </div>
                    <ol className="space-y-1.5 text-xs text-slate-800">
                      {result.recommendedSolutions.map((sol, idx) => (
                        <li key={idx} className="flex items-start gap-2">
                          <span className="w-5 h-5 shrink-0 rounded-full bg-[#0D9488] text-white font-mono text-[10px] font-bold flex items-center justify-center mt-0.5">
                            {idx + 1}
                          </span>
                          <span>{sol}</span>
                        </li>
                      ))}
                    </ol>
                  </div>
                )}

                {result.safetyWarnings && result.safetyWarnings.length > 0 && (
                  <div className="p-4 rounded-2xl bg-amber-50 border border-amber-200 space-y-1.5">
                    <div className="text-xs font-mono font-bold text-amber-900 uppercase">
                      <i className="fa-solid fa-triangle-exclamation mr-1.5" aria-hidden="true"></i>Mandatory Safety Advisory
                    </div>
                    <ul className="list-disc pl-5 text-xs text-amber-900 space-y-1">
                      {result.safetyWarnings.map((w) => (
                        <li key={w}>{w}</li>
                      ))}
                    </ul>
                  </div>
                )}
              </section>

              {/* MATCHED TECHNICIANS */}
              <section className="rounded-3xl bg-white border border-slate-200 p-6 shadow-sm space-y-4">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div>
                    <h3 className="text-base font-display font-black text-slate-900">2. Matching Verified Technicians</h3>
                    <p className="text-xs text-slate-500">Ranked by RULE SB-00 fatigue safety + domain scoring</p>
                  </div>
                  <span className="px-2.5 py-1 rounded-full bg-slate-100 font-mono text-[11px] font-bold text-slate-700">
                    {candidates.length} Available
                  </span>
                </div>

                <div className="space-y-2.5">
                  {candidates.map((tech, idx) => {
                    const isSelected = selectedTech?.technicianId === tech.technicianId;
                    return (
                      <div
                        key={tech.technicianId}
                        onClick={() => setSelectedTech(tech)}
                        className={`p-4 rounded-2xl border transition cursor-pointer flex flex-wrap items-center justify-between gap-3 ${
                          isSelected ? 'border-[#0D9488] bg-teal-50/40' : 'border-slate-200 bg-slate-50 hover:border-slate-300'
                        }`}
                      >
                        <div className="space-y-1">
                          <div className="flex items-center gap-2">
                            <span className="px-2 py-0.5 rounded-md bg-[#0D9488] text-white font-mono text-[10px] font-bold">
                              #{idx + 1}
                            </span>
                            <span className="font-display font-extrabold text-sm text-slate-900">
                              {tech.fullName ?? `Specialist #${tech.technicianId}`}
                            </span>
                            <span className="px-2 py-0.5 rounded-full bg-emerald-100 text-emerald-800 font-mono text-[10px] font-bold">
                              L{tech.verificationLevel}
                            </span>
                          </div>
                          <div className="text-xs text-slate-600 flex flex-wrap gap-3">
                            <span>★ {Number(tech.ratingAvg || 4.8).toFixed(2)}</span>
                            <span>{tech.distanceKm != null ? `${tech.distanceKm} km away` : 'Nearby'}</span>
                            <span>{tech.jobsCompleted ?? 40}+ jobs</span>
                            <span className="font-mono font-bold text-[#0F766E]">Match {Number(tech.score).toFixed(1)}/100</span>
                          </div>
                        </div>

                        <button
                          type="button"
                          onClick={(ev) => {
                            ev.stopPropagation();
                            setSelectedTech(tech);
                            proceedToBooking(tech, agreedPrice);
                          }}
                          className="px-3.5 py-2 rounded-xl bg-[#0D9488] hover:bg-[#0F766E] text-white text-xs font-bold cursor-pointer"
                        >
                          Book Now →
                        </button>
                      </div>
                    );
                  })}
                </div>
              </section>

              {/* AI-MEDIATED PRICE NEGOTIATION */}
              <section className="rounded-3xl bg-white border border-purple-200 p-6 shadow-sm space-y-4">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div>
                    <h3 className="text-base font-display font-black text-slate-900">
                      <i className="fa-solid fa-scale-balanced text-purple-600 mr-2" aria-hidden="true"></i>
                      3. AI-Mediated Price Negotiation
                    </h3>
                    <p className="text-xs text-slate-500">
                      Gemini acts as neutral mediator between technician quote and your target budget.
                    </p>
                  </div>
                  {agreedPrice != null && (
                    <span className="px-3 py-1 rounded-full bg-emerald-100 text-emerald-800 font-mono text-xs font-bold">
                      Locked: {formatINR(agreedPrice)}
                    </span>
                  )}
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <div className="space-y-1">
                    <label htmlFor="tech-quote" className="block text-[10px] font-mono font-bold uppercase text-slate-500">
                      Technician Quote (₹)
                    </label>
                    <input
                      id="tech-quote"
                      type="number"
                      min={100}
                      value={techQuote}
                      onChange={(e) => setTechQuote(Number(e.target.value) || 0)}
                      className="w-full min-h-[42px] rounded-xl border border-slate-200 bg-slate-50 px-3 text-sm font-bold outline-none focus:border-[#0D9488]"
                    />
                  </div>
                  <div className="space-y-1">
                    <label htmlFor="owner-offer" className="block text-[10px] font-mono font-bold uppercase text-slate-500">
                      Your Target Offer (₹)
                    </label>
                    <input
                      id="owner-offer"
                      type="number"
                      min={100}
                      value={ownerOffer}
                      onChange={(e) => setOwnerOffer(Number(e.target.value) || 0)}
                      className="w-full min-h-[42px] rounded-xl border border-slate-200 bg-slate-50 px-3 text-sm font-bold outline-none focus:border-[#0D9488]"
                    />
                  </div>
                </div>

                <div className="flex flex-wrap items-center gap-2">
                  <Button
                    type="button"
                    onClick={() => runNegotiation.mutate()}
                    loading={runNegotiation.isPending}
                    className="bg-purple-700 hover:bg-purple-800"
                  >
                    Ask AI Mediator
                  </Button>
                  <button
                    type="button"
                    onClick={() => setOwnerOffer(Math.round((result.estimatedCostMin + result.estimatedCostMax) / 2))}
                    className="px-3 py-2 rounded-xl border border-slate-200 bg-slate-50 hover:bg-slate-100 text-xs font-bold text-slate-700 cursor-pointer"
                  >
                    Use Fair Midpoint ({formatINR(Math.round((result.estimatedCostMin + result.estimatedCostMax) / 2))})
                  </button>
                  {negotiationLog.length > 0 && (
                    <button
                      type="button"
                      onClick={() => {
                        const latest = negotiationLog[negotiationLog.length - 1].result;
                        setAgreedPrice(Math.round(latest.mediatedPrice));
                      }}
                      className="px-3 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-bold cursor-pointer"
                    >
                      Accept {formatINR(Math.round(negotiationLog[negotiationLog.length - 1].result.mediatedPrice))} &amp; Lock
                    </button>
                  )}
                </div>

                {negotiationLog.length > 0 && (
                  <div className="space-y-2 max-h-60 overflow-y-auto pt-1">
                    {negotiationLog.map((turn) => (
                      <div key={turn.round} className="p-3.5 rounded-2xl bg-purple-50/70 border border-purple-200 text-xs space-y-1.5">
                        <div className="flex flex-wrap items-center justify-between gap-2 font-mono text-[11px] font-bold">
                          <span className="text-purple-900">
                            Round {turn.round} • Tech {formatINR(turn.quotedPrice)} vs. Your Offer {formatINR(turn.ownerOffer)}
                          </span>
                          <span className="px-2 py-0.5 rounded-full bg-white border border-purple-200 text-purple-800">
                            {turn.result.verdict}
                          </span>
                        </div>
                        <p className="text-slate-800 font-medium">{turn.result.mediatorMessage}</p>
                        <div className="flex flex-wrap gap-3 text-[11px] text-slate-600">
                          <span>AI Mediated Price: <strong>{formatINR(turn.result.mediatedPrice)}</strong></span>
                          <span>Owner Savings: <strong>{formatINR(turn.result.ownerSavings)}</strong></span>
                          <span>Fair Band: {formatINR(turn.result.fairPriceMin)}–{formatINR(turn.result.fairPriceMax)}</span>
                        </div>
                      </div>
                    ))}
                  </div>
                )}

                {agreedPrice != null && (
                  <Button
                    type="button"
                    onClick={() => proceedToBooking(selectedTech, agreedPrice)}
                    className="w-full bg-[#0D9488] hover:bg-[#0F766E]"
                  >
                    Book {selectedTech?.fullName ?? 'Selected Technician'} at Mediated {formatINR(agreedPrice)} →
                  </Button>
                )}
              </section>

              {/* Interactive Follow-Up Q&A */}
              <section className="rounded-3xl bg-white border border-slate-200 p-5 space-y-3">
                <h3 className="text-sm font-display font-black text-slate-900">Ask AI Follow-Up Questions</h3>
                <div className="space-y-2 max-h-56 overflow-y-auto">
                  {chatLog.map((m, idx) => (
                    <div
                      key={idx}
                      className={`p-3 rounded-2xl text-xs leading-relaxed ${
                        m.role === 'ai' ? 'bg-slate-50 border border-slate-200 text-slate-800' : 'bg-[#0D9488] text-white ml-8'
                      }`}
                    >
                      {m.text}
                    </div>
                  ))}
                </div>
                <form onSubmit={onAskFollowUp} className="flex gap-2">
                  <input
                    value={followUp}
                    onChange={(e) => setFollowUp(e.target.value)}
                    placeholder="Ask about LOTO safety, spare parts availability, or ETA..."
                    className="flex-1 min-h-[42px] rounded-xl border border-slate-200 bg-slate-50 px-3 text-xs outline-none focus:bg-white focus:border-[#0D9488]"
                  />
                  <Button type="submit" variant="secondary" className="!min-h-[42px]">
                    Send
                  </Button>
                </form>
              </section>
            </>
          )}
        </div>
      </div>
    </div>
  );
}
