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

/**
 * End-to-end Razorpay Checkout flow:
 * 1. Creates a signed Razorpay Order via Spring Boot `POST /api/v1/payments/create-order`.
 * 2. When live/test Razorpay credentials are configured on Render, opens the official
 *    Razorpay Checkout popup (UPI, Cards, NetBanking, Wallets).
 * 3. Sends `razorpay_order_id`, `razorpay_payment_id`, and `razorpay_signature` to
 *    `POST /api/v1/payments/verify` for HMAC-SHA256 verification.
 */
export async function runRazorpayCheckout(params: CheckoutParams): Promise<CheckoutResult> {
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
      handler: (response) => resolve(response),
      modal: {
        ondismiss: () => reject(new Error('Payment cancelled before completion.')),
      },
    });
    rzp.on('payment.failed', (err) => {
      reject(new Error(err.error?.description || 'Razorpay payment failed. Please try another method.'));
    });
    rzp.open();
  });

  const verified = await paymentsApi.verify(
    http,
    rzpPayload.razorpay_order_id,
    rzpPayload.razorpay_payment_id,
    rzpPayload.razorpay_signature,
  );
  return { payment: verified, mode: order.checkoutMode ?? 'RAZORPAY_TEST' };
}
