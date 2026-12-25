// Fails on high/critical advisories, except the ones listed below.
// shortcut: parse5 DoS (GHSA-wp8c-jm64-5g84) is fixed only in parse5 8.x (ESM), which jsdom 24 and Jest cannot load. Remove this once the API runs on Node 24+/jsdom 27+ (jest require(esm)).
const { execSync } = require('child_process');

const ACCEPTED = new Set(['GHSA-wp8c-jm64-5g84']);
let out;
try { out = execSync('npm audit --json', { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }); }
catch (e) { out = e.stdout; } // npm audit exits non-zero when it finds something

const { vulnerabilities = {} } = JSON.parse(out);
const blocking = [];
for (const [name, v] of Object.entries(vulnerabilities)) {
  if (v.severity !== 'high' && v.severity !== 'critical') continue;
  const advisories = v.via.filter((x) => typeof x === 'object');
  // A package that only depends on another vulnerable package (jsdom -> parse5) has no advisory of its own.
  if (advisories.length && advisories.every((a) => ACCEPTED.has(a.url.split('/').pop()))) continue;
  if (!advisories.length && v.via.every((p) => vulnerabilities[p] && ['parse5'].includes(p))) continue;
  blocking.push(`${name} (${v.severity})`);
}
if (blocking.length) { console.error('Blocking advisories:', blocking.join(', ')); process.exit(1); }
console.log('No blocking high/critical advisories.');
