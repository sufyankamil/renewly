// Checks every local link in dist/: the target file exists, and a #fragment matches an id.
// External links (http, https, mailto) are listed but not fetched, so CI never depends on
// another site being up.
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs';
import { dirname, join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const dist = fileURLToPath(new URL('../dist', import.meta.url));

function htmlFiles(dir) {
  return readdirSync(dir).flatMap((name) => {
    const path = join(dir, name);
    if (statSync(path).isDirectory()) return htmlFiles(path);
    return path.endsWith('.html') ? [path] : [];
  });
}

const ids = (html) => new Set([...html.matchAll(/\sid="([^"]+)"/g)].map((m) => m[1]));
const errors = [];
const external = new Set();
let checked = 0;

for (const file of htmlFiles(dist)) {
  const html = readFileSync(file, 'utf8');
  for (const [, url] of html.matchAll(/\s(?:href|src)="([^"]*)"/g)) {
    if (/^(https?:|mailto:)/.test(url)) {
      external.add(url);
      continue;
    }
    checked += 1;
    const [path, fragment] = url.split('#');
    const target = path ? join(path.startsWith('/') ? dist : dirname(file), path) : file;
    const resolved = existsSync(target) && statSync(target).isDirectory()
      ? join(target, 'index.html')
      : target;
    const where = relative(dist, file);
    if (!existsSync(resolved)) {
      errors.push(`${where}: "${url}" points to a missing file`);
    } else if (fragment && resolved.endsWith('.html') && !ids(readFileSync(resolved, 'utf8')).has(fragment)) {
      errors.push(`${where}: "${url}" points to a missing #${fragment}`);
    }
  }
}

console.log(`Checked ${checked} local links.`);
if (external.size) console.log(`External links (not fetched):\n  ${[...external].join('\n  ')}`);
if (errors.length) {
  console.error(`\n${errors.length} broken link(s):\n  ${errors.join('\n  ')}`);
  process.exit(1);
}
console.log('No broken links.');
