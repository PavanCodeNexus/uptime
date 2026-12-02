import { UptimeEmblem, useAuth } from '@uptime/shared';
import { useEffect, useState, type ReactNode } from 'react';
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom';
import { useTechStore } from '../store/techStore';

const COLLAPSE_KEY = 'uptime.tech.sidebar.collapsed';

function TechIcon({ name }: { name: 'cockpit' | 'jobs' | 'earnings' | 'kyc' | 'profile' }) {
  const cls = 'h-[18px] w-[18px] flex-shrink-0';
  switch (name) {
    case 'cockpit':
      return (
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9" strokeLinecap="round" strokeLinejoin="round" className={cls}>
          <rect x="3" y="3" width="7" height="9" rx="1.5" />
          <rect x="14" y="3" width="7" height="5" rx="1.5" />
          <rect x="14" y="12" width="7" height="9" rx="1.5" />
          <rect x="3" y="16" width="7" height="5" rx="1.5" />
        </svg>
      );
    case 'jobs':
      return (
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9" strokeLinecap="round" strokeLinejoin="round" className={cls}>
          <path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z" />
        </svg>
      );
    case 'earnings':
      return (
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9" strokeLinecap="round" strokeLinejoin="round" className={cls}>
          <path d="M21 12V7H5a2 2 0 0 1 0-4h14v4" />
          <path d="M3 5v14a2 2 0 0 0 2 2h16v-5" />
          <path d="M18 12a2 2 0 0 0 0 4h4v-4z" />
        </svg>
      );
    case 'kyc':
      return (
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9" strokeLinecap="round" strokeLinejoin="round" className={cls}>
          <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
          <path d="M9 12l2 2 4-4" />
        </svg>
      );
    case 'profile':
      return (
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9" strokeLinecap="round" strokeLinejoin="round" className={cls}>
          <circle cx="12" cy="8" r="4" />
          <path d="M4 20a8 8 0 0 1 16 0" />
        </svg>
      );
  }
}

export function TechLayout({ children }: { children?: ReactNode }) {
  const { session, user } = useAuth();
  const { online, toggleOnline, shiftHours, jobs, availableBalanceInr, profile } = useTechStore();
  const [mobileOpen, setMobileOpen] = useState(false);
  const [collapsed, setCollapsed] = useState<boolean>(() => {
    try {
      return window.localStorage.getItem(COLLAPSE_KEY) === 'true';
    } catch {
      return false;
    }
  });

  const location = useLocation();
  const navigate = useNavigate();

  useEffect(() => {
    try {
      window.localStorage.setItem(COLLAPSE_KEY, String(collapsed));
    } catch {
      // ignore storage errors
    }
  }, [collapsed]);

  const incomingCount = jobs.filter((j) => j.status === 'INCOMING').length;
  const activeCount = jobs.filter((j) => j.status === 'ACCEPTED' || j.status === 'ARRIVED' || j.status === 'IN_PROGRESS').length;

  const navItems: Array<{
    to: string;
    label: string;
    icon: 'cockpit' | 'jobs' | 'earnings' | 'kyc' | 'profile';
    badge?: number;
  }> = [
    { to: '/dashboard', label: 'Dispatch Cockpit', icon: 'cockpit' },
    { to: '/jobs', label: 'Jobs & Radar', icon: 'jobs', badge: incomingCount + activeCount || undefined },
    { to: '/earnings', label: 'Earnings & IMPS', icon: 'earnings' },
    { to: '/verification', label: 'KYC & Permits', icon: 'kyc' },
    { to: '/profile', label: 'Skills & Profile', icon: 'profile' },
  ];

  async function handleSignOut() {
    await session.logout();
    navigate('/', { replace: true });
  }

  return (
    <div className="flex min-h-screen bg-[#F7FAF9] text-[#112A26]">
      {/* Mobile Backdrop */}
      {mobileOpen && (
        <div
          className="fixed inset-0 z-40 bg-[#0F766E]/20 backdrop-blur-[2px] lg:hidden"
          onClick={() => setMobileOpen(false)}
        />
      )}

      {/* Pure Crisp White Collapsible Sidebar (Matches Owner Web) */}
      <aside
        className={`${
          mobileOpen ? 'fixed inset-y-0 left-0 z-50 flex w-64 shadow-2xl' : 'hidden'
        } lg:sticky lg:top-0 lg:flex lg:h-screen flex-shrink-0 flex-col justify-between border-r border-[#E2ECE9] bg-white text-[#112A26] transition-all duration-300 ease-out ${
          collapsed ? 'lg:w-[76px]' : 'lg:w-64'
        }`}
      >
        <div>
          {/* Brand Header */}
          <div className={`flex items-center border-b border-[#E2ECE9] py-5 ${collapsed ? 'lg:justify-center lg:px-2 px-5 justify-between' : 'justify-between px-5'}`}>
            <Link to="/dashboard" onClick={() => setMobileOpen(false)} className="flex items-center gap-3">
              <UptimeEmblem size="md" />
              <div className={collapsed ? 'lg:hidden' : ''}>
                <div className="font-display text-base font-black tracking-tight text-[#112A26]">UPTIME</div>
                <div className="text-[11px] font-semibold text-[#0D9488]">Field Specialist</div>
              </div>
            </Link>
            <button
              type="button"
              onClick={() => setMobileOpen(false)}
              aria-label="Close navigation"
              className="rounded-lg p-1.5 text-[#526B66] hover:bg-[#F0FDFA] lg:hidden"
            >
              ✕
            </button>
          </div>

          {/* Navigation Links */}
          <nav className={`space-y-1.5 py-5 ${collapsed ? 'lg:px-2.5 px-3' : 'px-3'}`} aria-label="Specialist Navigation">
            {!collapsed && (
              <p className="px-3 pb-1.5 font-mono text-[10px] font-bold uppercase tracking-[0.14em] text-[#7A948E]">
                Workstation
              </p>
            )}
            {navItems.map((item) => (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.to === '/dashboard'}
                title={collapsed ? item.label : undefined}
                onClick={() => setMobileOpen(false)}
                className={({ isActive }) =>
                  `group relative flex items-center rounded-xl text-[13px] font-semibold transition-all duration-150 ${
                    collapsed ? 'lg:justify-center lg:px-0 py-2.5 px-3.5 justify-between' : 'justify-between px-3.5 py-2.5'
                  } ${
                    isActive
                      ? 'bg-[#E6FAF7] text-[#0F766E] ring-1 ring-[#99F6E4] shadow-2xs'
                      : 'text-[#4B635E] hover:bg-[#F3F8F7] hover:text-[#112A26]'
                  }`
                }
              >
                <span className={`flex items-center ${collapsed ? 'lg:justify-center gap-3' : 'gap-3'}`}>
                  <TechIcon name={item.icon} />
                  <span className={collapsed ? 'lg:hidden' : ''}>{item.label}</span>
                </span>
                {item.badge !== undefined && (
                  <span
                    className={`rounded-full bg-[#D97706] font-mono text-[10px] font-bold text-white ${
                      collapsed
                        ? 'lg:absolute lg:right-1.5 lg:top-1 lg:flex lg:h-4 lg:min-w-[16px] lg:items-center lg:justify-center lg:px-1 px-2 py-0.5'
                        : 'px-2 py-0.5'
                    }`}
                  >
                    {item.badge}
                  </span>
                )}

                {collapsed && (
                  <span className="pointer-events-none hidden lg:block absolute left-full ml-3 z-50 whitespace-nowrap rounded-lg bg-[#0F766E] px-2.5 py-1.5 text-[11px] font-semibold text-white shadow-lg opacity-0 -translate-x-1 transition-all duration-150 group-hover:opacity-100 group-hover:translate-x-0">
                    {item.label}
                  </span>
                )}
              </NavLink>
            ))}
          </nav>
        </div>

        {/* Bottom Shift Fatigue Card & Collapse Toggle */}
        <div className={`space-y-2.5 border-t border-[#E2ECE9] ${collapsed ? 'lg:p-2.5 p-4' : 'p-4'}`}>
          <div className={`rounded-xl border border-[#CCFBF1] bg-[#F0FDFA] p-3 ${collapsed ? 'lg:hidden' : ''}`}>
            <div className="flex items-center justify-between text-[11px]">
              <span className="font-bold text-[#112A26]">ISO Shift Timer</span>
              <span className="font-mono font-bold text-[#0D9488]">{shiftHours.toFixed(1)}h / 12h</span>
            </div>
            <div className="mt-2 h-1.5 w-full overflow-hidden rounded-full bg-[#CCFBF1]">
              <div
                className="h-full rounded-full bg-[#0D9488] transition-all duration-500"
                style={{ width: `${Math.min(100, (shiftHours / 12) * 100)}%` }}
              />
            </div>
            <p className="mt-1.5 text-[10px] font-semibold text-[#526B66]">
              Balance: ₹{availableBalanceInr.toLocaleString('en-IN')}
            </p>
          </div>

          <button
            type="button"
            onClick={() => setCollapsed((c) => !c)}
            aria-label={collapsed ? 'Expand sidebar navigator' : 'Collapse sidebar to icons'}
            className="hidden lg:flex w-full cursor-pointer items-center justify-center gap-2 rounded-xl border border-[#E2ECE9] bg-[#F7FAF9] py-2 text-[11px] font-semibold text-[#526B66] transition-colors hover:bg-[#F0FDFA] hover:text-[#0F766E]"
          >
            <span>{collapsed ? '»' : '« Collapse Rail'}</span>
          </button>

          <button
            type="button"
            onClick={() => void handleSignOut()}
            title={collapsed ? 'Sign out' : undefined}
            className="flex w-full cursor-pointer items-center justify-center rounded-xl border border-[#E2ECE9] bg-white py-2 text-xs font-semibold text-[#526B66] transition-colors hover:border-[#D97706] hover:bg-[#FFFBEB] hover:text-[#B45309]"
          >
            {collapsed ? '⎋' : 'Sign Out'}
          </button>
        </div>
      </aside>

      {/* Main Column */}
      <div className="flex min-w-0 flex-1 flex-col">
        <header className="sticky top-0 z-30 flex flex-wrap items-center justify-between gap-3 border-b border-[#E2ECE9] bg-white/95 px-4 py-3.5 backdrop-blur-md sm:px-8">
          <div className="flex items-center gap-3">
            <button
              type="button"
              onClick={() => setMobileOpen(true)}
              aria-label="Open navigation menu"
              className="flex h-9 w-9 cursor-pointer items-center justify-center rounded-xl border border-[#E2ECE9] bg-[#F0FDFA] text-[#0F766E] hover:bg-[#CCFBF1] lg:hidden"
            >
              <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M4 6h16M4 12h16M4 18h16" />
              </svg>
            </button>
            <div>
              <p className="font-mono text-[10px] font-bold uppercase tracking-[0.14em] text-[#0D9488]">
                {profile.tier} • {profile.rating.toFixed(1)}★
              </p>
              <p className="text-sm font-bold text-[#112A26]">{user?.fullName ?? profile.fullName}</p>
            </div>
          </div>

          <div className="flex items-center gap-2.5">
            <button
              type="button"
              onClick={toggleOnline}
              className={`inline-flex cursor-pointer items-center gap-2 rounded-full px-4 py-2 text-xs font-bold transition-all ${
                online
                  ? 'bg-[#F0FDFA] text-[#0F766E] ring-1 ring-[#99F6E4] hover:bg-[#CCFBF1]'
                  : 'bg-slate-100 text-slate-600 ring-1 ring-slate-200 hover:bg-slate-200'
              }`}
            >
              <span className={`h-2 w-2 rounded-full ${online ? 'bg-[#0D9488]' : 'bg-slate-400'}`} />
              <span>{online ? 'On Duty • Receiving SOS' : 'Offline • Paused'}</span>
            </button>

            <Link
              to="/earnings"
              className="hidden sm:inline-flex items-center gap-1.5 rounded-xl bg-[#0D9488] px-3.5 py-2 font-mono text-xs font-bold text-white shadow-xs transition-colors hover:bg-[#0F766E]"
            >
              ₹{availableBalanceInr.toLocaleString('en-IN')}
            </Link>
          </div>
        </header>

        <main key={location.pathname} className="animate-tech-in mx-auto w-full max-w-[1320px] flex-1 px-4 py-6 sm:px-8 sm:py-8">
          {children ?? <Outlet />}
        </main>
      </div>
    </div>
  );
}
