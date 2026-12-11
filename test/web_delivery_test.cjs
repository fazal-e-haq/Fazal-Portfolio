const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');

const loader = fs.readFileSync('web/portfolio-loader.js', 'utf8');
const base = 'https://fazal-portfolio.web.app';

function boot(fragment = '') {
  const attached = [];
  const events = {};
  const classes = new Set();
  const fallback = { hidden: false, addEventListener: (type, cb) => { events[type] = cb; } };
  const state = { mounted: false };
  const window = { addEventListener: (type, cb) => { events[type] = cb; } };
  vm.runInNewContext(loader, {
    window,
    location: { hash: fragment },
    requestAnimationFrame: (cb) => cb(),
    document: {
      getElementById: (id) => id === 'portfolio-html' ? fallback : null,
      querySelector: (selector) => selector === '#portfolio-app flutter-view' && state.mounted,
      createElement: () => ({}),
      body: { append: (node) => attached.push(node.src) },
      head: { append: (node) => attached.push(node.src) },
      documentElement: { classList: classes },
    },
  });
  return { attached, events, classes, fallback, state };
}

test('HTML remains available while Flutter is loading', () => {
  const { attached, classes, fallback } = boot();
  assert.ok(attached.includes('/flutter_bootstrap.js'));
  assert.equal(fallback.hidden, false);
  assert.equal(classes.has('portfolio-ready'), false);
});
test('handoff requires the first frame and a mounted view', () => {
  const { events, state, fallback } = boot();
  events['flutter-first-frame']();
  assert.equal(fallback.hidden, false);
  state.mounted = true;
  events['flutter-first-frame']();
  assert.equal(fallback.hidden, true);
});
test('reading or selecting a section preserves the static experience', () => {
  const { events, state, fallback } = boot();
  events.focusin();
  state.mounted = true;
  events['flutter-first-frame']();
  assert.equal(fallback.hidden, false);
  assert.deepEqual(boot('#works').attached, []);
});
test('all sitemap URLs have matching HTML canonicals', () => {
  const sitemap = fs.readFileSync('web/sitemap.xml', 'utf8');
  const paths = ['', '/projects/cutcount', '/projects/copyflutter'];
  assert.deepEqual([...sitemap.matchAll(/<loc>([^<]+)<\/loc>/g)].map((match) => match[1]),
    paths.map((p) => base + (p || '/')));
  for (const p of paths) {
    const html = fs.readFileSync('web' + (p || '/index') + '.html', 'utf8');
    assert.ok(html.includes('rel="canonical" href="' + base + (p || '/') + '"'));
    assert.equal([...html.matchAll(/<h1[> ]/g)].length, 1);
    for (const block of html.matchAll(/<script type="application\/ld\+json">\s*(.*?)\s*<\/script>/gs)) {
      assert.doesNotThrow(() => JSON.parse(block[1]));
    }
  }
});
test('Hosting does not rewrite missing paths to the homepage', () => {
  const { hosting } = JSON.parse(fs.readFileSync('firebase.json', 'utf8'));
  assert.equal(hosting.cleanUrls, true);
  assert.equal(hosting.rewrites, undefined);
  const missing = fs.readFileSync('web/404.html', 'utf8');
  assert.match(missing, /name="robots" content="noindex"/);
});

test('Hosting revalidates the unversioned release code and serves Wasm MIME', () => {
  const { hosting } = JSON.parse(fs.readFileSync('firebase.json', 'utf8'));
  const code = hosting.headers.find((entry) => entry.source === '**/*.@(js|mjs|css|wasm)');
  assert.equal(code?.headers.find(({ key }) => key === 'Cache-Control')?.value,
    'no-cache, must-revalidate');
  const wasm = hosting.headers.find((entry) => entry.source === '**/*.wasm');
  assert.equal(wasm?.headers.find(({ key }) => key === 'Content-Type')?.value,
    'application/wasm');
});

test('Preview and live workflows build both web targets on the same pinned SDK', () => {
  const workflows = ['merge', 'pull-request'].map((event) =>
    fs.readFileSync('.github/workflows/firebase-hosting-' + event + '.yml', 'utf8'));
  const readPin = (workflow) => workflow.match(/flutter-version:\s*'([^']+)'/)?.[1];
  assert.match(readPin(workflows[0]) ?? '', /^3\.50\.\d+$/);
  assert.equal(readPin(workflows[0]), readPin(workflows[1]));
  for (const workflow of workflows) {
    assert.match(workflow, /flutter build web --release --wasm --no-web-resources-cdn/);
  }
});

test('crawlable first screen links directly to contact and live proof', () => {
  const homepage = fs.readFileSync('web/index.html', 'utf8');
  assert.match(homepage, /<a class="button primary" href="\/#contact">Discuss a project<\/a>/);
  assert.match(homepage, /<a href="https:\/\/copyflutter\.com\/">See CopyFlutter live/);
  for (const slug of ['cutcount', 'copyflutter']) {
    assert.match(fs.readFileSync('web/projects/' + slug + '.html', 'utf8'),
      /<strong>Design decision:<\/strong>/);
  }
});
