// Renders all PNG artwork from the SVG files: node tool/artwork/render.js
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const root = path.join(__dirname, '..', '..');
const svg = (n) => fs.readFileSync(path.join(__dirname, n), 'utf8');
const font = (n) => fs.readFileSync(path.join(root, 'assets/fonts', n)).toString('base64');
(async () => {
  const browser = await chromium.launch();
  const shot = async (html, w, h, out, transparent) => {
    const page = await browser.newPage({ viewport: { width: w, height: h } });
    await page.setContent(`<style>*{margin:0}svg{display:block}</style>${html}`);
    await page.evaluate(() => document.fonts.ready);
    fs.mkdirSync(path.dirname(path.join(root, out)), { recursive: true });
    await page.screenshot({ path: path.join(root, out), omitBackground: !!transparent });
    await page.close();
  };
  const sized = (s, n) => s.replace('<svg ', `<svg width="${n}" height="${n}" `);
  const res = 'android/app/src/main/res/';
  for (const [d, n] of [['mdpi', 48], ['hdpi', 72], ['xhdpi', 96], ['xxhdpi', 144], ['xxxhdpi', 192]])
    await shot(sized(svg('icon_legacy.svg'), n), n, n, `${res}mipmap-${d}/ic_launcher.png`, true);
  await shot(sized(svg('logo.svg'), 288), 288, 288, 'assets/images/logo.png', true);
  await shot(sized(svg('icon_full.svg'), 512), 512, 512, 'store/graphics/icon-512.png');
  const art = sized(svg('icon_full.svg').replace(/<rect[^>]*>/, ''), 460);
  await shot(`<style>
    @font-face{font-family:N;src:url(data:font/ttf;base64,${font('NotoSans-700.ttf')})}
    body{width:1024px;height:500px;background:#1E3A5F;color:#fff;font-family:N;display:flex;align-items:center;overflow:hidden}
    .t{padding-left:72px;flex:1}h1{font-size:104px;line-height:1.1}p{font-size:34px;line-height:1.5}
    .a{margin-right:36px}</style><div class="t"><h1>LikhLo</h1><p>Your simple money notebook</p></div><div class="a">${art}</div>`,
    1024, 500, 'store/graphics/feature-graphic-1024x500.png');
  await browser.close();
})();
