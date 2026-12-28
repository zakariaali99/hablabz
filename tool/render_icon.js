// أيقونة التطبيق: حبل كهرماني على أخضر. التشغيل: node tool/render_icon.js
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const res = path.join(__dirname, '../android/app/src/main/res');
const rope = `<g fill="none" stroke-linecap="round"><path d="M34 62C28 40 38 27 54 27S80 40 74 62" stroke="#F3BD6C" stroke-width="4.6"/><path d="M34 62l2.600 11M74 62l-2.600 11" stroke="#fff" stroke-width="6.500"/></g><circle cx="54" cy="55" r="7.500" fill="#fff"/>`;
const bg = `<defs><radialGradient id="g" cx=".5" cy=".42" r=".75"><stop offset="0" stop-color="#256B61"/><stop offset=".65" stop-color="#0E3B36"/><stop offset="1" stop-color="#092A27"/></radialGradient></defs>`;
(async () => {
  const b = await chromium.launch(), p = await b.newPage();
  const shot = async (svg, size, file) => {
    await p.setViewportSize({ width: size, height: size });
    await p.setContent(`<style>*{margin:0}svg{display:block}</style>${svg.replace('<svg', `<svg width="${size}" height="${size}" xmlns="http://www.w3.org/2000/svg"`)}`);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    await p.screenshot({ path: file, omitBackground: true });
  };
  for (const [d, k] of [['mdpi', 1], ['hdpi', 1.5], ['xhdpi', 2], ['xxhdpi', 3], ['xxxhdpi', 4]]) {
    await shot(`<svg viewBox="18 18 72 72">${bg}<rect x="18" y="18" width="72" height="72" rx="17" fill="url(#g)"/>${rope}</svg>`, 48 * k, `${res}/mipmap-${d}/ic_launcher.png`);
    await shot(`<svg viewBox="0 0 108 108">${rope}</svg>`, 108 * k, `${res}/mipmap-${d}/ic_launcher_foreground.png`);
    await shot(`<svg viewBox="0 0 108 108">${bg}<rect width="108" height="108" fill="url(#g)"/></svg>`, 108 * k, `${res}/mipmap-${d}/ic_launcher_background.png`);
  }
  await b.close();
})();
