import { UptimeEmblem, useAuth } from '@uptime/shared';
import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useOwnerStore } from '../store/ownerStore';

export function PublicHeader() {
  const { status, user } = useAuth();
  const { cartCount } = useOwnerStore();
  const navigate = useNavigate();
  const [menuOpen, setMenuOpen] = useState(false);

  const signedIn = status === 'authenticated';

  function handleBookClick() {
    if (signedIn) {
      navigate('/report');
    } else {
      navigate('/login', {
        state: {
          from: '/report',
          reason: 'Sign in with your mobile number to book a verified technician and receive your arrival OTP.',
        },
      });
    }
  }

  return (
    <header className="sticky top-0 z-40 border-b border-[#EBD5BC] bg-[#FDF7F0]/95 backdrop-blur-md">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 h-16 flex items-center justify-between gap-4">
        <Link to="/" className="flex items-center gap-2.5 focus-visible:ring-2 focus-visible:ring-[#789575] rounded-xl">
          <UptimeEmblem size="md" accent="teal" />
          <div>
            <span className="block text-base font-display font-black tracking-tight text-[#1D2E20] leading-none">UPTIME</span>
            <span className="block text-[10px] font-mono font-semibold text-[#4E6B60] tracking-wider uppercase mt-0.5">Predict • Repair • Perform</span>
          </div>
        </Link>

        <nav className="hidden lg:flex items-center gap-6 text-sm font-semibold text-[#3C594E]" aria-label="Primary">
          <a href="/#features" className="hover:text-[#1D2E20] transition-colors">Features</a>
          <a href="/#how-it-works" className="hover:text-[#1D2E20] transition-colors">How It Works</a>
          <a href="/#industries" className="hover:text-[#1D2E20] transition-colors">Industries</a>
          <Link to="/marketplace" className="hover:text-[#1D2E20] transition-colors">Spare Parts</Link>
          <Link to="/wiki" className="hover:text-[#1D2E20] transition-colors">Repair Wiki</Link>
          <a href="/#pricing" className="hover:text-[#1D2E20] transition-colors">Plans &amp; AMC</a>
        </nav>

        <div className="hidden sm:flex items-center gap-2.5">
          {cartCount > 0 && (
            <Link
              to="/cart"
              aria-label={`View cart with ${cartCount} items`}
              className="px-3 py-2 rounded-xl border border-[#EBD5BC] bg-white hover:bg-[#F9EAD7] text-[#1D2E20] text-xs font-bold flex items-center gap-1.5"
            >
              <i className="fa-solid fa-cart-shopping text-[#1D2E20]" aria-hidden="true"></i>
              <span>{cartCount}</span>
            </Link>
          )}

          {signedIn ? (
            <Link
              to="/dashboard"
              className="px-4 py-2 rounded-xl border border-[#789575]/25 bg-white hover:bg-[#F9EAD7] text-xs font-bold text-[#1D2E20] flex items-center gap-2"
            >
              <span className="w-2 h-2 rounded-full bg-[#BFE23A] ring-2 ring-[#0F3B2E]/30"></span>
              <span>{user?.fullName ?? 'My Dashboard'}</span>
            </Link>
          ) : (
            <Link
              to="/login"
              className="px-4 py-2 rounded-xl border border-[#789575]/25 bg-white hover:bg-[#F9EAD7] text-xs font-bold text-[#1D2E20] transition-colors"
            >
              Sign In
            </Link>
          )}

          <button
            type="button"
            onClick={handleBookClick}
            className="px-4 py-2.5 rounded-xl bg-[#E10600] hover:bg-[#BD0500] text-white text-xs font-bold shadow-sm transition-colors cursor-pointer flex items-center gap-1.5"
          >
            <i className="fa-solid fa-bolt" aria-hidden="true"></i>
            <span>Book Emergency Repair</span>
          </button>
        </div>

        <button
          type="button"
          onClick={() => setMenuOpen((v) => !v)}
          aria-label={menuOpen ? 'Close navigation menu' : 'Open navigation menu'}
          className="lg:hidden w-10 h-10 rounded-xl bg-[#F9EAD7] hover:bg-[#F1D8B8] flex items-center justify-center text-[#1D2E20] cursor-pointer"
        >
          <i className={`fa-solid ${menuOpen ? 'fa-xmark' : 'fa-bars'}`} aria-hidden="true"></i>
        </button>
      </div>

      {menuOpen && (
        <div className="lg:hidden border-t border-[#EBD5BC] bg-[#FDF7F0] px-4 py-4 space-y-3">
          <div className="flex flex-col gap-2 text-sm font-semibold text-[#1D2E20]">
            <a href="/#features" onClick={() => setMenuOpen(false)} className="py-1.5">Features</a>
            <a href="/#how-it-works" onClick={() => setMenuOpen(false)} className="py-1.5">How It Works</a>
            <a href="/#industries" onClick={() => setMenuOpen(false)} className="py-1.5">Industries</a>
            <Link to="/marketplace" onClick={() => setMenuOpen(false)} className="py-1.5">Spare Parts Store</Link>
            <Link to="/wiki" onClick={() => setMenuOpen(false)} className="py-1.5">Repair Wiki</Link>
            <a href="/#pricing" onClick={() => setMenuOpen(false)} className="py-1.5">Plans &amp; AMC</a>
          </div>
          <div className="pt-3 border-t border-[#EBD5BC] flex flex-col gap-2">
            {signedIn ? (
              <Link to="/dashboard" onClick={() => setMenuOpen(false)} className="w-full py-2.5 rounded-xl bg-[#789575] text-white text-center text-xs font-bold">
                Open Dashboard
              </Link>
            ) : (
              <Link to="/login" onClick={() => setMenuOpen(false)} className="w-full py-2.5 rounded-xl border border-[#789575]/25 bg-white text-center text-xs font-bold text-[#1D2E20]">
                Sign In
              </Link>
            )}
            <button
              type="button"
              onClick={() => {
                setMenuOpen(false);
                handleBookClick();
              }}
              className="w-full py-2.5 rounded-xl bg-[#E10600] text-white text-xs font-bold cursor-pointer"
            >
              Book Emergency Repair
            </button>
          </div>
        </div>
      )}
    </header>
  );
}

export function PublicFooter() {
  const { setCookieModalOpen } = useOwnerStore();

  return (
    <footer className="bg-[#789575] text-white/95 border-t border-[#627E5F]">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 py-12 grid grid-cols-1 md:grid-cols-4 gap-8">
        <div className="space-y-3">
          <div className="flex items-center gap-2.5">
            <UptimeEmblem size="md" accent="teal" />
            <div>
              <div className="text-base font-display font-black text-white">UPTIME</div>
              <div className="text-[10px] font-mono text-[#BFE23A] tracking-widest">PREDICT. REPAIR. PERFORM.</div>
            </div>
          </div>
          <p className="text-xs text-[#F9EAD7] leading-relaxed">
            India&apos;s on-demand industrial maintenance, fleet repair, and power electronics dispatch network backed by 100% escrow protection.
          </p>
          <div className="text-xs font-mono text-[#BFE23A] font-bold">
            <i className="fa-solid fa-phone mr-1.5" aria-hidden="true"></i>24/7 SOS Helpline: 1800-415-UPTIME
          </div>
        </div>

        <div className="space-y-2.5">
          <h3 className="text-xs font-mono font-bold uppercase tracking-wider text-[#F9EAD7]">Platform</h3>
          <ul className="space-y-1.5 text-xs text-[#F9EAD7]">
            <li><Link to="/ai-triage" className="hover:text-[#BFE23A] transition-colors">Gemini AI Fault Triage</Link></li>
            <li><Link to="/report" className="hover:text-[#BFE23A] transition-colors">15-Min Emergency Dispatch</Link></li>
            <li><Link to="/digital-twin" className="hover:text-[#BFE23A] transition-colors">Digital Twin &amp; FFT Diagnostics</Link></li>
            <li><Link to="/marketplace" className="hover:text-[#BFE23A] transition-colors">OEM Spare Parts Store</Link></li>
          </ul>
        </div>

        <div className="space-y-2.5">
          <h3 className="text-xs font-mono font-bold uppercase tracking-wider text-[#F9EAD7]">Enterprise &amp; Support</h3>
          <ul className="space-y-1.5 text-xs text-[#F9EAD7]">
            <li><Link to="/protection" className="hover:text-[#BFE23A] transition-colors">30-Day Warranty &amp; AMC</Link></li>
            <li><Link to="/wiki" className="hover:text-[#BFE23A] transition-colors">415V Repair Wiki &amp; Schematics</Link></li>
            <li><Link to="/signup" className="hover:text-[#BFE23A] transition-colors">Register Factory / Fleet (GST ITC)</Link></li>
            <li><Link to="/status" className="hover:text-[#BFE23A] transition-colors">System Status</Link></li>
          </ul>
        </div>

        <div className="space-y-2.5">
          <h3 className="text-xs font-mono font-bold uppercase tracking-wider text-[#F9EAD7]">Trust &amp; Legal</h3>
          <ul className="space-y-1.5 text-xs text-[#F9EAD7]">
            <li><Link to="/terms" className="hover:text-[#BFE23A] transition-colors">Terms of Service &amp; Escrow Charter</Link></li>
            <li><Link to="/privacy" className="hover:text-[#BFE23A] transition-colors">Privacy Policy (DPDP Act 2023)</Link></li>
            <li>
              <button type="button" onClick={() => setCookieModalOpen(true)} className="hover:text-[#BFE23A] transition-colors cursor-pointer text-left">
                Cookie Preferences
              </button>
            </li>
            <li className="text-[11px] text-[#F9EAD7]/90 pt-1">Serving Peenya • Whitefield • E-City • Bommasandra</li>
          </ul>
        </div>
      </div>

      <div className="border-t border-[#627E5F] py-4 px-4 sm:px-6 text-center text-[11px] text-[#F9EAD7]/90">
        © {new Date().getFullYear()} UPTIME Industrial Technologies Pvt. Ltd. • ISO 9001:2015 &amp; ISO 45001 Safety Compliant • All Rights Reserved.
      </div>
    </footer>
  );
}
