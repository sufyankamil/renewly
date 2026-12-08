# Renewly website

The marketing site that shows what the app does. It's one static page: hand-written HTML and
CSS, with no JavaScript, no web fonts, no cookies and no analytics. Nothing is loaded from
another server, and a Content Security Policy in the page enforces that.

The mockups of the app are drawn in HTML and CSS from the wireframes
([`docs/wireframes/`](../docs/wireframes/README.md)). When a screen changes there, update its
mockup here.

## Layout

```
website/
├── src/                 # the site: edit these
│   ├── index.html
│   ├── styles.css       # light and dark tokens at the top (prefers-color-scheme)
│   └── favicon.svg
├── scripts/
│   ├── build.mjs        # copies src/ to dist/
│   ├── serve.mjs        # local server for dist/ (npm start)
│   ├── check-links.mjs  # local links and #fragments resolve
│   └── a11y.mjs         # axe-core in Chrome, light + dark, phone + desktop
├── package.json         # dev tools only, exact versions
└── package-lock.json
```

`dist/` is the folder a host would serve. It's built, not committed.

## Run it

Needs Node 24 (see `.nvmrc`) and, for the accessibility check, Google Chrome.

```bash
cd website
npm ci
npm start            # builds, then serves http://127.0.0.1:4173
```

You can also open `src/index.html` straight in a browser.

## Check it

```bash
npm run check        # build + all checks below, as CI runs them
npm run check:html   # html-validate (recommended rules, including accessibility rules)
npm run check:links  # every local link and #fragment resolves
npm run check:a11y   # see below
```

`check:a11y` serves `dist/` locally, opens it in Chrome at phone (375px) and desktop (1280px)
widths in light and dark mode, and fails on:

- any axe-core violation (WCAG 2.2 A and AA, including colour contrast, plus best practices);
- sideways scrolling at phone width;
- any request to another host.

Add `-- --screenshots screenshots` to save a full-page screenshot of each run. It finds Chrome
in the usual place for macOS, Linux and Windows. Set `CHROME_PATH` to use another
Chromium-based browser.

## Rules for changes

- Keep the promise the site makes: no trackers, no third-party fonts, scripts or images.
- Use the tokens in `styles.css` for colour. Both themes must pass `check:a11y`.
- No inline `style` attributes or `<script>`: the Content Security Policy blocks them.
- Don't use other companies' logos in mockups. Generic service names and initials are fine.
- Don't link to store pages until the app is published.

CI (`.github/workflows/website.yml`) runs `npm ci` and the same checks when `website/**`
changes. Deployment isn't set up yet.
