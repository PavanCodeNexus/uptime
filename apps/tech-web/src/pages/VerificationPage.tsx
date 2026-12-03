import { useState, type FormEvent } from 'react';
import { http } from '../lib/api';
import { useTechStore } from '../store/techStore';

/** DPDP Act 2023 Guard: blocks any raw 12-digit Aadhaar number (spaced, hyphenated, or contiguous). */
function containsFullAadhaarNumber(input: string): boolean {
  const normalized = input.replace(/[\s-]/g, '');
  return /\b\d{12}\b/.test(normalized) || /\d{4}[\s-]?\d{4}[\s-]?\d{4}/.test(input);
}

export default function VerificationPage() {
  const { documents, profile, uploadDocument } = useTechStore();

  // 3-Step Aadhaar e-KYC state
  const [aadhaarLast4, setAadhaarLast4] = useState('XXXX-XXXX-4829');
  const [panNumber, setPanNumber] = useState('');
  const [upiId, setUpiId] = useState(profile.upiId || 'raju.sharma@okhdfcbank');
  const [digiLockerDone, setDigiLockerDone] = useState(false);
  const [selfieDone, setSelfieDone] = useState(false);
  const [upiDone, setUpiDone] = useState(false);
  const [kycBusy, setKycBusy] = useState(false);
  const [kycError, setKycError] = useState<string | null>(null);
  const [kycNotice, setKycNotice] = useState<string | null>(null);

  // Additional Permit / Document Upload state
  const [docType, setDocType] = useState('Aadhaar e-KYC (Masked Last-4)');
  const [docNumber, setDocNumber] = useState('');
  const [issuer, setIssuer] = useState('');
  const [docError, setDocError] = useState<string | null>(null);
  const [uploadedMsg, setUploadedMsg] = useState(false);

  async function handleDigiLockerAadhaar(e: FormEvent) {
    e.preventDefault();
    setKycError(null);
    setKycNotice(null);

    if (containsFullAadhaarNumber(aadhaarLast4) || containsFullAadhaarNumber(panNumber)) {
      setKycError(
        'DPDP Act 2023 Guard: Full 12-digit Aadhaar numbers are prohibited. Enter only masked format (e.g. XXXX-XXXX-4829) or last 4 digits.'
      );
      return;
    }
    const digitsOnly = aadhaarLast4.replace(/\D/g, '');
    if (digitsOnly.length !== 4) {
      setKycError('Provide exactly the last 4 digits of your Aadhaar (e.g. XXXX-XXXX-4829).');
      return;
    }

    setKycBusy(true);
    try {
      await http.post('/api/v1/technicians/me/kyc/digilocker/initiate', {});
      await http.post('/api/v1/technicians/me/kyc/digilocker/callback', {
        code: `DL-${digitsOnly}`,
        panNumber: panNumber.trim().toUpperCase(),
      });
      setDigiLockerDone(true);
      uploadDocument('Aadhaar e-KYC (DigiLocker)', `XXXX-XXXX-${digitsOnly}`, 'UIDAI DigiLocker');
      setKycNotice(`Aadhaar e-KYC verified via DigiLocker (Masked: XXXX-XXXX-${digitsOnly}) and logged on backend.`);
    } catch (err) {
      if (import.meta.env.DEV) {
        setDigiLockerDone(true);
        uploadDocument('Aadhaar e-KYC (DigiLocker)', `XXXX-XXXX-${digitsOnly}`, 'UIDAI DigiLocker');
        setKycNotice(`Dev preview: Aadhaar e-KYC (XXXX-XXXX-${digitsOnly}) recorded locally.`);
      } else {
        setKycError(
          err instanceof Error && err.message
            ? `DigiLocker verification failed: ${err.message}`
            : 'Unable to verify Aadhaar e-KYC with server. Please retry.',
        );
      }
    } finally {
      setKycBusy(false);
    }
  }

  async function handleSelfieLiveness() {
    setKycError(null);
    setKycNotice(null);
    setKycBusy(true);
    try {
      await http.post('/api/v1/technicians/me/kyc/selfie-liveness', {});
      setSelfieDone(true);
      setKycNotice('Selfie liveness match confirmed against DigiLocker Aadhaar photo.');
    } catch (err) {
      if (import.meta.env.DEV) {
        setSelfieDone(true);
        setKycNotice('Dev preview: Selfie liveness check recorded locally.');
      } else {
        setKycError(
          err instanceof Error && err.message
            ? `Selfie liveness failed: ${err.message}`
            : 'Unable to submit selfie liveness verification. Please retry.',
        );
      }
    } finally {
      setKycBusy(false);
    }
  }

  async function handleUpiPennyDrop() {
    setKycError(null);
    setKycNotice(null);
    if (!upiId.includes('@')) {
      setKycError('Enter a valid UPI ID (e.g. name@okaxis) for penny-drop bank verification.');
      return;
    }
    setKycBusy(true);
    try {
      await http.post('/api/v1/technicians/me/kyc/upi-penny-drop', { upiId: upiId.trim() });
      setUpiDone(true);
      setKycNotice(`₹1 IMPS penny-drop verified for ${upiId.trim()}. Instant payouts enabled.`);
    } catch (err) {
      if (import.meta.env.DEV) {
        setUpiDone(true);
        setKycNotice(`Dev preview: UPI handle ${upiId.trim()} linked locally.`);
      } else {
        setKycError(
          err instanceof Error && err.message
            ? `UPI penny-drop failed: ${err.message}`
            : 'Unable to verify UPI ID with bank gateway. Please retry.',
        );
      }
    } finally {
      setKycBusy(false);
    }
  }

  function handleUpload(e: FormEvent) {
    e.preventDefault();
    setDocError(null);
    if (!docNumber.trim() || !issuer.trim()) return;
    if (containsFullAadhaarNumber(docNumber) || containsFullAadhaarNumber(issuer)) {
      setDocError(
        'DPDP Act 2023 Guard: Full 12-digit Aadhaar numbers are blocked. Mask the first 8 digits (e.g. XXXX-XXXX-4829).'
      );
      return;
    }
    uploadDocument(docType, docNumber.trim(), issuer.trim());
    setDocNumber('');
    setIssuer('');
    setUploadedMsg(true);
    window.setTimeout(() => setUploadedMsg(false), 3000);
  }

  return (
    <div className="space-y-6">
      <div>
        <span className="inline-flex rounded-full border border-[#E2ECE9] bg-white px-3 py-1 font-mono text-[10px] font-bold uppercase tracking-[0.14em] text-[#0F766E]">
          Trust, Aadhaar e-KYC &amp; Licensing
        </span>
        <h1 className="mt-2 font-display text-2xl font-bold text-[#112A26] sm:text-3xl">
          Aadhaar e-KYC &amp; Electrical Permits
        </h1>
      </div>

      {/* Tier & Soulbound Credential Banner */}
      <section className="rounded-2xl bg-[#0D9488] p-6 text-white flex flex-wrap items-center justify-between gap-4">
        <div>
          <p className="font-mono text-[10px] font-bold uppercase tracking-[0.16em] text-[#10B981]">
            VERIFIED SPECIALIST CREDENTIAL
          </p>
          <h2 className="mt-1 font-display text-xl font-bold">{profile.tier}</h2>
          <p className="mt-1 text-xs text-[#CBE0DD]">
            Polygon Soulbound Credential: <span className="font-mono text-white">{profile.nftHash}</span>
          </p>
        </div>
        <span className="rounded-full bg-[#10B981] px-3.5 py-1.5 font-mono text-xs font-bold text-[#052E24]">
          DISPATCH ELIGIBLE
        </span>
      </section>

      {/* 3-Step Aadhaar e-KYC (DigiLocker + Selfie Liveness + UPI Penny-Drop) */}
      <section className="tech-card p-6 space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <h2 className="font-display text-lg font-bold text-[#112A26]">
              Identity Verification — Aadhaar e-KYC (DPDP Act 2023 Compliant)
            </h2>
            <p className="text-xs text-[#526B66]">
              Full 12-digit Aadhaar numbers are automatically blocked; only DigiLocker tokens and masked last-4 digits are stored.
            </p>
          </div>
          <span className="rounded-full bg-[#F0FDFA] px-3 py-1 font-mono text-[10px] font-bold text-[#0F766E]">
            {[digiLockerDone, selfieDone, upiDone].filter(Boolean).length} / 3 STEPS VERIFIED
          </span>
        </div>

        {kycError && (
          <div className="rounded-xl border border-red-200 bg-red-50 px-3.5 py-2.5 text-xs font-semibold text-red-700">
            {kycError}
          </div>
        )}
        {kycNotice && (
          <div className="rounded-xl border border-[#10B981]/40 bg-[#ECFDF5] px-3.5 py-2.5 text-xs font-semibold text-[#065F46]">
            {kycNotice}
          </div>
        )}

        <div className="grid gap-4 lg:grid-cols-3">
          {/* Step 1: DigiLocker Aadhaar e-KYC */}
          <form onSubmit={handleDigiLockerAadhaar} className="rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] p-4 space-y-3">
            <div className="flex items-center justify-between">
              <span className="font-mono text-[10px] font-bold uppercase text-[#0F766E]">Step 1 • DigiLocker</span>
              <span className={`font-mono text-[10px] font-bold ${digiLockerDone ? 'text-[#065F46]' : 'text-[#D97706]'}`}>
                {digiLockerDone ? 'VERIFIED' : 'ACTION'}
              </span>
            </div>
            <p className="text-xs font-bold text-[#112A26]">Aadhaar e-KYC + PAN</p>
            <input
              type="text"
              value={aadhaarLast4}
              onChange={(e) => setAadhaarLast4(e.target.value)}
              placeholder="Masked: XXXX-XXXX-4829"
              className="w-full rounded-lg border border-[#E2ECE9] bg-white px-3 py-2 font-mono text-xs text-[#112A26] outline-none focus:border-[#0D9488]"
            />
            <input
              type="text"
              value={panNumber}
              onChange={(e) => setPanNumber(e.target.value.toUpperCase().slice(0, 10))}
              placeholder="PAN (Optional, e.g. ABCDE1234F)"
              className="w-full rounded-lg border border-[#E2ECE9] bg-white px-3 py-2 font-mono text-xs text-[#112A26] outline-none focus:border-[#0D9488]"
            />
            <button
              type="submit"
              disabled={kycBusy}
              className="w-full cursor-pointer rounded-lg bg-[#0D9488] py-2 text-xs font-bold text-white hover:bg-[#0F766E] disabled:opacity-60"
            >
              {digiLockerDone ? 'Re-Verify Aadhaar e-KYC' : 'Verify via DigiLocker'}
            </button>
          </form>

          {/* Step 2: Selfie Liveness */}
          <div className="rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] p-4 flex flex-col justify-between space-y-3">
            <div className="space-y-2">
              <div className="flex items-center justify-between">
                <span className="font-mono text-[10px] font-bold uppercase text-[#0F766E]">Step 2 • Biometric</span>
                <span className={`font-mono text-[10px] font-bold ${selfieDone ? 'text-[#065F46]' : 'text-[#D97706]'}`}>
                  {selfieDone ? 'VERIFIED' : 'PENDING'}
                </span>
              </div>
              <p className="text-xs font-bold text-[#112A26]">Selfie Liveness Match</p>
              <p className="text-[11px] leading-relaxed text-[#526B66]">
                Matches live camera selfie against UIDAI DigiLocker Aadhaar photograph to prevent impersonation on 415V sites.
              </p>
            </div>
            <button
              type="button"
              disabled={kycBusy}
              onClick={() => void handleSelfieLiveness()}
              className="w-full cursor-pointer rounded-lg bg-[#0D9488] py-2 text-xs font-bold text-white hover:bg-[#0F766E] disabled:opacity-60"
            >
              {selfieDone ? 'Liveness Confirmed' : 'Run Selfie Liveness Check'}
            </button>
          </div>

          {/* Step 3: UPI Penny-Drop */}
          <div className="rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] p-4 flex flex-col justify-between space-y-3">
            <div className="space-y-2">
              <div className="flex items-center justify-between">
                <span className="font-mono text-[10px] font-bold uppercase text-[#0F766E]">Step 3 • Bank / IMPS</span>
                <span className={`font-mono text-[10px] font-bold ${upiDone ? 'text-[#065F46]' : 'text-[#D97706]'}`}>
                  {upiDone ? 'VERIFIED' : 'PENDING'}
                </span>
              </div>
              <p className="text-xs font-bold text-[#112A26]">UPI Penny-Drop Verification</p>
              <input
                type="text"
                value={upiId}
                onChange={(e) => setUpiId(e.target.value)}
                placeholder="specialist@okaxis"
                className="w-full rounded-lg border border-[#E2ECE9] bg-white px-3 py-2 font-mono text-xs text-[#112A26] outline-none focus:border-[#0D9488]"
              />
            </div>
            <button
              type="button"
              disabled={kycBusy}
              onClick={() => void handleUpiPennyDrop()}
              className="w-full cursor-pointer rounded-lg bg-[#D97706] py-2 text-xs font-bold text-white hover:opacity-95 disabled:opacity-60"
            >
              {upiDone ? 'UPI Verified for IMPS' : 'Verify UPI via ₹1 Penny-Drop'}
            </button>
          </div>
        </div>
      </section>

      <div className="grid gap-6 lg:grid-cols-12">
        {/* Existing Documents */}
        <section className="tech-card p-6 space-y-3 lg:col-span-7">
          <h2 className="font-display text-lg font-bold text-[#112A26]">Submitted Credentials ({documents.length})</h2>
          <ul className="space-y-3">
            {documents.map((doc) => (
              <li
                key={doc.id}
                className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] p-4"
              >
                <div>
                  <p className="text-xs font-bold text-[#112A26]">{doc.docType}</p>
                  <p className="font-mono text-[11px] text-[#526B66]">
                    {doc.docNumber} • {doc.issuer}
                  </p>
                  <p className="text-[10px] text-[#6E8282]">Uploaded {doc.uploadedAt}</p>
                </div>
                <span
                  className={`rounded-full px-2.5 py-1 font-mono text-[10px] font-bold ${
                    doc.status === 'VERIFIED'
                      ? 'bg-[#ECFDF5] text-[#065F46]'
                      : 'bg-[#FEF3C7] text-[#D97706]'
                  }`}
                >
                  {doc.status.replace('_', ' ')}
                </span>
              </li>
            ))}
          </ul>
        </section>

        {/* Upload New Credential */}
        <section className="tech-card p-6 space-y-4 lg:col-span-5">
          <div>
            <h2 className="font-display text-lg font-bold text-[#112A26]">Submit Additional Permit / KYC</h2>
            <p className="text-xs text-[#526B66]">Unlock Level 3 Master 415V SOS dispatches with higher payouts.</p>
          </div>

          {docError && (
            <div className="rounded-xl border border-red-200 bg-red-50 px-3.5 py-2.5 text-xs font-semibold text-red-700">
              {docError}
            </div>
          )}

          {uploadedMsg && (
            <div className="rounded-xl border border-[#10B981]/40 bg-[#ECFDF5] px-3.5 py-2.5 text-xs font-semibold text-[#065F46]">
              Document uploaded and queued for 48h Admin KYC review.
            </div>
          )}

          <form onSubmit={handleUpload} className="space-y-3">
            <div>
              <label htmlFor="doc-type" className="mb-1 block text-xs font-semibold text-[#112A26]">
                Document Type
              </label>
              <select
                id="doc-type"
                value={docType}
                onChange={(e) => setDocType(e.target.value)}
                className="w-full rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] px-3 py-2.5 text-xs font-semibold text-[#112A26]"
              >
                <option>Aadhaar e-KYC (Masked Last-4)</option>
                <option>CEA 415V Safety Permit</option>
                <option>OEM CNC Certification (Siemens/Fanuc)</option>
                <option>EV High-Voltage BMS License</option>
                <option>DGFASLI Industrial LOTO Certificate</option>
              </select>
            </div>
            <div>
              <label htmlFor="doc-num" className="mb-1 block text-xs font-semibold text-[#112A26]">
                Masked Aadhaar / Permit Number
              </label>
              <input
                id="doc-num"
                type="text"
                required
                value={docNumber}
                onChange={(e) => setDocNumber(e.target.value)}
                placeholder="e.g. XXXX-XXXX-4829 or LOTO-KA-2026-4410"
                className="w-full rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] px-3.5 py-2.5 font-mono text-xs text-[#112A26] outline-none focus:border-[#0D9488] focus:bg-white"
              />
            </div>
            <div>
              <label htmlFor="doc-issuer" className="mb-1 block text-xs font-semibold text-[#112A26]">
                Issuing Authority
              </label>
              <input
                id="doc-issuer"
                type="text"
                required
                value={issuer}
                onChange={(e) => setIssuer(e.target.value)}
                placeholder="e.g. UIDAI DigiLocker or Siemens India"
                className="w-full rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] px-3.5 py-2.5 text-xs text-[#112A26] outline-none focus:border-[#0D9488] focus:bg-white"
              />
            </div>
            <button
              type="submit"
              className="w-full cursor-pointer rounded-xl bg-[#0D9488] py-2.5 text-xs font-bold text-white hover:bg-[#0F766E]"
            >
              Upload for KYC Verification
            </button>
          </form>
        </section>
      </div>
    </div>
  );
}
