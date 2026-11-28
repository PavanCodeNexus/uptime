import type { ButtonHTMLAttributes, InputHTMLAttributes, ReactNode } from 'react';

/** Small building blocks shared by every screen, styled with the UPTIME Figma design tokens. */

export function UptimeEmblem({
  size = 'md',
  accent = 'teal',
}: {
  size?: 'sm' | 'md' | 'lg' | 'xl';
  accent?: 'teal' | 'orange';
}) {
  const dims = {
    sm: 'w-8 h-8 rounded-lg',
    md: 'w-10 h-10 rounded-xl',
    lg: 'w-16 h-16 rounded-2xl',
    xl: 'w-24 h-24 rounded-3xl',
  }[size];
  const svgDims = {
    sm: 'w-6 h-6',
    md: 'w-8 h-8',
    lg: 'w-13 h-13',
    xl: 'w-20 h-20',
  }[size];
  const leafGreen = accent === 'orange' ? '#46B900' : '#46B900';

  return (
    <div
      className={`${dims} bg-[#05070B] flex items-center justify-center shadow-lg border border-slate-800/80 shrink-0 overflow-hidden`}
      aria-hidden="true"
    >
      <svg className={svgDims} viewBox="0 0 100 100" fill="none">
        <defs>
          <linearGradient id="uptimeUBlue" x1="15" y1="15" x2="85" y2="85" gradientUnits="userSpaceOnUse">
            <stop offset="0%" stopColor="#0096FF" />
            <stop offset="100%" stopColor="#1D4ED8" />
          </linearGradient>
          <linearGradient id="uptimeSwoosh" x1="8" y1="88" x2="82" y2="55" gradientUnits="userSpaceOnUse">
            <stop offset="0%" stopColor="#00B4FF" />
            <stop offset="100%" stopColor="#1E40AF" />
          </linearGradient>
        </defs>
        {/* Top-right mechanical gear teeth merged into U */}
        <path
          d="M52 14 L60 11 L65 18 L73 14 L79 22 L75 29 L84 32 L85 41 L78 45 L84 52 L80 60 L72 60 C72 74 59 83 45 83 C29 83 18 72 18 55 V25 H35 V54 C35 63 40 68 48 68 C57 68 64 60 64 49 C64 38 56 30 46 30 L42 18 Z"
          fill="url(#uptimeUBlue)"
        />
        {/* Inner dark-navy wrench silhouette */}
        <path
          d="M44 37 C39 37 36 41 37 46 C38 49 40 51 42 52 V65 H50 V52 C52 51 54 49 55 46 C56 41 53 37 48 37 L48 43 L44 43 Z"
          fill="#0B2545"
        />
        {/* Vibrant green inner crescent arc */}
        <path
          d="M53 30 C64 33 70 44 67 56 C65 63 60 68 53 71 C60 65 63 57 62 48 C61 40 58 34 53 30 Z"
          fill={leafGreen}
        />
        {/* Sweeping bright-blue bottom orbital swoosh */}
        <path
          d="M17 65 C7 73 8 86 22 89 C38 92 61 82 76 62 C61 76 41 83 25 81 C15 80 12 73 17 65 Z"
          fill="url(#uptimeSwoosh)"
        />
      </svg>
    </div>
  );
}

export function Button({
  variant = 'primary',
  loading,
  children,
  className = '',
  disabled,
  ...rest
}: ButtonHTMLAttributes<HTMLButtonElement> & {
  variant?: 'primary' | 'secondary' | 'ghost' | 'danger';
  loading?: boolean;
}) {
  const look =
    variant === 'primary'
      ? 'bg-slate-900 hover:bg-black text-white shadow-sm'
      : variant === 'danger'
        ? 'bg-rose-600 hover:bg-rose-700 text-white shadow-sm'
        : variant === 'secondary'
          ? 'border border-slate-200 bg-white hover:bg-slate-50 text-slate-800 shadow-xs'
          : 'text-slate-700 hover:bg-slate-100';
  return (
    <button
      type="button"
      {...rest}
      disabled={disabled || loading}
      className={`min-h-tap inline-flex items-center justify-center gap-2 rounded-xl px-4 py-2 text-xs sm:text-sm font-bold transition-all disabled:opacity-60 ${look} ${className}`}
    >
      {loading ? 'Please wait...' : children}
    </button>
  );
}

export function TextField({
  label,
  hint,
  error,
  id,
  className = '',
  ...rest
}: InputHTMLAttributes<HTMLInputElement> & { label: string; hint?: string; error?: string | null }) {
  const inputId = id ?? `f-${label.replace(/\W+/g, '-').toLowerCase()}`;
  return (
    <div className="flex flex-col gap-1.5">
      <label htmlFor={inputId} className="text-[11px] font-mono font-bold uppercase tracking-wider text-slate-500">
        {label}
      </label>
      <input
        id={inputId}
        {...rest}
        aria-invalid={error ? true : undefined}
        aria-describedby={error ? `${inputId}-err` : hint ? `${inputId}-hint` : undefined}
        className={`min-h-tap rounded-xl border bg-slate-50 px-3.5 text-sm font-medium text-slate-900 placeholder:text-slate-400 outline-none transition-all focus:bg-white focus:border-blue-600 focus:ring-2 focus:ring-blue-600/15 ${
          error ? 'border-rose-500 bg-rose-50/40' : 'border-slate-200'
        } ${className}`}
      />
      {error ? (
        <p id={`${inputId}-err`} className="text-xs font-semibold text-rose-600">
          {error}
        </p>
      ) : hint ? (
        <p id={`${inputId}-hint`} className="text-[11px] text-slate-500">
          {hint}
        </p>
      ) : null}
    </div>
  );
}

export function Notice({ tone = 'info', children }: { tone?: 'info' | 'warning' | 'danger' | 'success'; children: ReactNode }) {
  const look = {
    info: 'bg-blue-50 text-blue-900 border-blue-200',
    warning: 'bg-amber-50 text-amber-900 border-amber-200',
    danger: 'bg-rose-50 text-rose-900 border-rose-200',
    success: 'bg-emerald-50 text-emerald-900 border-emerald-200',
  }[tone];
  const icon = {
    info: 'fa-circle-info text-blue-600',
    warning: 'fa-triangle-exclamation text-amber-600',
    danger: 'fa-circle-exclamation text-rose-600',
    success: 'fa-circle-check text-emerald-600',
  }[tone];
  return (
    <div role={tone === 'danger' ? 'alert' : 'status'} className={`flex items-start gap-2.5 rounded-2xl border px-3.5 py-2.5 text-xs sm:text-sm font-medium ${look}`}>
      <i className={`fa-solid ${icon} mt-0.5 shrink-0`} aria-hidden="true"></i>
      <div className="min-w-0 flex-1">{children}</div>
    </div>
  );
}

export function BrandMark({ appName, accent = 'teal' }: { appName: string; accent?: 'teal' | 'orange' }) {
  return (
    <div className="flex items-center gap-3">
      <UptimeEmblem size="md" accent={accent} />
      <div>
        <p className="text-sm font-display font-black uppercase tracking-tight text-slate-900">UPTIME</p>
        <p className="text-[11px] font-mono font-semibold text-slate-500">{appName}</p>
      </div>
    </div>
  );
}
