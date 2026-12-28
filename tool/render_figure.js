// يحوّل مجسّم التصميم (design/source/figure.js) إلى صور متتابعة يعرضها Flutter.
// التشغيل: node tool/render_figure.js m   ثم   node tool/render_figure.js f
// يحتاج Playwright. لا يلزم تشغيله إلا إذا تغيّر المجسّم نفسه.
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..'), sex = process.argv[2] || 'm', out = path.join(root, 'assets/figure', sex);
// [عدد الصور، الأعمدة، مقاس الصورة، دورة كاملة؟]. الحركات المتماثلة نصوّر نصفها ونعكسه.
const loop = { rope: [24, 6, 640, 1], run: [24, 6, 512, 1], walk: [24, 6, 512, 1] };
const ids = ['walk', 'rope', 'run', 'squat', 'push', 'plank', 'toe', 'sit', 'tree', 'lean'];
(async () => {
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const p = await b.newPage();
  await p.addScriptTag({ content: fs.readFileSync(path.join(root, 'design/source/figure.js'), 'utf8') + ';window.Fig=Fig;' });
  const save = (n, u) => fs.writeFileSync(path.join(out, n + '.webp'), Buffer.from(u.split(',')[1], 'base64'));
  for (const id of ids) {
    const [n, cols, size, full] = loop[id] || [28, 7, 512, 0];
    save(id, await p.evaluate(({ id, n, cols, size, full, sex }) => {
      const s = document.createElement('canvas'), c = document.createElement('canvas');
      s.width = cols * size; s.height = Math.ceil(n / cols) * size; c.width = c.height = size * 2;
      const g = s.getContext('2d'); g.imageSmoothingQuality = 'high';
      for (let i = 0; i < n; i++) {
        Fig.draw(c, id, full ? 2 * Math.PI * i / n : Math.PI * i / (n - 1), { sex });
        g.drawImage(c, (i % cols) * size, Math.floor(i / cols) * size, size, size);
      }
      return s.toDataURL('image/webp', .86);
    }, { id, n, cols, size, full, sex }));
    save(id + '_still', await p.evaluate(({ id, sex }) => {
      const s = document.createElement('canvas'), c = document.createElement('canvas');
      s.width = s.height = 360; c.width = c.height = 1080;
      Fig.draw(c, id, Fig.still[id], { sex });
      const g = s.getContext('2d'); g.imageSmoothingQuality = 'high'; g.drawImage(c, 0, 0, 360, 360);
      return s.toDataURL('image/webp', .88);
    }, { id, sex }));
  }
  // خريطة العضلات: جسم محايد، وفوقه طبقة خفيفة وطبقة قوية لكل عضلة، من الأمام والخلف.
  for (const [side, yaw] of [['front', 0], ['back', Math.PI]]) {
    const r = await p.evaluate(({ sex, yaw }) => {
      const S = 640, look = { sex, yaw, zoom: 1.08, top: '#b9cbc4', leg: '#b9cbc4', skin: '#b9cbc4', rim: '#9fd8cc' };
      const shot = heat => { const c = document.createElement('canvas'), s = document.createElement('canvas'); c.width = c.height = S * 2; s.width = s.height = S;
        Fig.draw(c, 'stand', 0, { ...look, heat }); const g = s.getContext('2d'); g.imageSmoothingQuality = 'high'; g.drawImage(c, 0, 0, S, S); return s; };
      const base = shot(Array(8).fill(0)), A = base.getContext('2d').getImageData(0, 0, S, S).data, o = { base: base.toDataURL('image/webp', .9) };
      for (let m = 0; m < 8; m++) for (const [k, v] of [['lo', .45], ['hi', 1]]) {
        const s = shot(Array.from({ length: 8 }, (_, i) => i == m ? v : 0)), g = s.getContext('2d'), I = g.getImageData(0, 0, S, S), B = I.data; let any = 0;
        for (let i = 0; i < B.length; i += 4) { const d = Math.max(Math.abs(B[i] - A[i]), Math.abs(B[i + 1] - A[i + 1]), Math.abs(B[i + 2] - A[i + 2])); const a = Math.min(1, Math.max(0, d - 6) / 30); B[i + 3] = Math.round(B[i + 3] * a); if (a > .5) any++; }
        if (any < 40) continue;
        g.putImageData(I, 0, 0); o[k + m] = s.toDataURL('image/webp', .9);
      }
      return o;
    }, { sex, yaw });
    for (const k in r) save(`body_${side}_${k}`, r[k]);
  }
  await b.close();
  console.log('done', sex);
})();
