// PW=<playwright-core> node capture.js : couverture 1640x624 et version haute définition x2
const { chromium } = require(process.env.PW); const path = require('path');
(async () => { const b = await chromium.launch();
  for (const [sc, name] of [[1, 'MACITY_Couverture_Facebook_1640x624.png'], [2, 'MACITY_Couverture_Facebook_HD_3280x1248.png']]) {
    const p = await b.newPage({ viewport: { width: 1640, height: 624 }, deviceScaleFactor: sc });
    await p.goto('file://' + path.resolve(__dirname, 'couverture.html'), { waitUntil: 'networkidle' }); await p.evaluate('document.fonts.ready'); await p.waitForTimeout(400);
    await p.screenshot({ path: path.resolve(__dirname, name) }); await p.close(); }
  await b.close(); })();
