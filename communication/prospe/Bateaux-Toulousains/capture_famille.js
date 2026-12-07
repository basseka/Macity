// Capture du téléphone (rubrique Famille, fiche de la croisière ouverte) :
// PW=<playwright-core> node capture_famille.js bateaux.html capture-appli-famille-bateaux-toulousains.png
const { chromium } = require(process.env.PW);
const path = require('path');
(async () => {
  const [page, out] = process.argv.slice(2);
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1080, height: 1920 } });
  await p.goto('file://' + path.resolve(__dirname, page), { waitUntil: 'networkidle' });
  await p.evaluate('document.fonts.ready');
  await p.evaluate('window.render(V.b3 + 1.6)');
  await p.evaluate(`document.getElementById('s2').style.opacity=1; document.getElementById('phone').style.transform='none';`);
  await p.waitForTimeout(400);
  await (await p.$('#phone')).screenshot({ path: out, omitBackground: true });
  await b.close();
})();
