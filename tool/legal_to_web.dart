// Makes JaKnow's public web pages (GitHub Pages, the `docs/` folder) from
// the SAME text the app shows (lib/data/legal.dart), so they never differ.
// Google Play needs a web link to the Privacy Policy and to an account
// deletion page.
//
// Run after changing lib/data/legal.dart:
//   dart run tool/legal_to_web.dart
// (test/legal_web_test.dart fails if the pages are out of date.)
import 'dart:io';

import '../lib/data/legal.dart';

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// Text → paragraphs; lines starting with "•" become a list.
String _body(String text) {
  final out = StringBuffer();
  var inList = false;
  for (final line in text.split('\n')) {
    final t = line.trim();
    if (t.isEmpty) continue;
    if (t.startsWith('•')) {
      if (!inList) out.write('<ul>');
      inList = true;
      out.write('<li>${_esc(t.substring(1).trim())}</li>');
    } else {
      if (inList) out.write('</ul>');
      inList = false;
      out.write('<p>${_esc(t)}</p>');
    }
  }
  if (inList) out.write('</ul>');
  return out.toString();
}

String _page(String title, String content, {String up = '../'}) =>
    '''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_esc(title)} · JaKnow</title>
<style>
body{margin:0;background:#F7F1E3;color:#14162B;font:16px/1.6 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
main{max-width:720px;margin:0 auto;padding:28px 20px 60px}
.logo{font:700 30px Georgia,serif;text-decoration:none;color:#14162B}
.logo b{color:#3236C4}
h1{font:700 30px Georgia,serif;margin:22px 0 4px}
h2{font-size:19px;margin:28px 0 6px}
.muted{color:#5B5F78;font-size:14px}
.card{background:#fff;border-radius:16px;padding:18px 20px;margin:14px 0;border:1px solid #ece3cf}
a{color:#3236C4}
nav a{margin-right:16px}
</style>
</head>
<body><main>
<a class="logo" href="$up"><b>जा</b>Know</a>
$content
<p class="muted" style="margin-top:40px"><nav><a href="${up}privacy/">Privacy Policy</a><a href="${up}terms/">Terms of Use</a><a href="${up}delete-account/">Delete your account</a></nav></p>
</main></body>
</html>
''';

String _doc(LegalDoc doc) => _page(
  doc.title,
  '<h1>${_esc(doc.title)}</h1>\n'
  '<p class="muted">Last updated: ${_esc(legalUpdated)}</p>\n'
  '${[for (final s in doc.sections) '<h2>${_esc(s.heading)}</h2>${_body(s.body)}'].join('\n')}',
);

String get _contactLine => supportEmail.isEmpty
    ? 'write to the contact email shown on JaKnow’s page in the Google Play '
          'Store'
    : 'email <a href="mailto:$supportEmail">$supportEmail</a>';

String get _deletePage =>
    _page('Delete your JaKnow account', '''<h1>Delete your JaKnow account</h1>
<p class="muted">JaKnow, the daily GK and current affairs app.</p>
<div class="card"><h2 style="margin-top:0">In the app (quickest)</h2>
<ol><li>Open JaKnow and log in.</li>
<li>Tap your round picture at the top of Home to open <b>Profile</b>.</li>
<li>Scroll to the bottom and tap <b>Delete my account</b>.</li>
<li>Tap <b>Delete forever</b> to confirm.</li></ol>
<p>Your account is deleted straight away.</p></div>
<div class="card"><h2 style="margin-top:0">Without the app</h2>
<p>If you can’t open the app, $_contactLine with the subject “Delete my account” and the mobile number (or Google email) you signed up with. We delete the account within 7 days and reply to confirm.</p></div>
<h2>What is deleted</h2>
<ul><li>Your account and login (mobile number or Google sign-in)</li>
<li>Your profile: name, class, level, daily goal, bio, avatar and profile photo</li>
<li>Your streak, XP, badges, lesson progress and quiz scores</li>
<li>Saved lessons and saved news stories</li>
<li>Your places in weekly leagues and groups (a group with nobody left in it is deleted)</li>
<li>Your Boojho usage records</li></ul>
<h2>What is kept, and for how long</h2>
<ul><li>Server backups are cleared within 30 days.</li>
<li>Settings kept only on your phone (language, dark mode, best game scores, “My mistakes”) are removed when you uninstall the app.</li>
<li>Groups you made keep going for their other members, without your name.</li></ul>
''');

/// Set to true once JaKnow is live on Google Play: the buttons then link to
/// the store page instead of saying "Coming soon".
const playStoreLive = false;
const playStoreUrl =
    'https://play.google.com/store/apps/details?id=in.jaknow.app';

String _playButton({bool light = false}) => playStoreLive
    ? '<a class="play${light ? ' light' : ''}" href="$playStoreUrl">'
          '<span class="pi">▶</span><span><small>GET IT ON</small>'
          'Google Play</span></a>'
    : '<span class="play soon${light ? ' light' : ''}"><span class="pi">▶</span>'
          '<span><small>COMING SOON ON</small>Google Play</span></span>';

String _feature(String emoji, String title, String text) =>
    '<div class="feat"><div class="fe">$emoji</div><h3>$title</h3>'
    '<p>$text</p></div>';

String _faq(String q, String a) =>
    '<details><summary>$q</summary><p>$a</p></details>';

String get _homePage =>
    '''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>JaKnow: Daily GK &amp; Quiz app with Boojho</title>
<meta name="description" content="JaKnow makes general knowledge a daily habit: a daily quiz and streak, 10 current affairs stories a day, lessons for Class 5–12 and exams, games, and Boojho, your AI guide. In English and Hindi.">
<meta property="og:title" content="JaKnow: Daily GK &amp; Quiz">
<meta property="og:description" content="A daily GK quiz, current affairs and fun lessons with Boojho, your AI guide.">
<meta property="og:image" content="img/share.jpg">
<meta name="theme-color" content="#1A1D6E">
<link rel="icon" href="img/favicon.png">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,700;9..144,800&family=Noto+Sans+Devanagari:wght@600;700&family=Noto+Serif+Devanagari:wght@800&family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
<style>
*{box-sizing:border-box}
html{scroll-behavior:smooth}
body{margin:0;background:#F7F1E3;color:#14162B;font:17px/1.6 "Plus Jakarta Sans","Noto Sans Devanagari",system-ui,sans-serif}
a{color:#3236C4}
.wrap{max-width:1100px;margin:0 auto;padding:0 22px}
h1,h2,h3{font-family:Fraunces,"Noto Sans Devanagari",Georgia,serif;line-height:1.15;margin:0}
.logo{font:800 28px Fraunces,Georgia,serif;color:#14162B;text-decoration:none;letter-spacing:-.5px}
.logo b{font-family:"Noto Serif Devanagari",serif;color:#3236C4}
header{position:sticky;top:0;z-index:5;background:#F7F1E3e8;backdrop-filter:blur(8px);border-bottom:1px solid #ece3cf}
header .wrap{display:flex;align-items:center;justify-content:space-between;height:64px}
header nav a{color:#14162B;text-decoration:none;font-weight:700;font-size:15px;margin-left:22px}
header nav a:hover{color:#3236C4}
.hero{background:radial-gradient(circle at 75% 45%,#3a3fd0 0,#1A1D6E 65%);color:#fff;overflow:hidden}
.hero .wrap{display:grid;grid-template-columns:1.15fr .85fr;gap:30px;align-items:center;padding-top:70px;padding-bottom:70px}
.hero .big{font:800 clamp(56px,9vw,96px)/1 Fraunces,Georgia,serif;letter-spacing:-2px}
.hero .big b{font-family:"Noto Serif Devanagari",serif;color:#FFB81F}
.tag{font:700 clamp(24px,3.4vw,34px) "Noto Sans Devanagari",sans-serif;color:#FFB81F;margin:14px 0 8px}
.hero p.lead{font-size:clamp(18px,2.2vw,21px);opacity:.93;max-width:560px;margin:0 0 28px}
.play{display:inline-flex;align-items:center;gap:12px;background:#14162B;color:#fff;border:2px solid #ffffff55;border-radius:14px;padding:10px 22px 10px 16px;text-decoration:none;font-weight:800;font-size:21px;line-height:1.1}
.play small{display:block;font-size:11px;font-weight:700;letter-spacing:1px;opacity:.8}
.play .pi{font-size:26px;color:#FFB81F}
.play.soon{opacity:.92;cursor:default}
.play.light{background:#fff;color:#14162B;border-color:#fff}
.play.light .pi{color:#3236C4}
.badges{display:flex;flex-wrap:wrap;gap:8px;margin-top:24px}
.badges span{background:#ffffff1c;border:1px solid #ffffff38;border-radius:999px;padding:6px 14px;font-size:15px;font-weight:700}
.boojho{position:relative;height:500px}
.boojho .sun{position:absolute;left:50%;top:50%;width:360px;height:360px;margin:-180px 0 0 -180px;border-radius:50%;background:#FFB81F;box-shadow:0 0 90px #FFB81F66}
.boojho img{position:absolute;left:50%;bottom:0;height:430px;transform:translateX(-50%);animation:bob 3.2s ease-in-out infinite}
.bubble{position:absolute;top:0;left:0;background:#fff;color:#14162B;border-radius:18px 18px 18px 4px;padding:10px 16px;font-weight:700;font-size:16px;box-shadow:0 10px 30px #0004;animation:pop .6s .4s both}
@keyframes bob{50%{transform:translate(-50%,-10px)}}
@keyframes pop{from{opacity:0;transform:scale(.6)}}
.stats{background:#fff;border-bottom:1px solid #ece3cf}
.stats .wrap{display:grid;grid-template-columns:repeat(4,1fr);text-align:center;padding-top:26px;padding-bottom:26px}
.stats b{display:block;font:800 34px Fraunces,Georgia,serif;color:#3236C4}
.stats span{color:#5B5F78;font-size:15px;font-weight:600}
section{padding:80px 0}
.kicker{color:#3236C4;font-weight:800;letter-spacing:1.5px;font-size:14px;text-transform:uppercase}
h2{font-size:clamp(32px,4.5vw,46px);margin:8px 0 14px}
.sub{color:#5B5F78;max-width:640px;margin:0 0 40px}
.grid{display:grid;grid-template-columns:repeat(3,1fr);gap:20px}
.feat{background:#fff;border:1px solid #ece3cf;border-radius:22px;padding:26px}
.fe{width:56px;height:56px;border-radius:16px;background:#FFF3D3;display:grid;place-items:center;font-size:28px;margin-bottom:16px}
.feat h3{font-size:22px;margin-bottom:6px}
.feat p{margin:0;color:#5B5F78;font-size:16px}
.shots{background:#1A1D6E;color:#fff}
.shots .sub{color:#ffffffc0}
.shots .kicker{color:#FFB81F}
.row{display:flex;gap:20px;overflow-x:auto;scroll-snap-type:x mandatory;padding-bottom:12px}
.row img{flex:1 1 0;min-width:190px;width:190px;border-radius:22px;scroll-snap-align:start;box-shadow:0 18px 40px #0006}
.who{display:grid;grid-template-columns:repeat(3,1fr);gap:20px}
.who div{background:#fff;border-radius:22px;padding:26px;border:1px solid #ece3cf}
.who b{display:block;font:800 22px Fraunces,Georgia,serif;margin:8px 0 4px}
.who p{margin:0;color:#5B5F78;font-size:16px}
.who .em{font-size:34px}
.faq{max-width:760px}
details{background:#fff;border:1px solid #ece3cf;border-radius:16px;padding:16px 22px;margin-bottom:12px}
summary{font-weight:800;cursor:pointer;font-size:18px}
details p{margin:10px 0 0;color:#5B5F78}
.cta{background:#FFB81F;text-align:center}
.cta h2{margin-bottom:10px}
.cta p{margin:0 0 26px;font-weight:600}
footer{background:#14162B;color:#ffffffb8;padding:40px 0;font-size:15px}
footer .wrap{display:flex;flex-wrap:wrap;gap:20px;justify-content:space-between;align-items:center}
footer .logo{color:#fff}footer .logo b{color:#FFB81F}
footer a{color:#fff;margin-right:18px;text-decoration:none}
footer a:hover{text-decoration:underline}
@media (max-width:820px){
 header nav a.hide{display:none}
 .hero .wrap{grid-template-columns:1fr;text-align:center;padding-top:44px}
 .hero p.lead{margin-left:auto;margin-right:auto}
 .badges{justify-content:center}
 .boojho{height:400px}
 .boojho .sun{width:280px;height:280px;margin:-140px 0 0 -140px}
 .boojho img{height:330px}
 .bubble{left:50%;margin-left:-170px}
 .grid,.who{grid-template-columns:1fr}
 .stats .wrap{grid-template-columns:repeat(2,1fr);gap:18px}
 section{padding:56px 0}
}
@media (prefers-reduced-motion:reduce){.boojho img,.bubble{animation:none}}
</style>
</head>
<body>
<header><div class="wrap"><a class="logo" href="./"><b>जा</b>Know</a>
<nav><a class="hide" href="#features">Features</a><a class="hide" href="#faq">FAQ</a><a href="mailto:$supportEmail">Contact</a></nav></div></header>

<div class="hero"><div class="wrap">
<div>
<div class="big"><b>जा</b>Know</div>
<div class="tag">चलो जानें कुछ नया</div>
<p class="lead">Make general knowledge a daily habit. A quiz every day, today’s news in short, fun lessons and games, with Boojho, your friendly AI guide.</p>
${_playButton()}
<div class="badges"><span>🆓 Free</span><span>🚫 No ads</span><span>🇮🇳 English + हिन्दी</span><span>📱 Android</span></div>
</div>
<div class="boojho"><div class="sun"></div><img src="img/boojho.png" alt="Boojho, JaKnow's cartoon guide"><div class="bubble">Namaste! Ready to learn? 👋</div></div>
</div></div>

<div class="stats"><div class="wrap">
<div><b>2,600+</b><span>quiz questions</span></div>
<div><b>370+</b><span>lessons</span></div>
<div><b>48</b><span>courses</span></div>
<div><b>10</b><span>news stories a day</span></div>
</div></div>

<section id="features"><div class="wrap">
<div class="kicker">What’s inside</div>
<h2>Everything you need to know more, every day</h2>
<p class="sub">A few minutes a day is enough. JaKnow picks what to learn, keeps you going with streaks, and makes it fun.</p>
<div class="grid">
${_feature('🔥', 'Daily quiz and streak', 'A new quiz every day: 5, 10 or 15 questions from your lessons. Keep your streak alive, earn XP and level up. “My mistakes” brings back what you got wrong.')}
${_feature('📰', 'Current affairs', '10 important stories every day, 5 from India and 5 from the world, each with a link to learn the background.')}
${_feature('📚', 'Lessons for every class', 'Class 5 to 12 history, geography, civics and economics, plus General Knowledge and Bharat Ko Jano. Read it quick or read it full.')}
${_feature('💬', 'Boojho, your AI guide', 'Ask anything by typing or speaking. Boojho answers in simple words, explains, tells you more, and quizzes you on it.')}
${_feature('🎮', 'Games and puzzles', 'Speed round, Who am I?, picture quiz, India map game, Quiz mix, pahelis, chat stories and challenges with friends on WhatsApp.')}
${_feature('🏆', 'Leagues and groups', 'Climb weekly leagues from Bronze to Diamond, and make groups for your class, school, family or office.')}
</div></div></section>

<section class="shots"><div class="wrap">
<div class="kicker">See it</div>
<h2>Bright, simple and made for India</h2>
<p class="sub">Works in English and हिन्दी, in light or dark mode, with a home screen widget for your streak.</p>
<div class="row">
<img src="img/1-home.jpg" alt="JaKnow home screen" loading="lazy">
<img src="img/2-quiz.jpg" alt="Daily quiz question" loading="lazy">
<img src="img/3-pictures.jpg" alt="Picture quiz" loading="lazy">
<img src="img/4-results.jpg" alt="Quiz results with streak" loading="lazy">
<img src="img/5-boojho.jpg" alt="Chat with Boojho" loading="lazy">
</div></div></section>

<section><div class="wrap">
<div class="kicker">Who it’s for</div>
<h2>For everyone who is curious</h2>
<p class="sub">JaKnow grows with you: questions get harder as you learn more.</p>
<div class="who">
<div><span class="em">🎒</span><b>Students</b><p>Lessons and quizzes that follow your school class, from Class 5 to Class 12.</p></div>
<div><span class="em">📝</span><b>Exam takers</b><p>GK, polity, economy, history and current affairs for competitive exams.</p></div>
<div><span class="em">☕</span><b>Curious minds</b><p>Learn something new about India and the world in a few minutes a day.</p></div>
</div></div></section>

<section id="faq" style="padding-top:0"><div class="wrap faq">
<div class="kicker">Questions</div>
<h2>Good to know</h2>
${_faq('Is JaKnow free?', 'Yes. JaKnow is free to download and use, and it has no ads.')}
${_faq('Is it in Hindi?', 'Yes. You can use the whole app, including every lesson, in English or हिन्दी, and switch any time in Profile.')}
${_faq('Who is Boojho?', 'Boojho is JaKnow’s cartoon guide. He talks to you, cheers you on and answers your questions. His answers come from JaKnow’s lessons first, with help from an AI service.')}
${_faq('Is my information safe?', 'We keep only what the app needs, we never sell it, and other users see only your first name, last initial, class, streak and XP. Read the <a href="privacy/">Privacy Policy</a>.')}
${_faq('How do I delete my account?', 'In the app: Profile → Delete my account. Or see <a href="delete-account/">how to delete your account</a> without the app.')}
${_faq('Is there an iPhone app?', 'Not yet. JaKnow is coming to Android first.')}
</div></section>

<section class="cta"><div class="wrap">
<h2>Learn something new today</h2>
<p>Join JaKnow and start your streak with Boojho.</p>
${_playButton()}
</div></section>

<footer><div class="wrap">
<div><a class="logo" href="./"><b>जा</b>Know</a><div style="margin-top:6px">Daily GK and current affairs, with Boojho.</div></div>
<div><a href="privacy/">Privacy Policy</a><a href="terms/">Terms of Use</a><a href="delete-account/">Delete your account</a><a href="mailto:$supportEmail">$supportEmail</a></div>
</div></footer>
</body>
</html>
''';

/// File path (inside docs/) → its contents.
Map<String, String> webPages() => {
  'index.html': _homePage,
  'privacy/index.html': _doc(privacyPolicy),
  'terms/index.html': _doc(termsOfUse),
  'delete-account/index.html': _deletePage,
  // Tells GitHub Pages to serve the files as they are.
  '.nojekyll': '',
};

void main() {
  webPages().forEach((path, text) {
    final file = File('docs/$path');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(text);
    stdout.writeln('wrote docs/$path');
  });
}
