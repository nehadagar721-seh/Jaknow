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

String get _homePage => _page('JaKnow', '''<h1>JaKnow</h1>
<p>A daily general knowledge and current affairs app for Android: a daily quiz and streak, 10 news stories a day, lessons in English and हिन्दी, games, and Boojho, your AI guide. <b>चलो जानें कुछ नया!</b></p>
<ul><li><a href="privacy/">Privacy Policy</a></li>
<li><a href="terms/">Terms of Use</a></li>
<li><a href="delete-account/">Delete your account</a></li></ul>
''', up: '');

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
