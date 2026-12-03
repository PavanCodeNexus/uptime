import { BackendStatusPage, RequireAuth } from '@uptime/shared';
import { Link, Route, Routes } from 'react-router-dom';
import { TechLayout } from './components/TechLayout';
import { http } from './lib/api';
import { env } from './lib/env';
import EarningsPage from './pages/EarningsPage';
import HomePage from './pages/HomePage';
import JobsPage from './pages/JobsPage';
import JobWorkPage from './pages/JobWorkPage';
import ProfilePage from './pages/ProfilePage';
import TechLandingPage from './pages/TechLandingPage';
import { TechPrivacyPage, TechTermsPage } from './pages/TechLegalPages';
import TechLoginPage from './pages/TechLoginPage';
import TechSignupPage from './pages/TechSignupPage';
import VerificationPage from './pages/VerificationPage';

function NotFound() {
  return (
    <main className="mx-auto flex min-h-screen max-w-md flex-col items-center justify-center gap-4 bg-[#F7FAF9] px-4 text-center">
      <span className="rounded-full bg-[#F0FDFA] px-3 py-1 font-mono text-xs font-bold text-[#0F766E]">404 • NOT FOUND</span>
      <h1 className="font-display text-2xl font-bold text-[#112A26]">Page Not Found</h1>
      <Link to="/" className="rounded-xl bg-[#0D9488] px-5 py-2.5 text-xs font-bold text-white">
        Return to Home
      </Link>
    </main>
  );
}

export default function App() {
  return (
    <Routes>
      {/* Public Specialist Landing & Onboarding */}
      <Route path="/" element={<TechLandingPage />} />
      <Route path="/login" element={<TechLoginPage />} />
      <Route path="/signup" element={<TechSignupPage />} />
      <Route path="/register" element={<TechSignupPage />} />
      <Route path="/terms" element={<TechTermsPage />} />
      <Route path="/privacy" element={<TechPrivacyPage />} />

      {/* Protected Specialist Workstation */}
      <Route
        element={
          <RequireAuth>
            <TechLayout />
          </RequireAuth>
        }
      >
        <Route path="/dashboard" element={<HomePage />} />
        <Route path="/jobs" element={<JobsPage />} />
        <Route path="/jobs/:id" element={<JobWorkPage />} />
        <Route path="/earnings" element={<EarningsPage />} />
        <Route path="/verification" element={<VerificationPage />} />
        <Route path="/documents" element={<VerificationPage />} />
        <Route path="/profile" element={<ProfilePage />} />
        <Route path="/skills" element={<ProfilePage />} />
      </Route>

      <Route
        path="/status"
        element={
          <BackendStatusPage
            appName="Technician"
            audience="For field specialists. Accept emergency jobs, verify 415V LOTO, and withdraw IMPS earnings."
            port={3001}
            http={http}
            mapsKeyPresent={env.googleMapsKey !== ''}
          />
        }
      />

      <Route path="*" element={<NotFound />} />
    </Routes>
  );
}
