// Makes the intro Reel (promo/reels/intro-reel.mp4, 1080x1920, ~21 s) with
// Boojho's recorded voice. Frames are drawn in Chromium (CSS animations,
// stepped frame by frame), then ffmpeg joins them with the voice lines.
// Run from the project folder: node tool/reel_intro_draw.js
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
const { chromium } = require('playwright');
const root = path.resolve(__dirname, '..');
const frames = path.join(require('os').tmpdir(), 'jaknow-reel-frames');
fs.rmSync(frames, { recursive: true, force: true }); fs.mkdirSync(frames, { recursive: true });
const boo = 'data:image/png;base64,' + fs.readFileSync(path.join(root, 'assets/boojho/boojho_full.png')).toString('base64');
const FPS = 30, LENGTH = 21;

// Confetti pieces (fixed seed, same every run).
let seed = 7; const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
const colours = ['#FFB81F', '#3236C4', '#1FA55B', '#FF5C8A', '#2BC0E4'];
let confetti = '', keys = '';
for (let i = 0; i < 60; i++) {
  const x = 540 + (rnd() - 0.5) * 300, dx = (rnd() - 0.5) * 1100, dy = -300 - rnd() * 700, r = rnd() * 720;
  keys += `@keyframes c${i}{0%{transform:translate(0,0) rotate(0);opacity:0}3%{opacity:1}60%{opacity:1}100%{transform:translate(${dx}px,${dy + 1100}px) rotate(${r}deg);opacity:0}}`;
  confetti += `<i style="left:${x}px;background:${colours[i % 5]};animation:c${i} 1.8s cubic-bezier(.2,.6,.4,1) 10.9s both"></i>`;
}
const subs = [[0.5, 1.7, 'Namaste! I’m Boojho,'], [1.7, 2.9, 'your guide at जाKnow.'], [2.9, 4.2, 'Every day I’ll quiz you,'], [4.2, 6.4, 'share the news and teach you something new.']];
const feats = [['🔥', 'A new GK quiz every day'], ['📰', '10 news stories a day'], ['📚', '370+ lessons, Class 5–12 + exams'], ['💬', 'Ask Boojho anything'], ['🎮', 'Games, pahelis and leagues']];
const html = `<!DOCTYPE html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,800&family=Noto+Sans+Devanagari:wght@700;800&family=Noto+Serif+Devanagari:wght@800&family=Plus+Jakarta+Sans:wght@700;800&display=swap" rel="stylesheet">
<style>
*{box-sizing:border-box}body{margin:0;width:1080px;height:1920px;overflow:hidden;position:relative;font-family:"Plus Jakarta Sans","Noto Sans Devanagari",sans-serif;color:#fff;background:radial-gradient(circle at 50% 30%,#3a3fd0 0,#1A1D6E 65%)}
.logo{font:800 1em Fraunces,serif}.logo b{font-family:"Noto Serif Devanagari",serif;color:#FFB81F}.amber{color:#FFB81F}
.scene{position:absolute;inset:0}
@keyframes show{0%{opacity:0}5%{opacity:1}95%{opacity:1}100%{opacity:0}}
@keyframes showEnd{0%{opacity:0}10%{opacity:1}100%{opacity:1}}
@keyframes pop{0%{transform:scale(0);opacity:0}70%{transform:scale(1.12);opacity:1}100%{transform:scale(1);opacity:1}}
@keyframes up{0%{transform:translateY(80px);opacity:0}100%{transform:translateY(0);opacity:1}}
@keyframes bob{0%,100%{transform:translateY(0)}50%{transform:translateY(-18px)}}
@keyframes talk{0%,100%{transform:rotate(-2deg)}50%{transform:rotate(2deg)}}
@keyframes sub{0%{opacity:0;transform:translateY(20px)}12%{opacity:1;transform:none}88%{opacity:1}100%{opacity:0}}
@keyframes count{0%{transform:scale(1.6);opacity:0}15%{transform:scale(1);opacity:1}85%{opacity:1}100%{opacity:0;transform:scale(.8)}}
@keyframes right{0%{background:#fff;border-color:#E4E2F3}100%{background:#E7F8EE;border-color:#1FA55B}}
@keyframes dim{to{opacity:.35}}
@keyframes shine{0%{transform:translateX(-400px) skewX(-20deg)}100%{transform:translateX(1400px) skewX(-20deg)}}
${keys}
/* scene 1 */
#s1{animation:show 6.6s linear 0s both}
#s1 .logo{position:absolute;top:210px;width:100%;text-align:center;font-size:170px;animation:pop .7s ease-out .1s both}
#s1 .tag{position:absolute;top:430px;width:100%;text-align:center;font:800 60px "Noto Sans Devanagari";animation:up .6s ease-out .6s both}
.sun{position:absolute;width:640px;height:640px;left:220px;top:880px;border-radius:50%;background:#FFB81F;box-shadow:0 0 140px #FFB81F88;animation:pop .6s ease-out .3s both}
.boowrap{position:absolute;left:50%;top:760px;margin-left:-300px;width:600px;animation:pop .7s ease-out .4s both}
.boowrap div{animation:bob 1.6s ease-in-out 0s infinite}
.boowrap img{width:600px;transform-origin:50% 90%;animation:talk .28s ease-in-out .5s 21 both}
.wave{position:absolute;left:170px;top:900px;font-size:120px;animation:pop .5s ease-out .8s both}
.sub{position:absolute;left:60px;right:60px;top:580px;text-align:center;font-size:58px;font-weight:800;line-height:1.25;text-shadow:0 4px 20px #0008}
.sub span{display:inline-block;background:#14162Bcc;padding:14px 28px;border-radius:22px}
/* scene 2 */
#s2{animation:show 6.6s linear 6.4s both}
#s2 h2{position:absolute;top:170px;width:100%;text-align:center;font:800 96px Fraunces,serif;margin:0;animation:pop .6s ease-out 6.6s both}
.card{position:absolute;left:70px;right:70px;top:400px;background:#fff;color:#14162B;border-radius:50px;padding:56px;animation:up .6s ease-out 7s both}
.card h3{margin:0 0 40px;font:800 66px/1.2 Fraunces,serif}
.opt{display:flex;align-items:center;gap:28px;border:4px solid #E4E2F3;border-radius:30px;padding:26px 30px;margin-bottom:22px;font-size:46px;font-weight:800}
.opt .l{flex:none;width:72px;height:72px;border-radius:50%;background:#EEF0FF;color:#3236C4;display:flex;align-items:center;justify-content:center;font-size:36px}
.ok{animation:right .3s ease-out 10.9s both}.ok .l{position:relative}
.ok .l::after{content:"✓";position:absolute;inset:0;border-radius:50%;background:#1FA55B;color:#fff;display:flex;align-items:center;justify-content:center;animation:pop .4s ease-out 10.9s both}
.no{animation:dim .3s ease-out 10.9s both}
.cd{position:absolute;top:1430px;width:100%;text-align:center;font:800 190px Fraunces,serif;color:#FFB81F}
.cd div{position:absolute;width:100%}
.hooray{position:absolute;top:1440px;width:100%;text-align:center;font:800 120px Fraunces,serif;color:#FFB81F;animation:pop .5s ease-out 10.9s both}
.why{position:absolute;top:1620px;left:80px;right:80px;text-align:center;font-size:42px;font-weight:700;animation:up .5s ease-out 11.3s both}
.conf{position:absolute;left:0;top:1000px}.conf i{position:absolute;width:26px;height:16px;border-radius:4px}
/* scene 3 */
#s3{animation:show 4.4s linear 12.9s both}
#s3 h2{position:absolute;top:220px;width:100%;text-align:center;font:800 100px/1.1 Fraunces,serif;margin:0;animation:pop .6s ease-out 13s both}
.feats{position:absolute;left:80px;right:80px;top:560px}
.f{display:flex;align-items:center;gap:34px;background:#fff;color:#14162B;border-radius:40px;padding:34px 40px;margin-bottom:30px;font-size:48px;font-weight:800}
.f .e{flex:none;width:110px;height:110px;border-radius:50%;background:#FFF3D6;display:flex;align-items:center;justify-content:center;font-size:62px}
.lang{position:absolute;top:1560px;width:100%;text-align:center;font-size:54px;font-weight:800;animation:pop .5s ease-out 16s both}
/* scene 4 */
#s4{animation:showEnd 4s linear 17.2s both}
#s4 .logo{position:absolute;top:170px;width:100%;text-align:center;font-size:150px;animation:pop .6s ease-out 17.3s both}
#s4 h2{position:absolute;top:400px;width:100%;text-align:center;font:800 100px/1.1 Fraunces,serif;margin:0;animation:up .6s ease-out 17.6s both}
.boo4{position:absolute;left:50%;margin-left:-190px;top:670px;width:380px;animation:pop .6s ease-out 17.5s both}
.boo4 img{width:380px;animation:bob 1.6s ease-in-out 0s infinite}
.cta{position:absolute;left:90px;right:90px;top:1300px;background:#FFB81F;color:#14162B;border-radius:40px;padding:40px;text-align:center;font-size:62px;font-weight:800;animation:pop .6s ease-out 18.2s both}
.cta small{display:block;font-size:38px;margin-top:10px}
.follow{position:absolute;top:1590px;width:100%;text-align:center;font-size:50px;font-weight:800;animation:up .5s ease-out 18.8s both;overflow:hidden}
</style></head><body>
<div class="scene" id="s1"><div class="logo"><b>जा</b>Know</div><div class="tag amber">चलो जानें कुछ नया</div>
<div class="sun"></div><div class="boowrap"><div><img src="${boo}"></div></div><div class="wave">👋</div>
${subs.map(([a, b, t]) => `<div class="sub" style="animation:sub ${b - a}s linear ${a}s both"><span>${t}</span></div>`).join('')}</div>
<div class="scene" id="s2"><h2>Can you answer<br>this? 🧠</h2>
<div class="card"><h3>What is India’s national aquatic animal?</h3>
<div class="opt no"><span class="l">A</span>Blue whale</div>
<div class="opt ok"><span class="l">B</span>Ganges river dolphin</div>
<div class="opt no"><span class="l">C</span>Crocodile</div>
<div class="opt no"><span class="l">D</span>Olive ridley turtle</div></div>
<div class="cd">${[3, 2, 1].map((n, i) => `<div style="animation:count 1s linear ${7.9 + i}s both">${n}</div>`).join('')}</div>
<div class="hooray">Correct! 🎉</div><div class="why">💡 The Ganges river dolphin, since 2009</div>
<div class="conf">${confetti}</div></div>
<div class="scene" id="s3"><h2>Every day on<br><span class="logo"><b>जा</b>Know</span></h2>
<div class="feats">${feats.map(([e, t], i) => `<div class="f" style="animation:up .45s ease-out ${13.5 + i * 0.5}s both"><div class="e">${e}</div>${t}</div>`).join('')}</div>
<div class="lang">🇮🇳 English + हिन्दी · Free</div></div>
<div class="scene" id="s4"><div class="logo"><b>जा</b>Know</div><h2>Be one of our<br><span class="amber">first testers!</span></h2>
<div class="boo4"><img src="${boo}"></div>
<div class="cta">💬 Comment "TEST"<small>Android · free · coming soon on Google Play</small></div>
<div class="follow">🔔 Follow for a daily GK question</div></div>
</body></html>`;

(async () => {
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1080, height: 1920 } });
  await p.setContent(html, { waitUntil: 'networkidle' });
  await p.evaluate(() => document.fonts.ready);
  for (let f = 0; f < FPS * LENGTH; f++) {
    const t = (f / FPS) * 1000;
    await p.evaluate((t) => document.getAnimations().forEach((a) => { a.pause(); a.currentTime = t; }), t);
    await p.screenshot({ path: path.join(frames, `f${String(f).padStart(4, '0')}.jpg`), type: 'jpeg', quality: 92 });
  }
  await b.close();
  const v = (n) => path.join(root, 'assets/voice/en', n + '.mp3');
  execFileSync('ffmpeg', ['-y', '-v', 'error', '-framerate', String(FPS), '-i', path.join(frames, 'f%04d.jpg'),
    '-i', v('intro'), '-i', v('correct'),
    '-filter_complex', '[1]adelay=500|500[a1];[2]adelay=10900|10900[a2];[a1][a2]amix=inputs=2:normalize=0,apad[a]',
    '-map', '0:v', '-map', '[a]', '-t', String(LENGTH), '-c:v', 'libx264', '-preset', 'slow', '-crf', '20', '-pix_fmt', 'yuv420p',
    '-c:a', 'aac', '-b:a', '160k', '-movflags', '+faststart', path.join(root, 'promo/reels/intro-reel.mp4')]);
  console.log('done');
})();
