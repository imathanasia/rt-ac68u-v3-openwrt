#!/bin/sh
# Capture the page set used in README/images (1440x900, 2x scale).
# usage: ROUTER=http://192.168.1.1 PASS=ac68u-admin scripts/screenshots.sh
# Radios are on by default, so the wireless shot needs no special setup.
set -eu
ROUTER=${ROUTER:-http://192.168.1.1}
USER=${USER:-root}
PASS=${PASS:?set PASS}
OUT=${OUT:-images}
mkdir -p "$OUT"
node - "$ROUTER" "$USER" "$PASS" "$OUT" <<'JS'
const [,, base, user, pass, out] = process.argv;
let chromium;
try {
  ({ chromium } = require('playwright-core'));
} catch (e) {
  console.error('playwright-core is required: npm install playwright-core, or set NODE_PATH');
  process.exit(2);
}

const PAGES = [
  ['/cgi-bin/luci/admin/status/overview',   'luci-overview',   false],
  ['/cgi-bin/luci/admin/statistics/graphs', 'luci-statistics', false],
  ['/cgi-bin/luci/admin/services/nlbw',     'luci-nlbwmon',    false],
  ['/cgi-bin/luci/admin/network/sqm',       'luci-sqm',        false],
  ['/cgi-bin/luci/admin/network/wireless',  'luci-wireless',   false],
  ['/cgi-bin/luci/admin/services/router',  'router-page',     true ],
  ['/cgi-bin/luci/admin/services/adguardhome', 'adguard',      false]
];

(async () => {
  const opts = process.env.CHROME ? { executablePath: process.env.CHROME } : {};
  const b = await chromium.launch(opts);
  const ctx = await b.newContext({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2 });
  const p = await ctx.newPage();
  const fails = [];

  await p.goto(base + '/cgi-bin/luci/', { waitUntil: 'networkidle' });
  await p.screenshot({ path: out + '/luci-login.png' });

  await p.fill('input[name=luci_username]', user);
  await p.fill('input[name=luci_password]', pass);
  await Promise.all([
    p.waitForURL(/\/admin\//, { timeout: 20000 }).catch(() => {}),
    p.press('input[name=luci_password]', 'Enter')
  ]);
  await p.waitForLoadState('networkidle').catch(() => {});
  const logged = await p.evaluate(() => !!document.querySelector('.main .nav, #mainmenu, .main-menu, aside'));
  if (!logged) { console.error('LOGIN FAILED'); }
  console.log('login:', logged ? 'ok' : 'unknown');

  for (const [path, name, full] of PAGES) {
    try {
      await p.goto(base + path, { waitUntil: 'networkidle' });
      await p.waitForTimeout(1200);
      const txt = await p.evaluate(() => document.body.innerText || '');
      const bad = /404|Not Found|Page not found|Log in/i.test(txt) && !/login/i.test(path);
      if (bad) fails.push(name);
      await p.screenshot({ path: out + '/' + name + '.png', fullPage: full });
      console.log((bad ? 'BAD  ' : 'ok   ') + name + '  ' + txt.trim().split('\n')[0].slice(0, 60));
    } catch (e) {
      fails.push(name);
      console.log('FAIL ' + name + '  ' + e.message);
    }
  }
  await b.close();
  if (fails.length) { console.log('pages needing attention: ' + fails.join(', ')); process.exit(3); }
})();
JS
ls -l "$OUT"/*.png | tail -n 8
