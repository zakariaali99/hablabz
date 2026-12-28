// أيقونة التطبيق: حبل برتقالي على أزرق هادئ. التشغيل: node tool/render_icon.js
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const res = path.join(__dirname, '../android/app/src/main/res');
const rope = `<g fill="none" stroke-linecap="round"><path d="M34 62C28 40 38 27 54 27S80 40 74 62" stroke="#E0862A" stroke-width="4.6"/><path d="M34 62l2.600 11M74 62l-2.600 11" stroke="#0E3B36" stroke-width="6.500"/></g><circle cx="54" cy="55" r="7.500" fill="#0E3B36"/>`;
(async () => {
  const b = await chromium.launch(), p = await b.newPage();
  const shot = async (svg, size, file) => {
    await p.setViewportSize({ width: size, height: size });
    await p.setContent(`<style>*{margin:0}svg{display:block}</style>${svg.replace('<svg', `<svg width="${size}" height="${size}" xmlns="http://www.w3.org/2000/svg"`)}`);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    await p.screenshot({ path: file, omitBackground: true });
  };
  for (const [d, k] of [['mdpi', 1], ['hdpi', 1.5], ['xhdpi', 2], ['xxhdpi', 3], ['xxxhdpi', 4]]) {
    await shot(`<svg viewBox="18 18 72 72"><rect x="18" y="18" width="72" height="72" rx="17" fill="#C9DDE8"/>${rope}</svg>`, 48 * k, `${res}/mipmap-${d}/ic_launcher.png`);
    await shot(`<svg viewBox="0 0 108 108">${rope}</svg>`, 108 * k, `${res}/mipmap-${d}/ic_launcher_foreground.png`);
    await shot(`<svg viewBox="0 0 108 108"><rect width="108" height="108" fill="#C9DDE8"/></svg>`, 108 * k, `${res}/mipmap-${d}/ic_launcher_background.png`);
  }
  await b.close();
})();
