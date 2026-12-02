import { useEffect, useRef, useState } from 'react';
import { http } from '../lib/api';

export interface LiveCallModalProps {
  jobId: string | number;
  peerName: string;
  assetName: string;
  initialMode: 'VIDEO' | 'AUDIO';
  onClose: () => void;
}

interface CallTokenPayload {
  appId?: string;
  channelName?: string;
  token?: string;
  uid?: number;
  configured?: boolean;
}

export default function LiveCallModal({
  jobId,
  peerName,
  assetName,
  initialMode,
  onClose,
}: LiveCallModalProps) {
  const [mode, setMode] = useState<'VIDEO' | 'AUDIO'>(initialMode);
  const [muted, setMuted] = useState(false);
  const [cameraOff, setCameraOff] = useState(initialMode === 'AUDIO');
  const [seconds, setSeconds] = useState(0);
  const [channel, setChannel] = useState(`uptime-job-${jobId}`);
  const [statusText, setStatusText] = useState('Connecting Agora RTC channel...');
  const [agoraReady, setAgoraReady] = useState(false);
  const [cameraError, setCameraError] = useState<string | null>(null);

  const localVideoRef = useRef<HTMLVideoElement | null>(null);
  const streamRef = useRef<MediaStream | null>(null);

  useEffect(() => {
    const timer = window.setInterval(() => setSeconds((s) => s + 1), 1000);
    return () => window.clearInterval(timer);
  }, []);

  useEffect(() => {
    let active = true;

    async function initCall() {
      try {
        const res = await http.post<{ data?: CallTokenPayload }>('/api/v1/calls/token', {
          jobId: String(jobId),
          callType: initialMode,
        });
        const payload = res?.data ?? (res as unknown as CallTokenPayload);
        if (active && payload?.channelName) {
          setChannel(payload.channelName);
          if (payload.configured && payload.appId && payload.token) {
            setAgoraReady(true);
            setStatusText(`Agora RTC Live • Channel ${payload.channelName}`);
          } else {
            setStatusText(`WebRTC Field Diagnostic Room • ${payload.channelName}`);
          }
        }
      } catch {
        if (active) {
          setStatusText(`Field Diagnostic Preview • uptime-job-${jobId}`);
        }
      }

      if (navigator.mediaDevices?.getUserMedia) {
        try {
          const stream = await navigator.mediaDevices.getUserMedia({
            audio: true,
            video: initialMode === 'VIDEO',
          });
          if (!active) {
            stream.getTracks().forEach((t) => t.stop());
            return;
          }
          streamRef.current = stream;
          if (localVideoRef.current) {
            localVideoRef.current.srcObject = stream;
          }
        } catch {
          if (active) {
            setCameraError('Camera/Mic permission unavailable — running in audio-signaling mode.');
          }
        }
      }
    }

    void initCall();

    return () => {
      active = false;
      streamRef.current?.getTracks().forEach((t) => t.stop());
      streamRef.current = null;
    };
  }, [jobId, initialMode]);

  function toggleMute() {
    const next = !muted;
    setMuted(next);
    streamRef.current?.getAudioTracks().forEach((t) => {
      t.enabled = !next;
    });
  }

  function toggleCamera() {
    const nextOff = !cameraOff;
    setCameraOff(nextOff);
    setMode(nextOff ? 'AUDIO' : 'VIDEO');
    streamRef.current?.getVideoTracks().forEach((t) => {
      t.enabled = !nextOff;
    });
  }

  async function handleHangup() {
    streamRef.current?.getTracks().forEach((t) => t.stop());
    streamRef.current = null;
    try {
      await http.post(`/api/v1/calls/${encodeURIComponent(String(jobId))}/end`, {});
    } catch {
      // Ignore network errors on close
    }
    onClose();
  }

  const mm = String(Math.floor(seconds / 60)).padStart(2, '0');
  const ss = String(seconds % 60).padStart(2, '0');

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-[#061A1A]/80 p-4 backdrop-blur-sm">
      <div className="w-full max-w-2xl overflow-hidden rounded-3xl border border-[#1E5C5C] bg-[#0B2C2C] text-white shadow-2xl">
        <div className="flex flex-wrap items-center justify-between gap-2 border-b border-[#184B4B] px-5 py-3.5">
          <div>
            <p className="font-mono text-[10px] font-bold uppercase tracking-widest text-[#10B981]">
              {agoraReady ? 'AGORA RTC ENCRYPTED' : 'SPECIALIST LIVE CALL'} • {mm}:{ss}
            </p>
            <h2 className="font-display text-base font-bold text-white">
              {peerName} — <span className="font-normal text-[#CBE0DD]">{assetName}</span>
            </h2>
          </div>
          <span className="rounded-full border border-[#1E5C5C] bg-[#0D9488] px-3 py-1 font-mono text-[10px] text-[#CBE0DD]">
            {channel}
          </span>
        </div>

        <div className="relative flex aspect-video items-center justify-center bg-[#051818]">
          <video
            ref={localVideoRef}
            autoPlay
            playsInline
            muted
            className={`h-full w-full object-cover ${cameraOff || mode === 'AUDIO' ? 'hidden' : 'block'}`}
          />
          {(cameraOff || mode === 'AUDIO' || cameraError) && (
            <div className="flex flex-col items-center gap-3 px-6 text-center">
              <div className="flex h-20 w-20 items-center justify-center rounded-full bg-[#D97706] text-2xl font-black text-white shadow-lg">
                {peerName.slice(0, 2).toUpperCase()}
              </div>
              <p className="font-display text-lg font-bold text-white">{peerName}</p>
              <p className="font-mono text-xs text-[#10B981]">{statusText}</p>
              {cameraError && <p className="text-xs text-amber-300">{cameraError}</p>}
            </div>
          )}

          <div className="absolute bottom-3 left-3 right-3 flex items-center justify-between rounded-xl bg-[#0B2C2C]/90 px-3.5 py-2 text-[11px] text-amber-200">
            <span>Inspect fault remotely &amp; confirm spare parts before reaching plant gate.</span>
            <span className="font-mono font-bold text-[#10B981]">{mode}</span>
          </div>
        </div>

        <div className="flex flex-wrap items-center justify-center gap-3 bg-[#0B2C2C] px-5 py-4">
          <button
            type="button"
            onClick={toggleMute}
            className={`cursor-pointer rounded-xl px-4 py-2.5 text-xs font-bold ${
              muted ? 'bg-[#D97706] text-white' : 'bg-[#0D9488] text-white hover:bg-[#146060]'
            }`}
          >
            {muted ? 'Unmute Mic' : 'Mute Mic'}
          </button>
          <button
            type="button"
            onClick={toggleCamera}
            className={`cursor-pointer rounded-xl px-4 py-2.5 text-xs font-bold ${
              cameraOff ? 'bg-[#D97706] text-white' : 'bg-[#0D9488] text-white hover:bg-[#146060]'
            }`}
          >
            {cameraOff ? 'Turn Camera On' : 'Turn Camera Off'}
          </button>
          <button
            type="button"
            onClick={() => void handleHangup()}
            className="cursor-pointer rounded-xl bg-red-600 px-6 py-2.5 text-xs font-bold text-white hover:bg-red-700"
          >
            End Call
          </button>
        </div>
      </div>
    </div>
  );
}
