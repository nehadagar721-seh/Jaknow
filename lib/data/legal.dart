/// JaKnow's Terms and Privacy Policy, shown in the app (Sign up and
/// Profile) and needed for the Play Store. Written in plain words.
/// If the app starts collecting something new, update the Privacy Policy
/// and [legalUpdated] first.
library;

/// The email people can write to. Fill this in before publishing.
/// While it is empty, the pages point to the app's Play Store page.
const supportEmail = '';

const legalUpdated = '24 December 2026';

class LegalSection {
  const LegalSection(this.heading, this.body);
  final String heading;
  final String body;
}

class LegalDoc {
  const LegalDoc({required this.title, required this.sections});
  final String title;
  final List<LegalSection> sections;
}

String get _contact => supportEmail.isEmpty
    ? 'You can reach us through the contact email shown on JaKnow\'s '
          'page in the Google Play Store.'
    : 'Email us at $supportEmail. We try to answer within 7 days.';

LegalDoc get privacyPolicy => LegalDoc(
  title: 'Privacy Policy',
  sections: [
    const LegalSection(
      'Who we are',
      'JaKnow is a learning app for general knowledge and current affairs. '
          'In this policy, "we" means JaKnow, and "you" means the person '
          'using the app. This page explains what information the app '
          'keeps, why, and what you can do about it.',
    ),
    const LegalSection(
      'What we collect',
      '• Your account: your mobile number and name, and a 6-digit password. '
          'The password is stored in a scrambled form by our login service, '
          'so nobody can read it, not even us. If you use "Continue with '
          'Google", we get your name and email address from Google.\n'
          '• Your study details: your class, level and daily goal.\n'
          '• "About me", if you add it: a short bio, a chosen avatar, or a '
          'profile photo.\n'
          '• Your progress: quiz scores, XP, streaks, lessons finished, saved '
          'lessons and news, groups you make or join, and your weekly '
          'league.\n'
          '• Questions you ask Boojho, and how many you asked each day.\n'
          '• Settings kept only on your phone: language, Boojho\'s voice, '
          'and best scores in the games.',
    ),
    const LegalSection(
      'What we do not do',
      'We do not sell your information. We do not show advertisements. '
          'We do not collect your location, your contacts, or your phone\'s '
          'files. Using the app without an account is possible; then '
          'nothing is saved on our server.',
    ),
    const LegalSection(
      'Why we use it',
      'To keep your account and progress safe, so you can log in on any '
          'phone; to pick quizzes and lessons for your class and level; to '
          'count streaks and XP; to show leaderboards, leagues and groups; '
          'and to let Boojho answer your questions.',
    ),
    const LegalSection(
      'Who can see what',
      'Other JaKnow users see only your first name and the first letter of '
          'your last name, your class, streak and XP, on leaderboards, in '
          'leagues and in groups you join. Your mobile number, email, bio, '
          'avatar and profile photo are never shown to other users. Your '
          'profile photo is kept in private storage that only your account '
          'can open.',
    ),
    const LegalSection(
      'Services that help run JaKnow',
      '• Supabase keeps accounts and progress on servers in Mumbai, India.\n'
          '• Groq and Google Gemini are the AI services that write Boojho\'s '
          'answers. They receive the text of your question and your last few '
          'chat messages with Boojho, but not your name, number or email.\n'
          '• When you tap the microphone, your phone\'s own speech '
          'recognition (on most Android phones, Google\'s) turns your voice '
          'into text. JaKnow does not record or keep your voice.\n'
          '• Boojho\'s voice comes from your phone, or from sound files made '
          'in advance; no information about you is sent for it.\n'
          '• News stories link to the newspaper\'s own website, which has its '
          'own privacy policy.',
    ),
    const LegalSection(
      'Phone permissions',
      'The app asks before using the microphone (to ask Boojho by voice), '
          'the camera or photos (only to set a profile photo) and '
          'notifications (a reminder if you have been away for two days). '
          'You can say no, or turn any of them off later in your phone\'s '
          'settings; the rest of the app still works.',
    ),
    const LegalSection(
      'Users under 18',
      'JaKnow is for everyone who wants to improve their general '
          'knowledge: students, people preparing for exams, and anyone '
          'curious. If you are under 18, please use JaKnow with the '
          'permission of a parent or guardian. Parents and guardians can ask '
          'us to see or delete their child\'s information at any time (see '
          '"Contact us").',
    ),
    const LegalSection(
      'Keeping and deleting your information',
      'We keep your information while you have an account. You can delete '
          'your account and everything saved with it from Profile → '
          '"Delete my account". It is then removed from our server; backups '
          'are cleared within 30 days. Settings on your phone go away when '
          'you uninstall the app.',
    ),
    const LegalSection(
      'Keeping it safe',
      'Information travels to our server in encrypted form, and each '
          'account can only read and change its own data. No system is '
          'perfectly safe, so please keep your password to yourself.',
    ),
    const LegalSection(
      'Changes to this policy',
      'If we change this policy, we will update the date on this page, and '
          'tell you in the app if the change is important.',
    ),
    LegalSection('Contact us', _contact),
  ],
);

LegalDoc get termsOfUse => LegalDoc(
  title: 'Terms of Use',
  sections: [
    const LegalSection(
      'Welcome to JaKnow',
      'JaKnow is for everyone who wants to improve their general '
          'knowledge. By using JaKnow you agree to these terms. Please read '
          'them; they are short. If you are under 18, please read them with '
          'a parent or guardian, who agrees to them for you.',
    ),
    const LegalSection(
      'Your account',
      'Give your real first name and your own mobile number, and keep your '
          'password secret. One account is for one person. You are '
          'responsible for what happens in your account.',
    ),
    const LegalSection(
      'Be kind',
      'Names of groups you make are seen by their members. Do not use rude, '
          'hurtful or false words, and do not pretend to be someone else. '
          'Do not try to cheat the leaderboards, break the app, or reach '
          'other people\'s data.',
    ),
    const LegalSection(
      'Learning content',
      'Our lessons, quizzes and puzzles are written by JaKnow in our own '
          'words. They follow the topics of school classes and exams, but '
          'they are not official textbooks. We work hard to keep them '
          'correct, but mistakes can happen; for exams, also check your '
          'official books.',
    ),
    const LegalSection(
      'Boojho\'s AI answers',
      'Boojho uses AI to answer questions. AI can be wrong, so treat its '
          'answers as help, not as final truth. Please do not share private '
          'details, such as your address or passwords, with Boojho.',
    ),
    const LegalSection(
      'News and pictures',
      'News headlines and short summaries come from the newspapers named on '
          'each story, and "Read full story" opens their website. Photos in '
          'the picture quiz are shared freely by their owners; each one '
          'shows its credit and licence. Everything else in the app belongs '
          'to JaKnow: please do not copy it to sell or publish elsewhere.',
    ),
    const LegalSection(
      'Changes and ending',
      'JaKnow is free. We may add, change or stop features. We may close an '
          'account that breaks these terms. You can stop using JaKnow and '
          'delete your account at any time from Profile.',
    ),
    const LegalSection(
      'Law',
      'These terms follow the laws of India. If something goes wrong, '
          'please talk to us first; most problems can be fixed quickly.',
    ),
    LegalSection('Contact us', _contact),
  ],
);
