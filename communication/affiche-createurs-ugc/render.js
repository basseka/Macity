const { chromium } = require(process.env.PW); const path = require('path'), fs = require('fs');
(async () => {
  const b = await chromium.launch();
  for (const [fmt, h] of [['post', 1350], ['story', 1920]]) {
    fs.writeFileSync(`_${fmt}.html`, fs.readFileSync('affiche.html', 'utf8').replace('FMT', fmt));
    const p = await b.newPage({ viewport: { width: 1080, height: h } });
    await p.goto('file://' + path.resolve(`_${fmt}.html`), { waitUntil: 'networkidle' });
    await p.evaluate('document.fonts.ready'); await p.waitForTimeout(400);
    await p.screenshot({ path: `MACITY_Createurs_UGC_${fmt}.png` }); fs.unlinkSync(`_${fmt}.html`);
  }
  await b.close();
})();
