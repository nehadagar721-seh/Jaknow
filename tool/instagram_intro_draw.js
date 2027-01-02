// Draws the Instagram intro carousel (promo/instagram/intro-1..3.jpg).
// Run from the project folder: node tool/instagram_intro_draw.js
const fs=require('fs'),{chromium}=require('playwright');
const b64=f=>'data:image/png;base64,'+fs.readFileSync(f).toString('base64');
const boo=b64('assets/boojho/boojho_full.png'), qr=b64('promo/instagram/qr.png');
const head=`<!DOCTYPE html><html><head><meta charset="utf-8"><link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,800&family=Noto+Sans+Devanagari:wght@600;700;800&family=Noto+Serif+Devanagari:wght@800&family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet"><style>
*{box-sizing:border-box}body{margin:0;width:1080px;height:1080px;overflow:hidden;position:relative;font-family:"Plus Jakarta Sans","Noto Sans Devanagari",sans-serif;color:#fff;background:radial-gradient(circle at 80% 10%,#3a3fd0 0,#1A1D6E 62%)}
.logo{font:800 1em Fraunces,serif}.logo b{font-family:"Noto Serif Devanagari",serif;color:#FFB81F}
h1{font:800 84px/1.08 Fraunces,serif;margin:0}.amber{color:#FFB81F}
.dots{position:absolute;bottom:44px;left:0;right:0;display:flex;justify-content:center;gap:14px}.dots i{width:16px;height:16px;border-radius:50%;background:#ffffff55}.dots i.on{background:#FFB81F;width:44px;border-radius:10px}
.swipe{position:absolute;right:60px;bottom:34px;font-weight:800;font-size:30px;color:#FFB81F}
.small{position:absolute;left:64px;top:56px;font-size:46px}
</style></head><body>`;
const dots=n=>`<div class="dots">${[1,2,3].map(i=>`<i class="${i==n?'on':''}"></i>`).join('')}</div>`;
const s1=head+`<style>
.t{position:absolute;left:70px;top:90px;width:560px}.t .logo{font-size:92px;line-height:1;margin-bottom:34px}
.t p{font-size:38px;font-weight:700;line-height:1.35;margin:30px 0 0;opacity:.95}.hi{font:800 44px "Noto Sans Devanagari";margin-top:26px}
.sun{position:absolute;width:520px;height:520px;border-radius:50%;background:#FFB81F;box-shadow:0 0 100px #FFB81F88;right:-40px;top:380px}
.boo{position:absolute;height:720px;right:60px;top:300px}
.bub{position:absolute;right:60px;top:150px;background:#fff;color:#14162B;border-radius:34px 34px 34px 6px;padding:24px 30px;font-size:34px;font-weight:800}
.chips{position:absolute;left:70px;bottom:130px;display:flex;flex-direction:column;gap:16px}
.chips span{background:#ffffff1f;border:2px solid #ffffff40;border-radius:999px;padding:12px 26px;font-size:30px;font-weight:800;width:max-content}
</style>
<div class="t"><div class="logo"><b>जा</b>Know</div><h1>Your daily<br>GK habit,<br><span class="amber">in 2 minutes</span></h1><div class="hi amber">चलो जानें कुछ नया</div></div>
<div class="sun"></div><img class="boo" src="${boo}"><div class="bub">Namaste! I'm Boojho 👋</div>
<div class="chips"><span>✅ Free</span><span>🇮🇳 English + हिन्दी</span><span>📱 Android</span></div>
${dots(1)}<div class="swipe">Swipe →</div></body></html>`;
const f=[['🔥','Daily GK quiz','A new quiz daily. Keep your streak!'],['📰','Daily news','10 stories a day: India + world'],['📚','370+ lessons','Class 5–12, UPSC, SSC and more'],['💬','Ask Boojho','Your friendly AI guide answers'],['🎮','Games','Speed round, map game, pahelis'],['🏆','Leagues','Climb the weekly leaderboard']];
const s2=head+`<style>
.top{position:absolute;left:64px;right:64px;top:130px}
.grid{position:absolute;left:64px;right:64px;top:270px;display:grid;grid-template-columns:1fr 1fr;gap:24px}
.c{background:#fff;color:#14162B;border-radius:32px;padding:28px 26px;height:200px;display:flex;gap:20px;align-items:center}
.c .e{flex:none;width:76px;height:76px;border-radius:50%;background:#FFF3D6;display:flex;align-items:center;justify-content:center;font-size:40px}
.c h3{margin:0 0 6px;font:800 34px Fraunces,serif}.c p{margin:0;color:#5B5F78;font-size:25px;font-weight:600;line-height:1.35}
</style><div class="small logo"><b>जा</b>Know</div>
<div class="top"><h1 style="font-size:76px">What's <span class="amber">inside?</span></h1></div>
<div class="grid">${f.map(([e,h,p])=>`<div class="c"><div class="e">${e}</div><div><h3>${h}</h3><p>${p}</p></div></div>`).join('')}</div>
${dots(2)}<div class="swipe">Swipe →</div></body></html>`;
const s3=head+`<style>
.t{position:absolute;left:64px;right:64px;top:140px}.t p{font-size:36px;font-weight:700;line-height:1.4;margin:26px 0 0}
.box{position:absolute;left:64px;right:64px;top:520px;background:#fff;color:#14162B;border-radius:40px;padding:36px;display:flex;gap:36px;align-items:center}
.box img{width:300px;height:300px}.box ol{margin:0;padding-left:34px;font-size:32px;font-weight:700;line-height:1.5}.box b{color:#3236C4}
.note{position:absolute;left:64px;right:64px;top:900px;font-size:28px;font-weight:700;opacity:.9}
.boo{position:absolute;right:20px;top:40px;height:420px}
</style><div class="small logo"><b>जा</b>Know</div>
<div class="t"><h1>Be one of our<br><span class="amber">first testers!</span></h1><p>Try JaKnow free before<br>it launches on Google Play.</p></div>
<img class="boo" src="${boo}">
<div class="box"><img src="${qr}"><ol><li><b>Comment "TEST"</b> or DM us</li><li>Send your <b>Gmail</b></li><li>Get the app link 📲</li></ol></div>
<div class="note">📱 Android phones · 14 days · or email jaknow60@gmail.com</div>
${dots(3)}</body></html>`;
(async()=>{const br=await chromium.launch(),p=await br.newPage({viewport:{width:1080,height:1080}});
for(const [n,h] of [[1,s1],[2,s2],[3,s3]]){await p.setContent(h,{waitUntil:'networkidle'});await p.evaluate(()=>document.fonts.ready);await p.screenshot({path:`promo/instagram/intro-${n}.jpg`,type:'jpeg',quality:90});}
await br.close();})();
