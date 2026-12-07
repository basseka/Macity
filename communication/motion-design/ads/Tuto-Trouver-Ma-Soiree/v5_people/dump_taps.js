// node dump_taps.js : exporte les instants des taps de tuto.html dans voix/taps.json (pour audio.py)
const { chromium } = require(process.env.PW); const path = require('path'), fs = require('fs');
(async () => { const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1080, height: 1920 } });
  await p.goto('file://' + path.resolve(__dirname, 'tuto.html'), { waitUntil: 'networkidle' });
  fs.writeFileSync(path.resolve(__dirname, 'voix/taps.json'), JSON.stringify(await p.evaluate('({taps: window.TAPS, hits: window.HITS, shut: window.SHUT})'))); await b.close(); })();
