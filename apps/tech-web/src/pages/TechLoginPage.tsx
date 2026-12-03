import { ApiError, errorMessage, isValidIndianMobile, UptimeEmblem, useAuth } from '@uptime/shared';
import { useEffect, useState, type FormEvent } from 'react';
import { Link, Navigate, useLocation, useNavigate } from 'react-router-dom';
import { env } from '../lib/env';

interface LoginRouteState {
  from?: string;
  prefillPhone?: string;
  prefillName?: string;
  reason?: string;
}

export default function TechLoginPage() {
  const { status, session } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const routeState = (location.state as LoginRouteState | null) ?? null;
  const nextPath = routeState?.from || '/dashboard';

  const [step, setStep] = useState<'phone' | 'otp'>('phone');
  const [phone, setPhone] = useState(routeState?.prefillPhone ?? '');
  const [otp, setOtp] = useState('');
  const [busy, setBusy] = useState(false);
  const [resendIn, setResendIn] = useState(0);
  const [localFallback, setLocalFallback] = useState(false);
  const [acceptedTerms, setAcceptedTerms] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (resendIn <= 0) return;
    const t = window.setTimeout(() => setResendIn((s) => s - 1), 1000);
    return () => window.clearTimeout(t);
  }, [resendIn]);

  if (status === 'authenticated') {
    return <Navigate to={nextPath} replace />;
  }

  async function requestOtp(digits: string) {
    setBusy(true);
    setError(null);
    try {
      await session.sendOtp(digits);
      setLocalFallback(false);
      setStep('otp');
      setResendIn(30);
    } catch (err) {
      if (env.isDev && err instanceof ApiError && err.code === 'NETWORK') {
        setLocalFallback(true);
        setStep('otp');
        setResendIn(30);
      } else {
        setError(errorMessage(err));
      }
    } finally {
      setBusy(false);
    }
  }

  async function handleSendOtp(e: FormEvent) {
    e.preventDefault();
    setError(null);
    if (!acceptedTerms) {
      setError('Please accept the Specialist Terms & Conditions and Privacy Policy to continue.');
      return;
    }
    const digits = phone.replace(/\D/g, '');
    if (!isValidIndianMobile(digits)) {
      setError('Enter a valid 10-digit Indian mobile number (starting with 6–9).');
      return;
    }
    await requestOtp(digits);
  }

  async function handleVerify(e: FormEvent) {
    e.preventDefault();
    setError(null);
    const cleaned = otp.replace(/\D/g, '');
    if (cleaned.length !== 6) {
      setError('Enter the 6-digit OTP code.');
      return;
    }
    setBusy(true);
    try {
      if (import.meta.env.DEV && localFallback) {
        if (cleaned !== '123456') {
          setError('Invalid OTP. Please check the 6-digit code and try again.');
          setBusy(false);
          return;
        }
        session.enterDemo({
          fullName: routeState?.prefillName || 'Raju Kumar Sharma',
          phone: phone.replace(/\D/g, ''),
        });
        navigate(nextPath, { replace: true });
        return;
      }
      await session.verifyOtp(phone.replace(/\D/g, ''), cleaned);
      navigate(nextPath, { replace: true });
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="flex min-h-screen flex-col justify-between bg-[#F7FAF9] px-4 py-10 text-[#112A26]">
      <div className="mx-auto flex w-full max-w-5xl items-center justify-between">
        <Link to="/" className="flex items-center gap-3">
          <UptimeEmblem size="md" />
          <div>
            <span className="font-display text-lg font-bold tracking-tight text-[#0F766E]">UPTIME</span>
            <span className="ml-2 rounded-full bg-[#F0FDFA] px-2.5 py-0.5 font-mono text-[10px] font-bold text-[#0F766E]">
              SPECIALIST
            </span>
          </div>
        </Link>
        <div className="flex items-center gap-4 text-xs font-bold">
          <Link to="/" className="text-[#526B66] transition-colors hover:text-[#0F766E]">
            ← Back to Home
          </Link>
          <Link
            to="/signup"
            className="rounded-xl bg-[#D97706] px-3.5 py-2 text-white transition-opacity hover:opacity-95"
          >
            New Specialist? Register
          </Link>
        </div>
      </div>

      <main className="mx-auto my-8 grid w-full max-w-5xl items-center gap-8 lg:grid-cols-12">
        <div className="animate-tech-in space-y-5 lg:col-span-6">
          <span className="inline-flex items-center gap-2 rounded-full border border-[#E2ECE9] bg-white px-3.5 py-1.5 text-xs font-semibold text-[#0F766E]">
            <span className="h-2 w-2 rounded-full bg-[#10B981]" />
            Field Specialist Workstation
          </span>
          <h1 className="font-display text-3xl font-bold leading-tight text-[#112A26] sm:text-4xl">
            Accept high-priority breakdowns. Get paid instantly via IMPS.
          </h1>
          <p className="max-w-md text-sm leading-relaxed text-[#526B66]">
            Receive AI-triaged CNC, EV fleet, and 415V power jobs in your cluster with transparent upfront payouts,
            digital LOTO safety checklists, and 88% take-home earnings.
          </p>
          <div className="grid max-w-md grid-cols-3 gap-3 pt-1">
            <div className="tech-card p-3.5">
              <p className="font-mono text-lg font-bold text-[#0F766E]">88%</p>
              <p className="text-[11px] text-[#526B66]">Payout Share</p>
            </div>
            <div className="tech-card p-3.5">
              <p className="font-mono text-lg font-bold text-[#D97706]">Instant</p>
              <p className="text-[11px] text-[#526B66]">IMPS Escrow</p>
            </div>
            <div className="tech-card p-3.5">
              <p className="font-mono text-lg font-bold text-[#10B981]">ISO 45001</p>
              <p className="text-[11px] text-[#526B66]">Shift Guard</p>
            </div>
          </div>
        </div>

        <div className="lg:col-span-6">
          <div className="tech-card mx-auto w-full max-w-md p-7 sm:p-8">
            <p className="font-mono text-[11px] font-semibold uppercase tracking-[0.14em] text-[#D97706]">
              {step === 'phone' ? 'Specialist Sign-In' : 'Verify Mobile OTP'}
            </p>
            <h2 className="mt-1 font-display text-2xl font-bold text-[#112A26]">
              {step === 'phone' ? 'Start Your Field Shift' : 'Enter 6-Digit SMS Code'}
            </h2>

            {routeState?.reason && (
              <div className="mt-4 rounded-xl border border-[#10B981]/30 bg-[#ECFDF5] px-3.5 py-2.5 text-xs font-medium text-[#065F46]">
                {routeState.reason}
              </div>
            )}

            {error && (
              <div className="mt-4 rounded-xl border border-red-200 bg-red-50 px-3.5 py-2.5 text-xs font-medium text-red-700">
                {error}
              </div>
            )}

            {step === 'phone' ? (
              <form onSubmit={handleSendOtp} className="mt-5 space-y-4">
                <div>
                  <label htmlFor="tech-phone" className="mb-1.5 block text-xs font-semibold text-[#112A26]">
                    Registered Mobile Number
                  </label>
                  <div className="flex items-center overflow-hidden rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] focus-within:border-[#0D9488] focus-within:bg-white">
                    <span className="border-r border-[#E2ECE9] px-3.5 py-2.5 font-mono text-xs font-bold text-[#0F766E]">
                      +91
                    </span>
                    <input
                      id="tech-phone"
                      type="tel"
                      inputMode="numeric"
                      value={phone}
                      onChange={(e) => setPhone(e.target.value.replace(/\D/g, '').slice(0, 10))}
                      placeholder="9845099111"
                      className="w-full bg-transparent px-3.5 py-2.5 font-mono text-sm font-semibold text-[#112A26] outline-none"
                    />
                  </div>
                </div>
                <label className="flex cursor-pointer items-start gap-2.5 rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] p-3 text-xs text-[#4B635E]">
                  <input
                    type="checkbox"
                    checked={acceptedTerms}
                    onChange={(e) => {
                      setAcceptedTerms(e.target.checked);
                      if (e.target.checked && error?.includes('Terms')) setError(null);
                    }}
                    className="mt-0.5 h-4 w-4 shrink-0 cursor-pointer rounded accent-[#0D9488]"
                  />
                  <span className="leading-relaxed">
                    I agree to the{' '}
                    <Link
                      to="/terms"
                      target="_blank"
                      rel="noopener noreferrer"
                      className="font-bold text-[#0F766E] underline hover:text-[#0D9488]"
                    >
                      Specialist Terms &amp; Conditions
                    </Link>{' '}
                    and{' '}
                    <Link
                      to="/privacy"
                      target="_blank"
                      rel="noopener noreferrer"
                      className="font-bold text-[#0F766E] underline hover:text-[#0D9488]"
                    >
                      Privacy Policy
                    </Link>{' '}
                    (415V LOTO Safety &amp; DPDP Act 2023).
                  </span>
                </label>

                <button
                  type="submit"
                  disabled={busy}
                  className="w-full cursor-pointer rounded-xl bg-[#0D9488] px-4 py-3 text-sm font-bold text-white transition-colors hover:bg-[#0F766E] disabled:opacity-60"
                >
                  {busy ? 'Sending OTP...' : 'Send 6-Digit OTP'}
                </button>
              </form>
            ) : (
              <form onSubmit={handleVerify} className="mt-5 space-y-4">
                <div>
                  <label htmlFor="tech-otp" className="mb-1.5 block text-xs font-semibold text-[#112A26]">
                    6-Digit OTP sent to +91 {phone}
                  </label>
                  <input
                    id="tech-otp"
                    type="text"
                    inputMode="numeric"
                    maxLength={6}
                    autoFocus
                    value={otp}
                    onChange={(e) => setOtp(e.target.value.replace(/\D/g, '').slice(0, 6))}
                    placeholder="••••••"
                    className="w-full rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] px-4 py-3 text-center font-mono text-xl font-bold tracking-[0.4em] text-[#112A26] outline-none focus:border-[#0D9488] focus:bg-white"
                  />
                </div>
                <button
                  type="submit"
                  disabled={busy}
                  className="w-full cursor-pointer rounded-xl bg-[#D97706] px-4 py-3 text-sm font-bold text-white transition-opacity hover:opacity-95 disabled:opacity-60"
                >
                  {busy ? 'Verifying...' : 'Verify & Go Online'}
                </button>
                <div className="flex items-center justify-between gap-2 text-xs">
                  <button
                    type="button"
                    disabled={busy || resendIn > 0}
                    onClick={() => void requestOtp(phone.replace(/\D/g, ''))}
                    className="cursor-pointer font-semibold text-[#0F766E] hover:underline disabled:cursor-not-allowed disabled:text-[#6E8282]"
                  >
                    {resendIn > 0 ? `Resend OTP in ${resendIn}s` : 'Resend 6-digit OTP'}
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      setStep('phone');
                      setOtp('');
                      setError(null);
                    }}
                    className="cursor-pointer font-semibold text-[#526B66] hover:text-[#0F766E]"
                  >
                    Change mobile number
                  </button>
                </div>
              </form>
            )}

            <div className="mt-5 border-t border-[#E2ECE9] pt-4 text-center text-xs text-[#526B66]">
              New to UPTIME?{' '}
              <Link to="/signup" className="font-bold text-[#D97706] hover:underline">
                Register as a Specialist →
              </Link>
            </div>
          </div>
        </div>
      </main>

      <footer className="mx-auto w-full max-w-5xl text-center font-mono text-[11px] text-[#6E8282]">
        UPTIME Field Network • Verified Technicians &amp; Safe 415V Operations
      </footer>
    </div>
  );
}
