import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import React from 'react';
import ReactDOM from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import { AuthProvider, initSentry } from '@uptime/shared';
import App from './App';
import { session } from './lib/api';
import { AdminStoreProvider } from './store/adminStore';
import './index.css';

initSentry(import.meta.env.VITE_SENTRY_DSN as string | undefined, 'uptime-admin-web');

const queryClient = new QueryClient({
  defaultOptions: { queries: { retry: 1, refetchOnWindowFocus: false } },
});

ReactDOM.createRoot(document.getElementById('root') as HTMLElement).render(
  <React.StrictMode>
    <QueryClientProvider client={queryClient}>
      <AuthProvider session={session}>
        <AdminStoreProvider>
          <BrowserRouter>
            <App />
          </BrowserRouter>
        </AdminStoreProvider>
      </AuthProvider>
    </QueryClientProvider>
  </React.StrictMode>,
);
