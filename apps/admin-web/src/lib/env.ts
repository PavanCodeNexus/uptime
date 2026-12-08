/** Settings read from the .env.local file (see .env.example). Defaults suit local development. */
const clean = (v: unknown): string => (typeof v === 'string' ? v.trim() : '');

const defaultApi = import.meta.env.PROD ? 'https://uptime-backend-38vn.onrender.com' : 'http://localhost:8080';
const defaultWs = import.meta.env.PROD ? 'https://uptime-backend-38vn.onrender.com/ws' : 'http://localhost:8080/ws';

export const env = {
  /** True under `npm run dev`. Used to show the demo-code hints. */
  isDev: import.meta.env.DEV === true,
  apiBaseUrl: clean(import.meta.env.VITE_API_BASE_URL) || defaultApi,
  wsUrl: clean(import.meta.env.VITE_WS_URL) || defaultWs,
  googleMapsKey: clean(import.meta.env.VITE_GOOGLE_MAPS_API_KEY),
};
