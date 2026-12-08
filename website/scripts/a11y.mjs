// Accessibility and privacy check, run in a real browser (the system's Chrome, so nothing
// is downloaded):
// - axe-core (WCAG 2.2 A/AA rules, including colour contrast) in light and dark mode, at
//   phone and desktop widths;
// - no horizontal scrolling at phone width;
// - the page makes no request to any other host (no CDNs, fonts, analytics).
// `--screenshots <dir>` also saves a full-page screenshot of each run.
import { mkdirSync, readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import puppeteer from 'puppeteer-core';
import { serve } from './server.mjs';

const require = createRequire(import.meta.url);
const axeSource = readFileSync(require.resolve('axe-core/axe.min.js'), 'utf8');

const shotsArg = process.argv.indexOf('--screenshots');
const shotsDir = shotsArg > -1 ? process.argv[shotsArg + 1] : null;
if (shotsDir) mkdirSync(shotsDir, { recursive: true });

const chromePaths = {
  darwin: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  linux: '/usr/bin/google-chrome',
  win32: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
};
const executablePath = process.env.CHROME_PATH ?? chromePaths[process.platform];

const pages = ['/'];
const viewports = [
  { name: 'phone', width: 375, height: 812 },
  { name: 'desktop', width: 1280, height: 900 },
];
const schemes = ['light', 'dark'];

const server = await serve(0);
const origin = `http://127.0.0.1:${server.address().port}`;
const browser = await puppeteer.launch({
  executablePath,
  args: process.env.CI ? ['--no-sandbox'] : [],
});

let failures = 0;
try {
  for (const path of pages) {
    for (const viewport of viewports) {
      for (const scheme of schemes) {
        const label = `${path} · ${viewport.name} · ${scheme}`;
        const page = await browser.newPage();
        const offsite = [];
        page.on('request', (req) => {
          const url = req.url();
          if (!url.startsWith(origin) && !url.startsWith('data:')) offsite.push(url);
        });
        await page.setViewport(viewport);
        await page.emulateMediaFeatures([{ name: 'prefers-color-scheme', value: scheme }]);
        const response = await page.goto(origin + path, { waitUntil: 'networkidle0' });

        const problems = [];
        if (!response?.ok()) problems.push(`HTTP ${response?.status()}`);
        for (const url of offsite) problems.push(`request to another host: ${url}`);

        const overflow = await page.evaluate(
          () => document.documentElement.scrollWidth - document.documentElement.clientWidth,
        );
        if (overflow > 0) problems.push(`page scrolls sideways by ${overflow}px`);

        await page.evaluate(axeSource);
        const results = await page.evaluate(() =>
          // eslint-disable-next-line no-undef
          axe.run(document, {
            runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice'],
          }),
        );
        for (const v of results.violations) {
          const targets = v.nodes.slice(0, 5).map((n) => n.target.join(' ')).join(', ');
          problems.push(`[${v.impact}] ${v.id}: ${v.help} (${v.nodes.length}×: ${targets})`);
        }

        if (shotsDir) {
          const name = `${path === '/' ? 'home' : path.replaceAll('/', '')}-${viewport.name}-${scheme}`;
          await page.screenshot({ path: `${shotsDir}/${name}.png`, fullPage: true });
        }

        if (problems.length) {
          failures += problems.length;
          console.error(`✗ ${label}\n  ${problems.join('\n  ')}`);
        } else {
          console.log(`✓ ${label}: ${results.passes.length} axe rules passed`);
        }
        await page.close();
      }
    }
  }
} finally {
  await browser.close();
  server.close();
}

if (failures) {
  console.error(`\n${failures} problem(s) found.`);
  process.exit(1);
}
