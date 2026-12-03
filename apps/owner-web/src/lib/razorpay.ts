import { paymentsApi, type Payment, type UserDTO } from '@uptime/shared';
import { http } from './api';

declare global {
  interface Window {
    Razorpay?: new (options: RazorpayOptions) => {
      open: () => void;
      on: (event: string, handler: (res: { error?: { description?: string } }) => void) => void;
    };
  }
}

interface RazorpaySuccessPayload {
  razorpay_payment_id: string;
  razorpay_order_id: string;
  razorpay_signature: string;
}

interface RazorpayOptions {
  key: string;
  amount: number;
  currency: string;
  name: string;
  description: string;
  order_id: string;
  prefill?: {
    name?: string;
    email?: string;
    contact?: string;
  };
  theme?: { color: string };
  handler: (response: RazorpaySuccessPayload) => void;
  modal?: { ondismiss?: () => void };
}

export interface CheckoutParams {
  amountInr: number;
  description: string;
  purpose: 'JOB_ESCROW' | 'SPARES_ORDER' | 'WALLET_TOPUP' | 'VIDEO_CONSULT';
  jobId?: number | null;
  user?: UserDTO | null;
}

export interface CheckoutResult {
  payment: Payment;
  mode: 'RAZORPAY_TEST' | 'RAZORPAY_LIVE' | 'FALLBACK_TEST' | string;
}

function loadRazorpaySdk(): Promise<void> {
  if (typeof window === 'undefined') return Promise.reject(new Error('Browser window unavailable.'));
  if (window.Razorpay) return Promise.resolve();

  return new Promise((resolve, reject) => {
    const timer = window.setTimeout(
      () => reject(new Error('Timed out loading Razorpay Checkout SDK. Please refresh and try again.')),
      12000,
    );
    const done = (fn: () => void) => {
      window.clearTimeout(timer);
      fn();
    };
    const existing = document.querySelector<HTMLScriptElement>('script[src="https://checkout.razorpay.com/v1/checkout.js"]');
    if (existing) {
      if (existing.dataset.rzpFailed === '1') {
        existing.remove();
      } else {
        existing.addEventListener('load', () => done(resolve), { once: true });
        existing.addEventListener(
          'error',
          () => {
            existing.dataset.rzpFailed = '1';
            done(() => reject(new Error('Failed to load Razorpay Checkout SDK.')));
          },
          { once: true },
        );
        return;
      }
    }
    const script = document.createElement('script');
    script.src = 'https://checkout.razorpay.com/v1/checkout.js';
    script.async = true;
    script.onload = () => done(resolve);
    script.onerror = () => {
      script.dataset.rzpFailed = '1';
      done(() => reject(new Error('Failed to load Razorpay Checkout SDK.')));
    };
    document.head.appendChild(script);
  });
}

interface PendingRazorpayProof {
  orderId: string;
  paymentId: string;
  signature: string;
  amountInr: number;
  purpose: CheckoutParams['purpose'];
  jobId: number | null;
  mode: CheckoutResult['mode'];
  createdAt: number;
}

const PENDING_RZP_STORAGE_KEY = 'uptime_pending_rzp_verify';
const PENDING_RZP_TTL_MS = 30 * 60 * 1000;

function readPendingVerification(params: CheckoutParams): PendingRazorpayProof | null {
  if (typeof window === 'undefined') return null;
  try {
    const raw = window.sessionStorage.getItem(PENDING_RZP_STORAGE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as Partial<PendingRazorpayProof>;
    if (!parsed.orderId || !parsed.paymentId || !parsed.signature || typeof parsed.createdAt !== 'number') {
      window.sessionStorage.removeItem(PENDING_RZP_STORAGE_KEY);
      return null;
    }
    if (Date.now() - parsed.createdAt > PENDING_RZP_TTL_MS) {
      window.sessionStorage.removeItem(PENDING_RZP_STORAGE_KEY);
      return null;
    }
    const targetJobId = params.jobId ?? null;
    if (
      parsed.purpose === params.purpose &&
      Math.abs((parsed.amountInr ?? 0) - params.amountInr) < 0.01 &&
      (parsed.jobId ?? null) === targetJobId
    ) {
      return parsed as PendingRazorpayProof;
    }
    return null;
  } catch {
    return null;
  }
}

function savePendingVerification(proof: PendingRazorpayProof): void {
  if (typeof window === 'undefined') return;
  try {
    window.sessionStorage.setItem(PENDING_RZP_STORAGE_KEY, JSON.stringify(proof));
  } catch {
    // Ignore storage quota errors
  }
}

function clearPendingVerification(): void {
  if (typeof window === 'undefined') return;
  try {
    window.sessionStorage.removeItem(PENDING_RZP_STORAGE_KEY);
  } catch {
    // Ignore storage errors
  }
}

function isTerminalVerifyRejection(err: unknown): boolean {
  const status = (err as { response?: { status?: number } })?.response?.status;
  return typeof status === 'number' && status >= 400 && status < 500 && status !== 408 && status !== 429;
}

/**
 * End-to-end Razorpay Checkout flow:
 * 1. Recovers any pending captured payment proof before creating a new order to prevent double charging.
 * 2. Creates a signed Razorpay Order via Spring Boot `POST /api/v1/payments/create-order`.
 * 3. Opens Razorpay Checkout popup while preserving in-modal retry on `payment.failed`.
 * 4. Persists `{ orderId, paymentId, signature }` before calling `POST /api/v1/payments/verify`.
 */
export async function runRazorpayCheckout(params: CheckoutParams): Promise<CheckoutResult> {
  const pending = readPendingVerification(params);
  if (pending) {
    try {
      const recovered = await paymentsApi.verify(http, pending.orderId, pending.paymentId, pending.signature);
      clearPendingVerification();
      return { payment: recovered, mode: pending.mode };
    } catch (err) {
      if (isTerminalVerifyRejection(err)) {
        clearPendingVerification();
      } else {
        throw new Error(
          'Your previous payment was captured but verification timed out. Click Pay again to finish verification without being charged twice.',
        );
      }
    }
  }

  const order = await paymentsApi.createOrder(http, params.jobId ?? null, params.amountInr, params.purpose);
  if (!order.razorpayOrderId) {
    throw new Error('Server did not return a Razorpay order ID. Please try again.');
  }

  const keyId = order.razorpayKeyId || (import.meta.env.VITE_RAZORPAY_KEY_ID as string | undefined) || '';
  const isRealOrder = !order.razorpayOrderId.startsWith('order_test_') && keyId.startsWith('rzp_');

  if (!isRealOrder) {
    if (import.meta.env.PROD) {
      throw new Error('Razorpay payment gateway is temporarily unavailable. Please retry in a moment.');
    }
    const verified = await paymentsApi.verify(http, order.razorpayOrderId);
    return { payment: verified, mode: order.checkoutMode ?? 'FALLBACK_TEST' };
  }

  await loadRazorpaySdk();
  if (!window.Razorpay) {
    throw new Error('Razorpay Checkout SDK could not initialize in this browser.');
  }

  const rzpPayload = await new Promise<RazorpaySuccessPayload>((resolve, reject) => {
    let settled = false;
    let lastFailureReason: string | null = null;

    const rzp = new window.Razorpay!({
      key: keyId,
      amount: Math.round(params.amountInr * 100),
      currency: 'INR',
      name: 'UPTIME Escrow',
      description: params.description,
      order_id: order.razorpayOrderId!,
      prefill: {
        name: params.user?.fullName ?? '',
        email: params.user?.email ?? '',
        contact: params.user?.phone ? `+91${params.user.phone.replace(/\D/g, '').slice(-10)}` : '',
      },
      theme: { color: '#0D9488' },
      handler: (response) => {
        if (settled) return;
        settled = true;
        resolve(response);
      },
      modal: {
        ondismiss: () => {
          if (settled) return;
          settled = true;
          reject(new Error(lastFailureReason || 'Payment cancelled before completion.'));
        },
      },
    });
    // Do NOT reject on retryable `payment.failed` — Razorpay allows in-modal retries.
    // Record the last error so `modal.ondismiss` surfaces it if the user closes without retrying.
    rzp.on('payment.failed', (err) => {
      lastFailureReason = err.error?.description || 'Razorpay payment failed. Please try another method.';
    });
    rzp.open();
  });

  const checkoutMode = order.checkoutMode ?? 'RAZORPAY_TEST';
  savePendingVerification({
    orderId: rzpPayload.razorpay_order_id,
    paymentId: rzpPayload.razorpay_payment_id,
    signature: rzpPayload.razorpay_signature,
    amountInr: params.amountInr,
    purpose: params.purpose,
    jobId: params.jobId ?? null,
    mode: checkoutMode,
    createdAt: Date.now(),
  });

  try {
    const verified = await paymentsApi.verify(
      http,
      rzpPayload.razorpay_order_id,
      rzpPayload.razorpay_payment_id,
      rzpPayload.razorpay_signature,
    );
    clearPendingVerification();
    return { payment: verified, mode: checkoutMode };
  } catch (err) {
    if (isTerminalVerifyRejection(err)) {
      clearPendingVerification();
      throw err;
    }
    throw new Error(
      'Payment succeeded at Razorpay, but server verification was interrupted. Click Pay again to retry verification safely without paying twice.',
    );
  }
}
