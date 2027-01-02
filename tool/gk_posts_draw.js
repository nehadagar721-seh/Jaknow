// Draws the daily GK posts from promo/daily/questions.json (made by
// tool/gk_posts_export.dart): for each day a question post and an answer
// post (1080 x 1080), in English and Hindi, into promo/daily/<en|hi>/.
// Run from the project folder: node tool/gk_posts_draw.js
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const root = path.resolve(__dirname, '..');
const qs = JSON.parse(fs.readFileSync(path.join(root, 'promo/daily/questions.json'), 'utf8'));
const boojho = 'data:image/png;base64,' +
  fs.readFileSync(path.join(root, 'assets/boojho/boojho_full.png')).toString('base64');

// Same answer order every run: a small seeded shuffle per day.
function order(day) {
  let s = day * 9301 + 49297;
  const rnd = () => ((s = (s * 233280 + 12345) % 2147483647) / 2147483647);
  const o = [0, 1, 2, 3];
  for (let i = 3; i > 0; i--) { const j = Math.floor(rnd() * (i + 1)); [o[i], o[j]] = [o[j], o[i]]; }
  return o;
}
const esc = (t) => String(t).replace(/&/g, '&amp;').replace(/</g, '&lt;');
const words = {
  en: { title: 'GK QUESTION', day: 'Day', ask: 'Comment your answer! Answer tomorrow 👇',
        answer: 'ANSWER', play: 'A new GK quiz every day on', right: 'Right answer' },
  hi: { title: 'आज का GK सवाल', day: 'दिन', ask: 'अपना जवाब कमेंट करें! जवाब कल 👇',
        answer: 'जवाब', play: 'रोज़ नया GK क्विज़:', right: 'सही जवाब' },
};

function page(lang, day, item, showAnswer) {
  const w = words[lang];
  const [q, opts, right, why] = item[lang];
  const o = order(day);
  const letters = 'ABCD';
  const rows = o.map((k, i) => {
    const ok = showAnswer && k === right;
    const dim = showAnswer && k !== right;
    return `<div class="opt${ok ? ' ok' : ''}${dim ? ' dim' : ''}"><span class="l">${ok ? '✓' : letters[i]}</span>${esc(opts[k])}</div>`;
  }).join('');
  return `<!DOCTYPE html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,800&family=Noto+Sans+Devanagari:wght@600;700;800&family=Noto+Serif+Devanagari:wght@800&family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet">
<style>
*{box-sizing:border-box}body{margin:0;width:1080px;height:1080px;overflow:hidden;position:relative;
font-family:"Plus Jakarta Sans","Noto Sans Devanagari",sans-serif;background:radial-gradient(circle at 80% 10%,#3a3fd0 0,#1A1D6E 60%);color:#fff}
.top{position:absolute;left:64px;right:64px;top:56px;display:flex;justify-content:space-between;align-items:center}
.chip{background:#FFB81F;color:#14162B;font-weight:800;font-size:30px;border-radius:999px;padding:12px 28px}
.topic{font-weight:700;font-size:28px;opacity:.85}
.card{position:absolute;left:64px;right:64px;top:146px;bottom:236px;overflow:hidden;background:#fff;color:#14162B;border-radius:44px;padding:52px 56px}
h1{margin:0 0 36px;font:800 ${lang === 'hi' ? '50px/1.4 "Noto Sans Devanagari"' : '54px/1.2 Fraunces,serif'}}
.opt{display:flex;align-items:center;gap:24px;border:3px solid #E4E2F3;border-radius:26px;padding:20px 24px;margin-bottom:18px;font-size:36px;font-weight:700}
.l{flex:none;width:58px;height:58px;border-radius:50%;background:#EEF0FF;color:#3236C4;display:flex;align-items:center;justify-content:center;font-size:30px;font-weight:800}
.ok{border-color:#1FA55B;background:#E7F8EE}.ok .l{background:#1FA55B;color:#fff}
.dim{opacity:.4}
.why{font-size:30px;line-height:1.4;color:#5B5F78;font-weight:600;margin-top:8px}
.foot{position:absolute;left:64px;bottom:44px;right:300px}
.foot .a{font-size:30px;font-weight:700;opacity:.9}
.logo{font:800 64px Fraunces,serif;margin-top:4px}.logo b{font-family:"Noto Serif Devanagari",serif;color:#FFB81F}
.boo{position:absolute;right:56px;bottom:-24px;height:262px}
</style></head><body>
<div class="top"><div class="chip">${showAnswer ? w.answer : w.title} · ${w.day} ${day}</div><div class="topic">${esc(item.topic)}</div></div>
<div class="card"><h1>${esc(q)}</h1>${rows}${showAnswer ? `<div class="why">💡 ${esc(why)}</div>` : ''}</div>
<div class="foot"><div class="a">${showAnswer ? w.play : w.ask}</div><div class="logo"><b>जा</b>Know</div></div>
<img class="boo" src="${boojho}">
</body></html>`;
}

(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1080, height: 1080 } });
  for (const lang of ['en', 'hi']) {
    fs.mkdirSync(path.join(root, 'promo/daily', lang), { recursive: true });
    for (let i = 0; i < qs.length; i++) {
      const day = i + 1, n = String(day).padStart(2, '0');
      for (const ans of [false, true]) {
        await p.setContent(page(lang, day, qs[i], ans), { waitUntil: 'networkidle' });
        // Long text: make the question smaller until the card fits.
        await p.evaluate(async () => {
          await document.fonts.ready;
          const card = document.querySelector('.card'), h = document.querySelector('h1');
          let s = parseFloat(getComputedStyle(h).fontSize), o = 36;
          let w = 30;
          while (card.scrollHeight > card.clientHeight && s > 30) {
            s -= 2; o = Math.max(28, o - 1); w = Math.max(24, w - 1); h.style.fontSize = s + 'px';
            document.querySelectorAll('.opt').forEach((e) => { e.style.fontSize = o + 'px'; e.style.padding = '16px 22px'; e.style.marginBottom = '14px'; });
            const y = document.querySelector('.why'); if (y) y.style.fontSize = w + 'px';
          }
        });
        await p.screenshot({ path: path.join(root, 'promo/daily', lang, `day-${n}-${ans ? 'answer' : 'question'}.jpg`), type: 'jpeg', quality: 88 });
      }
    }
  }
  await b.close();
  console.log('done');
})();
