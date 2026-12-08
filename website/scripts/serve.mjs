// `npm start`: serve dist/ at http://127.0.0.1:4173 (or $PORT).
import { serve } from './server.mjs';

const port = Number(process.env.PORT ?? 4173);
await serve(port);
console.log(`Renewly website at http://127.0.0.1:${port}/ (Ctrl+C to stop)`);
