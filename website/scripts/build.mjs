// Build: copy src/ to dist/, the one folder a host would serve.
// The site is hand-written HTML and CSS, so there is nothing to compile. Keeping a build step
// gives hosting and CI a single output folder and room for later steps (such as minifying).
import { cpSync, rmSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const src = `${root}src`;
const dist = `${root}dist`;

rmSync(dist, { recursive: true, force: true });
cpSync(src, dist, { recursive: true });
console.log('Built dist/ from src/');
