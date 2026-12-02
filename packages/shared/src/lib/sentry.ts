interface ParsedDsn {
  storeUrl: string;
  publicKey: string;
}

let activeDsn: ParsedDsn | null = null;
let activeApp = 'uptime-web';
let listenersInstalled = false;

function parseDsn(dsn: string): ParsedDsn | null {
  try {
    const url = new URL(dsn.trim());
    const publicKey = url.username;
    const projectId = url.pathname.replace(/^\/+/, '').split('/')[0];
    if (!publicKey || !projectId) return null;
    return {
      publicKey,
      storeUrl: `${url.protocol}//${url.host}/api/${projectId}/store/?sentry_key=${encodeURIComponent(publicKey)}&sentry_version=7`,
    };
  } catch {
    return null;
  }
}

export function captureSentryException(error: unknown, tags?: Record<string, string>): void {
  if (!activeDsn || typeof fetch === 'undefined') return;
  const err = error instanceof Error ? error : new Error(typeof error === 'string' ? error : 'Unknown web error');
  const payload = {
    event_id: crypto.randomUUID ? crypto.randomUUID().replace(/-/g, '') : `${Date.now()}`,
    timestamp: new Date().toISOString(),
    platform: 'javascript',
    level: 'error',
    logger: activeApp,
    environment: import.meta.env.MODE || 'production',
    release: `${activeApp}@1.0.0`,
    tags: { app: activeApp, ...(tags ?? {}) },
    exception: {
      values: [
        {
          type: err.name || 'Error',
          value: err.message || 'Unhandled exception',
        },
      ],
    },
    request: typeof window !== 'undefined' ? { url: window.location.href } : undefined,
  };

  void fetch(activeDsn.storeUrl, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
    keepalive: true,
  }).catch(() => {
    // Telemetry errors must never disrupt the user experience
  });
}

export function initSentry(dsn: string | undefined, appName: string): boolean {
  activeApp = appName;
  if (!dsn || !dsn.trim()) return false;
  const parsed = parseDsn(dsn);
  if (!parsed) return false;
  activeDsn = parsed;

  if (!listenersInstalled && typeof window !== 'undefined') {
    listenersInstalled = true;
    window.addEventListener('error', (event) => {
      captureSentryException(event.error ?? event.message, { mechanism: 'window.onerror' });
    });
    window.addEventListener('unhandledrejection', (event) => {
      captureSentryException(event.reason, { mechanism: 'unhandledrejection' });
    });
  }
  return true;
}
