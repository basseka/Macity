// Capture de l'affiche : PW=<playwright-core> node capture.js
const { chromium } = require(process.env.PW); const path = require('path');
(async () => { const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1080, height: 1350 } });
  await p.goto('file://' + path.resolve(__dirname, 'affiche.html'), { waitUntil: 'networkidle' }); await p.evaluate('document.fonts.ready'); await p.waitForTimeout(500);
  await p.screenshot({ path: path.resolve(__dirname, 'MACITY_Affiche_Organisateurs_Facebook.png') }); await b.close(); })();
