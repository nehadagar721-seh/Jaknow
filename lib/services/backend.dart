import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/daily_quiz.dart';
import '../data/library.dart';
import '../data/lessons.dart';
import '../data/news_stories.dart';
import '../data/picture_quiz.dart';
import '../data/quiz_questions.dart';
import '../data/study_levels.dart';

/// A user's saved details and progress (one row in Supabase's `profiles`).
class Profile {
  const Profile({
    required this.id,
    required this.name,
    required this.mobile,
    this.email = '',
    this.studentClass = '',
    this.level = 'Intermediate',
    this.dailyGoal = 5,
    this.streakDays = 0,
    this.bestStreak = 0,
    this.lastQuizDate,
    this.xp = 0,
    this.joined,
    this.bio = '',
    this.avatar = '',
  });

  final String id;

  /// A short "about me" line the user writes (up to [bioMaxLength] letters).
  final String bio;
  static const int bioMaxLength = 150;

  /// The chosen built-in avatar's id (see `lib/data/avatars.dart`);
  /// '' = show the round initial letter.
  final String avatar;
  final String name;
  final String mobile;

  /// The Google email for people who signed up with Google ('' otherwise).
  final String email;

  /// E.g. 'Class 7', 'College', 'Preparing for exams' ('' = not chosen).
  final String studentClass;

  /// 'Beginner', 'Intermediate' or 'Exam ready'.
  final String level;

  /// Questions per day: 5, 10 or 15.
  final int dailyGoal;

  /// Days in a row with the daily quiz done, up to [lastQuizDate].
  final int streakDays;
  final DateTime? lastQuizDate;

  /// The longest streak ever (for badges: it stays after a missed day).
  final int bestStreak;

  /// Total XP ever earned.
  final int xp;

  /// When the account was made.
  final DateTime? joined;

  /// The first word of the name, for greetings ("Namaste, Neha!").
  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  /// Has the daily quiz been done on [today]?
  bool doneOn(DateTime today) =>
      lastQuizDate != null && _sameDay(lastQuizDate!, today);

  /// The streak as it stands on [today]: it's lost if a whole day was missed.
  int currentStreak(DateTime today) {
    final last = lastQuizDate;
    if (last == null) return 0;
    final yesterday = _dateOnly(today).subtract(const Duration(days: 1));
    return _sameDay(last, today) || _sameDay(last, yesterday) ? streakDays : 0;
  }

  /// The profile after finishing the daily quiz on [today] with [correct]
  /// right answers: played yesterday → streak + 1; otherwise the streak
  /// starts again at 1. Already played today → nothing changes (later rounds
  /// are practice, so XP can't be farmed). Same rules as the server's
  /// record_daily_quiz (supabase/progress_and_leaderboard.sql).
  Profile afterQuiz({required int correct, required DateTime today}) {
    if (doneOn(today)) return this;
    final newStreak = currentStreak(today) + 1;
    return Profile(
      id: id,
      name: name,
      mobile: mobile,
      email: email,
      studentClass: studentClass,
      level: level,
      dailyGoal: dailyGoal,
      streakDays: newStreak,
      bestStreak: newStreak > bestStreak ? newStreak : bestStreak,
      lastQuizDate: _dateOnly(today),
      xp: xp + correct * xpPerCorrectAnswer,
      joined: joined,
      bio: bio,
      avatar: avatar,
    );
  }

  /// The same profile with a new XP total (used by test mode).
  Profile withXp(int newXp) => Profile(
    id: id,
    name: name,
    mobile: mobile,
    email: email,
    studentClass: studentClass,
    level: level,
    dailyGoal: dailyGoal,
    streakDays: streakDays,
    bestStreak: bestStreak,
    lastQuizDate: lastQuizDate,
    xp: newXp,
    joined: joined,
    bio: bio,
    avatar: avatar,
  );

  Profile copyWith({
    String? studentClass,
    String? level,
    int? dailyGoal,
    String? bio,
    String? avatar,
  }) => Profile(
    id: id,
    name: name,
    mobile: mobile,
    email: email,
    studentClass: studentClass ?? this.studentClass,
    level: level ?? this.level,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    streakDays: streakDays,
    bestStreak: bestStreak,
    lastQuizDate: lastQuizDate,
    xp: xp,
    joined: joined,
    bio: bio ?? this.bio,
    avatar: avatar ?? this.avatar,
  );

  factory Profile.fromRow(Map<String, dynamic> row, {String email = ''}) =>
      Profile(
        id: row['id'] as String,
        name: (row['name'] as String?) ?? '',
        mobile: (row['mobile'] as String?) ?? '',
        email: email,
        studentClass: (row['student_class'] as String?) ?? '',
        level: (row['level'] as String?) ?? 'Intermediate',
        dailyGoal: (row['daily_goal'] as int?) ?? 5,
        streakDays: (row['streak_days'] as int?) ?? 0,
        bestStreak:
            (row['best_streak'] as int?) ?? (row['streak_days'] as int?) ?? 0,
        lastQuizDate: row['last_quiz_date'] == null
            ? null
            : DateTime.parse(row['last_quiz_date'] as String),
        xp: (row['xp'] as int?) ?? 0,
        joined: row['created_at'] == null
            ? null
            : DateTime.parse(row['created_at'] as String).toLocal(),
        bio: (row['bio'] as String?) ?? '',
        avatar: (row['avatar'] as String?) ?? '',
      );

  /// A date as "2026-11-08", the way the database stores it.
  static String dateText(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// How far someone has got with one lesson.
class LessonProgress {
  const LessonProgress({
    this.bestScore = 0,
    this.completed = false,
    this.bookmarked = false,
  });

  final int bestScore;
  final bool completed;
  final bool bookmarked;
}

/// One row of the leaderboard.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.studentClass,
    required this.xp,
    required this.streak,
    required this.isMe,
  });

  final int rank;

  /// First name + last initial only, e.g. "Neha D." (privacy).
  final String name;
  final String studentClass;
  final int xp;
  final int streak;
  final bool isMe;

  /// "NEHA DAGAR" → "Neha D.", like the server's get_leaderboard.
  static String displayName(String fullName) {
    final words = fullName.trim().split(RegExp(r'\s+'));
    String cap(String w) =>
        w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase();
    final first = cap(words.first);
    return words.length > 1 && words[1].isNotEmpty
        ? '$first ${words[1][0].toUpperCase()}.'
        : first;
  }
}

/// The five weekly leagues, lowest first (index = the server's tier).
const leagueNames = ['Bronze', 'Silver', 'Gold', 'Emerald', 'Diamond'];
const leagueEmojis = ['🥉', '🥈', '🥇', '💚', '💎'];

/// Players moving up from a group of [size] (top 5, at most a third).
int leaguePromoteCount(int size) =>
    size <= 0 ? 0 : (size / 3).ceil().clamp(1, 5);

/// Players moving down from a group of [size] (bottom 5 of 10 or more).
int leagueDemoteCount(int size) => size >= 10 ? 5 : 0;

/// Your weekly league group (supabase/leagues.sql get_my_league).
class League {
  const League({required this.tier, this.lastTier, required this.rows});

  /// 0 Bronze … 4 Diamond.
  final int tier;

  /// Your league last week, or null if you weren't in one.
  final int? lastTier;

  /// Your group this week, best first (you included).
  final List<LeaderboardEntry> rows;
}

/// A group of friends, a class, a family, an office… with its own weekly
/// leaderboard (supabase/groups.sql). Others join with its [code].
class StudyGroup {
  const StudyGroup({
    required this.id,
    required this.name,
    required this.code,
    required this.members,
    required this.isOwner,
  });

  final int id;
  final String name;

  /// 6 letters/numbers, e.g. "K7QM2X".
  final String code;
  final int members;

  /// You made it.
  final bool isOwner;

  static StudyGroup fromRow(dynamic row) => StudyGroup(
    id: (row['id'] as num).toInt(),
    name: row['name'] as String? ?? '',
    code: row['code'] as String? ?? '',
    members: (row['members'] as num?)?.toInt() ?? 1,
    isOwner: row['is_owner'] as bool? ?? false,
  );

  /// Messages for the server's 'group:…' errors (shown with tr()).
  static const errorMessages = {
    'group:login': 'Please log in to use groups.',
    'group:name': 'Give your group a name of 2 to 40 letters.',
    'group:too_many':
        'You can be in up to 10 groups. Leave one to join another.',
    'group:too_many_today': 'You’ve made 5 groups today. Try again tomorrow.',
    'group:not_found': 'No group has that code. Check it and try again.',
    'group:full': 'That group is full (200 people).',
  };

  /// Cleans a typed code: "k7q-m2x " → "K7QM2X".
  static String cleanCode(String text) =>
      text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
}

/// Something went wrong, with a message that can be shown to the user.
class BackendException implements Exception {
  const BackendException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Everything the app asks of its backend: accounts and saved profiles.
///
/// Screens only use `Backend.instance`, never Supabase directly, so the
/// backend can be swapped (and tests can use [MemoryBackend]).
abstract class Backend {
  /// The backend the whole app uses. Set by [setUp] when the app starts.
  static Backend instance = MemoryBackend();

  /// Becomes true when a "Continue with Google" login came back with an
  /// error (e.g. a wrong Google setting in Supabase). The app then shows
  /// a message instead of silently starting again from the beginning.
  static final ValueNotifier<bool> googleSignInFailed = ValueNotifier(false);

  /// True if [uri] is a page Supabase sent back to after a failed login
  /// (it carries `error` and `error_description` or `error_code`, in the
  /// address itself or after the #).
  static bool urlHasSignInError(Uri uri) {
    bool has(Map<String, String> p) =>
        p.containsKey('error') &&
        (p.containsKey('error_description') || p.containsKey('error_code'));
    Map<String, String> fragment = const {};
    try {
      fragment = Uri.splitQueryString(uri.fragment);
    } catch (_) {}
    return has(uri.queryParameters) || has(fragment);
  }

  /// Connects to Supabase if the app was started with the project's
  /// address and key (`--dart-define-from-file=env.json`), otherwise uses
  /// test mode. Also logs the user back in if they were logged in before.
  static Future<void> setUp() async {
    const url = String.fromEnvironment('SUPABASE_URL');
    const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    if (url.isEmpty || key.isEmpty) {
      debugPrint('JaKnow: no Supabase settings, running in test mode.');
      instance = MemoryBackend();
    } else {
      try {
        // On the web, coming back from a failed Google login reloads the
        // page with the error in its address.
        if (kIsWeb && urlHasSignInError(Uri.base)) {
          googleSignInFailed.value = true;
        }
        await Supabase.initialize(url: url, publishableKey: key);
        instance = SupabaseBackend(Supabase.instance.client);
      } catch (error) {
        debugPrint('JaKnow: could not start Supabase ($error); test mode.');
        instance = MemoryBackend();
      }
    }
    await instance.restoreSession();
  }

  /// true when connected to a real Supabase project.
  bool get isConnected;

  /// The logged-in user's profile, or null if nobody is logged in.
  Profile? get currentProfile;

  /// Loads the profile of a user who was already logged in.
  Future<Profile?> restoreSession();

  Future<Profile> signUp({
    required String name,
    required String mobile,
    required String password,
  });

  Future<Profile> logIn({required String mobile, required String password});

  Future<void> logOut();

  /// Deletes the logged-in account and everything saved with it on the
  /// server (supabase/delete_account.sql), then logs out. Can't be undone.
  Future<void> deleteAccount();

  /// Starts "Continue with Google": opens Google's sign-in page.
  /// On the web the page reloads afterwards (main.dart picks up the login);
  /// on phones, [profileChanges] gets the new profile when the user is back.
  Future<void> startGoogleSignIn();

  /// Tells screens when someone has just logged in (e.g. back from Google).
  ValueNotifier<Profile?> get profileChanges;

  /// Saves the class, level and daily goal from [profile].
  Future<Profile> saveChoices(Profile profile);

  /// Saves the logged-in user's bio and avatar ("about me").
  Future<Profile> saveAboutMe({required String bio, required String avatar});

  /// Saves [bytes] (a small JPEG or PNG) as the logged-in user's profile
  /// photo. Their avatar becomes 'photo:<time>' (the time makes a fresh
  /// photo show at once, not an old copy).
  Future<Profile> savePhoto(Uint8List bytes);

  /// The logged-in user's photo for an avatar value from [savePhoto], or
  /// null if there is none. The same Future is given back each time.
  Future<Uint8List?> photoBytes(String avatar);

  /// Saves the daily quiz result. The server works out streak and XP.
  Future<Profile> recordQuiz({required int correct, required int total});

  /// Saves a lesson quiz result. Returns the XP earned, which is only for
  /// beating your best score in that lesson.
  Future<int> recordLessonQuiz({
    required String lessonId,
    required int correct,
    required int total,
  });

  /// Progress in every lesson started, by lesson ID.
  Future<Map<String, LessonProgress>> lessonProgress();

  Future<void> setLessonBookmark(String lessonId, bool on);

  /// Top 50 (and your own row): XP this week, or all time.
  Future<List<LeaderboardEntry>> leaderboard({required bool thisWeek});

  /// Your weekly league group (joins this week's group if needed).
  Future<League> myLeague();

  /// XP this week for players in your class only (top 50 + you).
  Future<List<LeaderboardEntry>> classLeaderboard();

  /// The groups you're in, newest first.
  Future<List<StudyGroup>> myGroups();

  /// Makes a group (you're its first member) and gives it a join code.
  Future<StudyGroup> createGroup(String name);

  /// Joins the group with [code]; throws if there's no such group.
  Future<StudyGroup> joinGroup(String code);

  /// Leaves a group (the last one out deletes it).
  Future<void> leaveGroup(int groupId);

  /// This week's XP for everyone in one of your groups.
  Future<List<LeaderboardEntry>> groupLeaderboard(int groupId);

  /// All courses and lessons from the server, or null if there's no server
  /// (test mode) or it can't be reached: then the app uses its built-in copy.
  Future<List<Course>?> fetchLibrary();

  /// The picture-quiz sets from the server (supabase/pictures.sql), with
  /// pictures that were added after this app was built. Null if the
  /// server can't be reached: the app then uses its built-in pictures.
  Future<List<PictureSet>?> fetchPictureSets();

  /// Published news stories from the last 7 days (India date), newest day
  /// first and in their order within each day. Null if there are none or
  /// the server can't be reached (the app then shows samples).
  Future<List<NewsStory>?> fetchNews();

  /// The signed-in user's saved news stories, newest save first
  /// (empty if nobody is logged in).
  Future<List<NewsStory>> savedNews();

  /// Saves (🔖) a published real story, or removes it from Saved.
  Future<void> setNewsSaved(int newsId, bool saved);

  /// True if the signed-in user may approve news (checked by the server).
  Future<bool> isNewsAdmin();

  /// Today's and yesterday's collected stories, drafts and published.
  /// News admins only.
  Future<List<AdminNewsItem>> adminNews();

  /// Publishes a story at place [sort] (0 = top story), or takes it back
  /// to draft. News admins only.
  Future<void> setNewsPublished(
    int id, {
    required bool published,
    int sort = 0,
  });

  /// Boojho's AI answer to [question], from the lessons with [lessonIds]
  /// first (best match first; may be empty), in [language] ('en' or 'hi').
  /// When the lessons don't have it, the AI answers from general knowledge
  /// (only when sure) and `fromLesson` is false.
  /// [history] is the chat so far: (true if Boojho said it, text), so
  /// follow-up questions make sense.
  /// Returns null if the AI can't answer right now (no internet, not set
  /// up, free daily limit used up, or test mode); the chat then answers
  /// from the lesson itself.
  Future<BoojhoAnswer?> askBoojho({
    required String question,
    required String language,
    required List<String> lessonIds,
    List<(bool, String)> history = const [],
  });

  /// The hidden login address made from a mobile number. Supabase's own
  /// mobile login needs paid SMS, so we use this instead; nothing is ever
  /// sent to it.
  static String loginEmail(String mobile) => '$mobile@phone.jaknow.app';
}

/// Boojho's AI answer, and whether it came from the lessons sent (only
/// then does the chat show "From the lesson").
typedef BoojhoAnswer = ({String text, bool fromLesson});

// ---------- The real backend: Supabase ----------

class SupabaseBackend implements Backend {
  SupabaseBackend(this._client) {
    // Coming back from Google on a phone: load the profile and tell screens.
    _client.auth.onAuthStateChange.listen(
      (state) async {
        final user = state.session?.user;
        if (state.event == AuthChangeEvent.signedIn &&
            user != null &&
            _profile?.id != user.id) {
          try {
            _profile = await _loadProfile(user.id);
            profileChanges.value = _profile;
          } catch (error) {
            debugPrint('JaKnow: could not load the profile ($error).');
          }
        }
      },
      // On a phone, a failed Google login comes back to the app as an
      // error here. Only counted right after "Continue with Google", so
      // other problems (e.g. no internet) don't show the Google message.
      onError: (Object error) {
        debugPrint('JaKnow: login problem ($error).');
        if (_googleStarted) {
          _googleStarted = false;
          Backend.googleSignInFailed.value = true;
        }
      },
    );
  }

  final SupabaseClient _client;

  /// True from "Continue with Google" until the login comes back.
  bool _googleStarted = false;
  Profile? _profile;

  @override
  final ValueNotifier<Profile?> profileChanges = ValueNotifier(null);

  /// Where Google sends people back to: the same web page, or the app
  /// itself on phones (see AndroidManifest.xml and Info.plist).
  // Only the return link after Google login. It is NOT the app ID (that is
  // in.jaknow.app); kept as it is so Supabase's saved redirect still works.
  static const String appRedirect = 'com.example.jaknow://login-callback';

  @override
  Future<void> startGoogleSignIn() async {
    _googleStarted = true;
    await _guard(
      () => _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? Uri.base.origin : appRedirect,
      ),
    );
  }

  @override
  bool get isConnected => true;

  @override
  Profile? get currentProfile => _profile;

  @override
  Future<Profile?> restoreSession() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    try {
      return _profile = await _loadProfile(user.id);
    } catch (error) {
      debugPrint('JaKnow: could not load the profile ($error).');
      return null;
    }
  }

  @override
  Future<Profile> signUp({
    required String name,
    required String mobile,
    required String password,
  }) async {
    final response = await _guard(
      () => _client.auth.signUp(
        email: Backend.loginEmail(mobile),
        password: password,
        data: {'name': name, 'mobile': mobile},
      ),
    );
    final user = response.user;
    if (response.session == null || user == null) {
      // Supabase is still set to confirm emails (see supabase/SETUP.md).
      throw const BackendException(
        'Almost there! In Supabase, turn off “Confirm email” '
        '(see supabase/SETUP.md), then try again.',
      );
    }
    final profile = await _guard(() => _loadProfile(user.id));
    _profile = profile;
    return profile;
  }

  @override
  Future<Profile> logIn({
    required String mobile,
    required String password,
  }) async {
    final response = await _guard(
      () => _client.auth.signInWithPassword(
        email: Backend.loginEmail(mobile),
        password: password,
      ),
    );
    final profile = await _guard(() => _loadProfile(response.user!.id));
    _profile = profile;
    return profile;
  }

  @override
  Future<void> logOut() async {
    await _guard(() => _client.auth.signOut());
    _profile = null;
  }

  @override
  Future<void> deleteAccount() async {
    final me = _requireProfile();
    // The photo first: storage files can't be deleted from SQL.
    try {
      await _client.storage.from('avatars').remove([_photoPath(me.id)]);
    } catch (_) {
      // No photo, or it's already gone: carry on.
    }
    await _guard(() => _client.rpc('delete_my_account'));
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      // The login no longer exists on the server; local sign-out is enough.
    }
    _photos.clear();
    _profile = null;
  }

  @override
  Future<Profile> saveChoices(Profile profile) async {
    final row = await _guard(
      () => _client
          .from('profiles')
          .update({
            'student_class': profile.studentClass,
            'level': profile.level,
            'daily_goal': profile.dailyGoal,
          })
          .eq('id', profile.id)
          .select()
          .single(),
    );
    return _profile = Profile.fromRow(row, email: _profile?.email ?? '');
  }

  @override
  Future<Profile> saveAboutMe({
    required String bio,
    required String avatar,
  }) async {
    final current = _requireProfile();
    final row = await _guard(
      () => _client
          .from('profiles')
          .update({'bio': bio, 'avatar': avatar})
          .eq('id', current.id)
          .select()
          .single(),
    );
    return _profile = Profile.fromRow(row, email: current.email);
  }

  /// Photos are private: each user's lives in their own folder of the
  /// 'avatars' bucket (supabase/profile_photos.sql).
  String _photoPath(String userId) => '$userId/avatar';
  final Map<String, Future<Uint8List?>> _photos = {};

  @override
  Future<Profile> savePhoto(Uint8List bytes) async {
    final current = _requireProfile();
    await _guard(
      () => _client.storage
          .from('avatars')
          .uploadBinary(
            _photoPath(current.id),
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: isPng(bytes) ? 'image/png' : 'image/jpeg',
            ),
          ),
    );
    final avatar = photoAvatarNow();
    _photos[avatar] = Future.value(bytes);
    return saveAboutMe(bio: current.bio, avatar: avatar);
  }

  @override
  Future<Uint8List?> photoBytes(String avatar) {
    final me = _profile;
    if (!isPhotoAvatar(avatar) || me == null) return Future.value(null);
    return _photos[avatar] ??= _client.storage
        .from('avatars')
        .download(_photoPath(me.id))
        .then<Uint8List?>((b) => b)
        .catchError((Object _) => null);
  }

  @override
  Future<Profile> recordQuiz({required int correct, required int total}) async {
    final current = _requireProfile();
    final row = await _guard(
      () => _client.rpc(
        'record_daily_quiz',
        params: {'p_correct': correct, 'p_total': total},
      ),
    );
    return _profile = Profile.fromRow(
      Map<String, dynamic>.from(row as Map),
      email: current.email,
    );
  }

  @override
  Future<int> recordLessonQuiz({
    required String lessonId,
    required int correct,
    required int total,
  }) async {
    final current = _requireProfile();
    final earned = await _guard(
      () => _client.rpc(
        'record_lesson_quiz',
        params: {
          'p_lesson_id': lessonId,
          'p_correct': correct,
          'p_total': total,
        },
      ),
    );
    _profile = await _guard(() => _loadProfile(current.id)); // new XP total
    return (earned as num).toInt();
  }

  @override
  Future<Map<String, LessonProgress>> lessonProgress() async {
    if (_profile == null) return {};
    final rows = await _guard(() => _client.from('lesson_progress').select());
    return {
      for (final row in rows)
        row['lesson_id'] as String: LessonProgress(
          bestScore: (row['best_score'] as int?) ?? 0,
          completed: row['completed_at'] != null,
          bookmarked: (row['bookmarked'] as bool?) ?? false,
        ),
    };
  }

  @override
  Future<void> setLessonBookmark(String lessonId, bool on) async {
    _requireProfile();
    await _guard(
      () => _client.rpc(
        'set_lesson_bookmark',
        params: {'p_lesson_id': lessonId, 'p_on': on},
      ),
    );
  }

  @override
  Future<List<LeaderboardEntry>> leaderboard({required bool thisWeek}) async {
    _requireProfile();
    final rows = await _guard(
      () => _client.rpc(
        'get_leaderboard',
        params: {'p_period': thisWeek ? 'week' : 'all'},
      ),
    );
    return [
      for (final row in rows as List)
        LeaderboardEntry(
          rank: (row['rank'] as num).toInt(),
          name: row['display_name'] as String? ?? '',
          studentClass: row['student_class'] as String? ?? '',
          xp: (row['xp'] as num?)?.toInt() ?? 0,
          streak: (row['streak'] as num?)?.toInt() ?? 0,
          isMe: row['is_me'] as bool? ?? false,
        ),
    ];
  }

  static LeaderboardEntry _entryFromRow(dynamic row) => LeaderboardEntry(
    rank: (row['rank'] as num).toInt(),
    name: row['display_name'] as String? ?? '',
    studentClass: row['student_class'] as String? ?? '',
    xp: (row['xp'] as num?)?.toInt() ?? 0,
    streak: (row['streak'] as num?)?.toInt() ?? 0,
    isMe: row['is_me'] as bool? ?? false,
  );

  @override
  Future<League> myLeague() async {
    _requireProfile();
    final rows = await _guard(() => _client.rpc('get_my_league')) as List;
    final first = rows.isEmpty ? null : rows.first;
    return League(
      tier: (first?['tier'] as num?)?.toInt() ?? 0,
      lastTier: (first?['last_tier'] as num?)?.toInt(),
      rows: [for (final row in rows) _entryFromRow(row)],
    );
  }

  @override
  Future<List<LeaderboardEntry>> classLeaderboard() async {
    _requireProfile();
    final rows = await _guard(() => _client.rpc('get_class_leaderboard'));
    return [for (final row in rows as List) _entryFromRow(row)];
  }

  /// Like _guard, but the server's 'group:…' errors become their message.
  Future<T> _groupGuard<T>(Future<T> Function() call) async {
    _requireProfile();
    try {
      return await call();
    } on PostgrestException catch (e) {
      final message = StudyGroup.errorMessages[e.message];
      if (message != null) throw BackendException(message);
      return _guard(() => Future<T>.error(e));
    } catch (e) {
      return _guard(() => Future<T>.error(e));
    }
  }

  @override
  Future<List<StudyGroup>> myGroups() async {
    final rows = await _groupGuard(() => _client.rpc('my_groups'));
    return [for (final row in rows as List) StudyGroup.fromRow(row)];
  }

  @override
  Future<StudyGroup> createGroup(String name) async {
    final rows = await _groupGuard(
      () => _client.rpc('create_group', params: {'p_name': name}),
    );
    return StudyGroup.fromRow((rows as List).first);
  }

  @override
  Future<StudyGroup> joinGroup(String code) async {
    final rows = await _groupGuard(
      () => _client.rpc('join_group', params: {'p_code': code}),
    );
    return StudyGroup.fromRow((rows as List).first);
  }

  @override
  Future<void> leaveGroup(int groupId) async {
    await _groupGuard(
      () => _client.rpc('leave_group', params: {'p_group': groupId}),
    );
  }

  @override
  Future<List<LeaderboardEntry>> groupLeaderboard(int groupId) async {
    final rows = await _groupGuard(
      () => _client.rpc('get_group_leaderboard', params: {'p_group': groupId}),
    );
    return [for (final row in rows as List) _entryFromRow(row)];
  }

  @override
  Future<List<PictureSet>?> fetchPictureSets() async {
    try {
      final setRows = await _client.from('picture_sets').select().order('sort');
      final rows = await _client
          .from('picture_questions')
          .select()
          .order('added_on', ascending: false);
      return picturesFromRows(
        setRows,
        rows,
        (path) => _client.storage.from('pictures').getPublicUrl(path),
      );
    } catch (_) {
      return null; // offline or not set up: use the built-in pictures
    }
  }

  @override
  Future<List<Course>?> fetchLibrary() async {
    try {
      final courseRows = await _client.from('courses').select().order('sort');
      final lessonRows = await _client
          .from('lessons')
          .select()
          .not('course_id', 'is', null)
          .order('sort');
      final courses = [
        for (final c in courseRows)
          Course(
            id: c['id'] as String,
            title: c['title'] as String,
            subject: c['subject'] as String,
            section: c['section'] == 'class'
                ? CourseSection.forClass
                : CourseSection.explore,
            studentClass: c['student_class'] as String? ?? '',
            collection: c['collection'] as String? ?? '',
            description: c['description'] as String? ?? '',
            lessons: [
              for (final l in lessonRows)
                if (l['course_id'] == c['id']) _lessonFromRow(l),
            ],
          ),
      ];
      return courses.where((c) => c.lessons.isNotEmpty).toList();
    } catch (error) {
      debugPrint('JaKnow: could not load the library ($error).');
      return null;
    }
  }

  @override
  Future<List<NewsStory>?> fetchNews() async {
    try {
      final rows = await _client
          .from('news_items')
          .select()
          .eq('status', 'published')
          .gte(
            'news_date',
            _isoDate(indiaToday().subtract(const Duration(days: 6))),
          )
          .order('news_date', ascending: false)
          .order('sort')
          .order('id')
          .limit(100);
      if (rows.isEmpty) return null;
      return [for (final r in rows) newsFromRow(r)];
    } catch (error) {
      debugPrint('JaKnow: could not load the news ($error).');
      return null;
    }
  }

  @override
  Future<List<NewsStory>> savedNews() async {
    if (_profile == null) return const [];
    final rows = await _guard(
      () => _client
          .from('news_saves')
          .select('saved_at, news_items(*)')
          .order('saved_at', ascending: false),
    );
    return [
      for (final r in rows)
        if (r['news_items'] case final Map<String, dynamic> story)
          newsFromRow(story),
    ];
  }

  @override
  Future<void> setNewsSaved(int newsId, bool saved) async {
    _requireProfile();
    await _guard(
      () => saved
          ? _client.from('news_saves').upsert({
              'news_id': newsId,
            }, ignoreDuplicates: true)
          : _client.from('news_saves').delete().eq('news_id', newsId),
    );
  }

  @override
  Future<BoojhoAnswer?> askBoojho({
    required String question,
    required String language,
    required List<String> lessonIds,
    List<(bool, String)> history = const [],
  }) async {
    try {
      final res = await _client.functions
          .invoke(
            'ask-boojho',
            body: {
              'question': question,
              'language': language,
              'lessonIds': lessonIds,
              'history': [
                for (final (fromBoojho, text) in history)
                  {'from': fromBoojho ? 'boojho' : 'user', 'text': text},
              ],
            },
          )
          .timeout(const Duration(seconds: 30));
      final data = res.data;
      final answer = data is Map ? data['answer'] : null;
      if (answer is! String || answer.trim().isEmpty) return null;
      return (
        text: answer.trim(),
        fromLesson: data['fromLesson'] != false && lessonIds.isNotEmpty,
      );
    } catch (error) {
      debugPrint('JaKnow: Boojho AI unavailable ($error).');
      return null;
    }
  }

  @override
  Future<bool> isNewsAdmin() async {
    if (_client.auth.currentUser == null) return false;
    try {
      return await _client.rpc('is_news_admin') == true;
    } catch (error) {
      debugPrint('JaKnow: could not check news admin ($error).');
      return false;
    }
  }

  @override
  Future<List<AdminNewsItem>> adminNews() async {
    final rows = await _guard(() async {
      final data = await _client.rpc('admin_news_list');
      return List<Map<String, dynamic>>.from(data as List);
    });
    return [
      for (final r in rows)
        AdminNewsItem(
          id: (r['id'] as num).toInt(),
          story: newsFromRow(r),
          published: r['status'] == 'published',
          sort: (r['sort'] as num?)?.toInt() ?? 0,
        ),
    ];
  }

  @override
  Future<void> setNewsPublished(
    int id, {
    required bool published,
    int sort = 0,
  }) async {
    await _guard(
      () => _client.rpc(
        'admin_set_news',
        params: {'p_id': id, 'p_published': published, 'p_sort': sort},
      ),
    );
  }

  static String _isoDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// One `news_items` row → a [NewsStory].
  static NewsStory newsFromRow(Map<String, dynamic> row) {
    final summary = (row['summary'] as String? ?? '').trim();
    return NewsStory(
      category: row['category'] as String? ?? 'National',
      headline: row['headline'] as String? ?? '',
      minutes: 1,
      paragraphs: summary.isEmpty ? const [] : [summary],
      source: row['source'] as String?,
      url: row['url'] as String?,
      date: DateTime.tryParse(row['news_date'] as String? ?? ''),
      id: (row['id'] as num?)?.toInt(),
    );
  }

  static Lesson _lessonFromRow(Map<String, dynamic> row) => Lesson(
    id: row['id'] as String,
    topic: row['subject'] as String? ?? '',
    unit: row['unit'] as String? ?? '',
    title: row['title'] as String? ?? '',
    boojhoIntro: row['boojho_intro'] as String? ?? '',
    keyPoints: List<String>.from(row['key_points'] as List? ?? const []),
    remember: row['remember'] as String? ?? '',
    sections: [
      for (final s in row['sections'] as List? ?? const [])
        LessonSection(s['heading'] as String, s['text'] as String),
    ],
    quiz: [
      for (final q in row['quiz'] as List? ?? const [])
        QuizQuestion(
          topic: q['topic'] as String? ?? '',
          question: q['question'] as String,
          options: List<String>.from(q['options'] as List),
          correctIndex: q['correct_index'] as int,
          explanation: q['explanation'] as String? ?? '',
        ),
    ],
  );

  Profile _requireProfile() {
    final current = _profile;
    if (current == null) {
      throw const BackendException('Please log in to save your progress.');
    }
    return current;
  }

  Future<Profile> _loadProfile(String id) async {
    final row = await _client.from('profiles').select().eq('id', id).single();
    // Show the email only for Google accounts, not our hidden phone address.
    final email = _client.auth.currentUser?.email ?? '';
    return Profile.fromRow(
      row,
      email: email.endsWith('@phone.jaknow.app') ? '' : email,
    );
  }

  /// Runs a Supabase call and turns its errors into friendly messages.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on AuthException catch (e) {
      throw BackendException(friendlyAuthMessage(e.code, e.message));
    } on PostgrestException catch (e) {
      debugPrint('JaKnow database error: ${e.code} ${e.message}');
      throw const BackendException(
        'Something went wrong saving your details. '
        'Is the database set up (supabase/schema.sql)?',
      );
    } catch (e) {
      debugPrint('JaKnow backend error: $e');
      throw const BackendException(
        'Can’t reach JaKnow right now. Check your internet and try again.',
      );
    }
  }

  /// Turns Supabase's sign-in errors into messages for the user.
  @visibleForTesting
  static String friendlyAuthMessage(String? code, String message) {
    final text = message.toLowerCase();
    if (code == 'user_already_exists' || text.contains('already registered')) {
      return 'This mobile number already has an account. Please log in.';
    }
    if (code == 'invalid_credentials' || text.contains('invalid login')) {
      return 'Wrong mobile number or password.';
    }
    // Supabase refuses to email our made-up login address. That only
    // happens while "Confirm email" is still on.
    if (code == 'email_address_invalid' || code == 'email_not_confirmed') {
      return 'In Supabase, turn off “Confirm email” (see supabase/SETUP.md).';
    }
    if (code == 'over_request_rate_limit' || text.contains('rate limit')) {
      return 'Too many tries. Please wait a minute and try again.';
    }
    return message;
  }
}

// ---------- Test mode: everything in memory ----------

/// Works like the real backend, but forgets everything when the app
/// closes. Used when Supabase isn't set up yet, and in the app's tests.
class MemoryBackend implements Backend {
  final Map<String, (String password, Profile profile)> _accounts = {};
  Profile? _profile;

  @override
  final ValueNotifier<Profile?> profileChanges = ValueNotifier(null);

  @override
  Future<List<Course>?> fetchLibrary() async => null; // use the built-in copy

  /// Test mode: picture sets "from the server" (null = built-in only).
  List<PictureSet>? serverPictures;

  @override
  Future<List<PictureSet>?> fetchPictureSets() async => serverPictures;

  @override
  Future<List<NewsStory>?> fetchNews() async => null; // use the samples

  /// Test mode: set to true (and fill [newsItems]) to try the Approve
  /// screen without Supabase.
  bool newsAdmin = false;
  final List<AdminNewsItem> newsItems = [];

  /// Test mode: published stories that can be saved, found by id.
  final List<NewsStory> savableNews = [];
  final Map<String, List<int>> _savedNews = {};

  @override
  Future<List<NewsStory>> savedNews() async {
    final me = _profile;
    if (me == null) return const [];
    final ids = _savedNews[me.mobile] ?? const [];
    return [
      for (final id in ids.reversed)
        ...savableNews.where((s) => s.id == id).take(1),
    ];
  }

  @override
  Future<void> setNewsSaved(int newsId, bool saved) async {
    final me = _requireProfile();
    final ids = _savedNews.putIfAbsent(me.mobile, () => []);
    ids.remove(newsId);
    if (saved) ids.add(newsId);
  }

  /// Tests can set this to play Boojho's AI; null = AI unavailable.
  /// Its answer counts as "from the lesson" when lesson ids were sent.
  String? Function(String question, List<String> lessonIds)? boojhoAi;

  /// The history sent with the last AI question (tests).
  List<(bool, String)> lastBoojhoHistory = const [];

  @override
  Future<BoojhoAnswer?> askBoojho({
    required String question,
    required String language,
    required List<String> lessonIds,
    List<(bool, String)> history = const [],
  }) async {
    lastBoojhoHistory = history;
    final text = boojhoAi?.call(question, lessonIds);
    return text == null ? null : (text: text, fromLesson: lessonIds.isNotEmpty);
  }

  @override
  Future<bool> isNewsAdmin() async => newsAdmin;

  @override
  Future<List<AdminNewsItem>> adminNews() async {
    if (!newsAdmin) {
      throw const BackendException('Only news admins can do this');
    }
    return List.of(newsItems);
  }

  @override
  Future<void> setNewsPublished(
    int id, {
    required bool published,
    int sort = 0,
  }) async {
    if (!newsAdmin) {
      throw const BackendException('Only news admins can do this');
    }
    final i = newsItems.indexWhere((n) => n.id == id);
    if (i < 0) return;
    newsItems[i] = AdminNewsItem(
      id: id,
      story: newsItems[i].story,
      published: published,
      sort: sort,
    );
  }

  @override
  Future<void> startGoogleSignIn() async {
    throw const BackendException(
      'Google sign-in needs Supabase. Run the app with '
      '--dart-define-from-file=env.json.',
    );
  }

  @override
  bool get isConnected => false;

  @override
  Profile? get currentProfile => _profile;

  @override
  Future<Profile?> restoreSession() async => _profile;

  @override
  Future<Profile> signUp({
    required String name,
    required String mobile,
    required String password,
  }) async {
    if (_accounts.containsKey(mobile)) {
      throw const BackendException(
        'This mobile number already has an account. Please log in.',
      );
    }
    final profile = Profile(
      id: 'test-$mobile',
      name: name,
      mobile: mobile,
      joined: DateTime.now(),
    );
    _accounts[mobile] = (password, profile);
    return _profile = profile;
  }

  @override
  Future<Profile> logIn({
    required String mobile,
    required String password,
  }) async {
    final account = _accounts[mobile];
    if (account == null || account.$1 != password) {
      throw const BackendException('Wrong mobile number or password.');
    }
    return _profile = account.$2;
  }

  @override
  Future<void> logOut() async => _profile = null;

  @override
  Future<void> deleteAccount() async {
    final me = _requireProfile();
    _accounts.remove(me.mobile);
    for (final g in _groups.values) {
      g.$4.remove(me.mobile);
    }
    _groups.removeWhere((_, g) => g.$4.isEmpty);
    _profile = null;
  }

  @override
  Future<Profile> saveChoices(Profile profile) async => _store(profile);

  @override
  Future<Profile> saveAboutMe({
    required String bio,
    required String avatar,
  }) async {
    final current = _profile;
    if (current == null) throw const BackendException('Please log in first.');
    return _store(current.copyWith(bio: bio, avatar: avatar));
  }

  /// Test mode: photos are kept in memory, per mobile number.
  final Map<String, Uint8List> _photos = {};

  @override
  Future<Profile> savePhoto(Uint8List bytes) async {
    final current = _profile;
    if (current == null) throw const BackendException('Please log in first.');
    _photos[current.mobile] = bytes;
    return saveAboutMe(bio: current.bio, avatar: photoAvatarNow());
  }

  final Map<String, Future<Uint8List?>> _photoFutures = {};

  @override
  Future<Uint8List?> photoBytes(String avatar) {
    final me = _profile;
    if (!isPhotoAvatar(avatar) || me == null) return Future.value(null);
    return _photoFutures[avatar] ??= Future.value(_photos[me.mobile]);
  }

  /// Lesson progress and XP history, per mobile number.
  final Map<String, Map<String, LessonProgress>> _lessons = {};
  final List<(String mobile, int xp, DateTime when)> _xpLog = [];

  Profile _requireProfile() {
    final current = _profile;
    if (current == null) {
      throw const BackendException('Please log in to save your progress.');
    }
    return current;
  }

  @override
  Future<Profile> recordQuiz({required int correct, required int total}) async {
    final current = _requireProfile();
    final next = current.afterQuiz(correct: correct, today: DateTime.now());
    if (next.xp > current.xp) {
      _xpLog.add((current.mobile, next.xp - current.xp, DateTime.now()));
    }
    return _store(next);
  }

  @override
  Future<int> recordLessonQuiz({
    required String lessonId,
    required int correct,
    required int total,
  }) async {
    final current = _requireProfile();
    final mine = _lessons.putIfAbsent(current.mobile, () => {});
    final before = mine[lessonId] ?? const LessonProgress();
    final earned =
        (correct - before.bestScore).clamp(0, total) * xpPerCorrectAnswer;
    mine[lessonId] = LessonProgress(
      bestScore: correct > before.bestScore ? correct : before.bestScore,
      completed: true,
      bookmarked: before.bookmarked,
    );
    if (earned > 0) {
      _xpLog.add((current.mobile, earned, DateTime.now()));
      _store(current.withXp(current.xp + earned));
    }
    return earned;
  }

  @override
  Future<Map<String, LessonProgress>> lessonProgress() async {
    final current = _profile;
    return current == null ? {} : {...?_lessons[current.mobile]};
  }

  @override
  Future<void> setLessonBookmark(String lessonId, bool on) async {
    final current = _requireProfile();
    final mine = _lessons.putIfAbsent(current.mobile, () => {});
    final before = mine[lessonId] ?? const LessonProgress();
    mine[lessonId] = LessonProgress(
      bestScore: before.bestScore,
      completed: before.completed,
      bookmarked: on,
    );
  }

  @override
  Future<List<LeaderboardEntry>> leaderboard({required bool thisWeek}) async {
    final me = _requireProfile();
    final now = DateTime.now();
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final scores = [
      for (final (_, profile) in _accounts.values)
        (
          profile,
          thisWeek
              ? _xpLog
                    .where(
                      (e) => e.$1 == profile.mobile && !e.$3.isBefore(monday),
                    )
                    .fold<int>(0, (sum, e) => sum + e.$2)
              : profile.xp,
        ),
    ]..removeWhere((e) => e.$2 == 0 && e.$1.mobile != me.mobile);
    scores.sort((a, b) => b.$2.compareTo(a.$2));
    return [
      for (var i = 0; i < scores.length; i++)
        LeaderboardEntry(
          // Equal scores share a rank, like the server.
          rank: scores.indexWhere((e) => e.$2 == scores[i].$2) + 1,
          name: LeaderboardEntry.displayName(scores[i].$1.name),
          studentClass: scores[i].$1.studentClass,
          xp: scores[i].$2,
          streak: scores[i].$1.currentStreak(now),
          isMe: scores[i].$1.mobile == me.mobile,
        ),
    ];
  }

  /// Test mode: everyone is in one Bronze group (there is no last week).
  @override
  Future<League> myLeague() async {
    final rows = await leaderboard(thisWeek: true);
    return League(tier: 0, rows: rows);
  }

  @override
  Future<List<LeaderboardEntry>> classLeaderboard() async {
    final me = _requireProfile();
    if (me.studentClass.isEmpty) return [];
    final rows = (await leaderboard(thisWeek: true))
        .where((e) => e.studentClass == me.studentClass)
        .toList();
    return [
      for (final e in rows)
        LeaderboardEntry(
          rank: rows.indexWhere((r) => r.xp == e.xp) + 1,
          name: e.name,
          studentClass: e.studentClass,
          xp: e.xp,
          streak: e.streak,
          isMe: e.isMe,
        ),
    ];
  }

  /// Test mode groups: id → (name, code, owner mobile, member mobiles).
  final Map<int, (String, String, String, List<String>)> _groups = {};
  int _groupCodeSeed = 0;

  StudyGroup _groupFor(int id, String me) {
    final g = _groups[id]!;
    return StudyGroup(
      id: id,
      name: g.$1,
      code: g.$2,
      members: g.$4.length,
      isOwner: g.$3 == me,
    );
  }

  @override
  Future<List<StudyGroup>> myGroups() async {
    final me = _requireProfile().mobile;
    return [
      for (final id in _groups.keys.toList().reversed)
        if (_groups[id]!.$4.contains(me)) _groupFor(id, me),
    ];
  }

  @override
  Future<StudyGroup> createGroup(String name) async {
    final me = _requireProfile().mobile;
    final clean = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (clean.length < 2 || clean.length > 40) {
      throw BackendException(StudyGroup.errorMessages['group:name']!);
    }
    if ((await myGroups()).length >= 10) {
      throw BackendException(StudyGroup.errorMessages['group:too_many']!);
    }
    final id = _groups.length + 1;
    // Same letters as the server's codes (no 0/O, 1/I/L, U).
    const letters = 'ABCDEFGHJKMNPQRSTVWXYZ23456789';
    var n = 7919 * ++_groupCodeSeed + 104729;
    var code = '';
    for (var i = 0; i < 6; i++) {
      code += letters[n % letters.length];
      n = n ~/ letters.length + 31 * i;
    }
    _groups[id] = (clean, code, me, [me]);
    return _groupFor(id, me);
  }

  @override
  Future<StudyGroup> joinGroup(String code) async {
    final me = _requireProfile().mobile;
    final clean = StudyGroup.cleanCode(code);
    final id = _groups.keys.where((k) => _groups[k]!.$2 == clean).firstOrNull;
    if (id == null) {
      throw BackendException(StudyGroup.errorMessages['group:not_found']!);
    }
    final members = _groups[id]!.$4;
    if (!members.contains(me)) {
      if ((await myGroups()).length >= 10) {
        throw BackendException(StudyGroup.errorMessages['group:too_many']!);
      }
      members.add(me);
    }
    return _groupFor(id, me);
  }

  @override
  Future<void> leaveGroup(int groupId) async {
    final me = _requireProfile().mobile;
    final g = _groups[groupId];
    if (g == null) return;
    g.$4.remove(me);
    if (g.$4.isEmpty) _groups.remove(groupId);
  }

  @override
  Future<List<LeaderboardEntry>> groupLeaderboard(int groupId) async {
    final me = _requireProfile();
    final members = _groups[groupId]?.$4 ?? const <String>[];
    if (!members.contains(me.mobile)) return [];
    final now = DateTime.now();
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final scores = [
      for (final mobile in members)
        if (_accounts[mobile] case final account?)
          (
            account.$2,
            _xpLog
                .where((e) => e.$1 == mobile && !e.$3.isBefore(monday))
                .fold<int>(0, (sum, e) => sum + e.$2),
          ),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return [
      for (final (profile, xp) in scores)
        LeaderboardEntry(
          rank: scores.indexWhere((e) => e.$2 == xp) + 1,
          name: LeaderboardEntry.displayName(profile.name),
          studentClass: profile.studentClass,
          xp: xp,
          streak: profile.currentStreak(now),
          isMe: profile.mobile == me.mobile,
        ),
    ];
  }

  Profile _store(Profile profile) {
    final account = _accounts[profile.mobile];
    if (account != null) _accounts[profile.mobile] = (account.$1, profile);
    return _profile = profile;
  }
}

/// True for an avatar value that means "my own photo" (see [Backend.savePhoto]).
bool isPhotoAvatar(String avatar) => avatar.startsWith('photo:');

/// A fresh avatar value for a just-saved photo.
String photoAvatarNow() => 'photo:${DateTime.now().millisecondsSinceEpoch}';

/// PNG files start with these 4 bytes; anything else is sent as JPEG.
bool isPng(Uint8List b) =>
    b.length > 4 &&
    b[0] == 0x89 &&
    b[1] == 0x50 &&
    b[2] == 0x4E &&
    b[3] == 0x47;

/// Builds picture sets from the server's rows. A row without image_path
/// uses the app's own copy of the picture, so it is kept only if this app
/// has it. Sets with no pictures are left out.
List<PictureSet>? picturesFromRows(
  List<Map<String, dynamic>> setRows,
  List<Map<String, dynamic>> rows,
  String Function(String path) publicUrl,
) {
  final builtIn = {
    for (final set in pictureSets)
      for (final p in set.puzzles) p.key,
  };
  List<String> strings(Object? v) => [for (final x in v as List) '$x'];
  final sets = <PictureSet>[];
  for (final s in setRows) {
    final puzzles = <PicturePuzzle>[];
    for (final r in rows.where((r) => r['set_id'] == s['id'])) {
      final path = r['image_path'] as String?;
      final key = r['key'] as String;
      if (path == null && !builtIn.contains(key)) continue;
      final options = strings(r['options']);
      final optionsHi = strings(r['options_hi']);
      if (options.length != 4 || optionsHi.length != 4) continue;
      puzzles.add(
        PicturePuzzle(
          key: key,
          credit: r['credit'] as String? ?? '',
          question: r['question'] as String,
          options: options,
          explanation: r['explanation'] as String,
          questionHi: r['question_hi'] as String,
          optionsHi: optionsHi,
          explanationHi: r['explanation_hi'] as String,
          imageUrl: path == null ? null : publicUrl(path),
          addedOn: DateTime.tryParse('${r['added_on']}'),
        ),
      );
    }
    if (puzzles.isEmpty) continue;
    sets.add(
      PictureSet(
        id: s['id'] as String,
        title: s['title'] as String,
        titleHi: s['title_hi'] as String,
        emoji: s['emoji'] as String? ?? '🖼️',
        puzzles: puzzles,
      ),
    );
  }
  return sets.isEmpty ? null : sets;
}
