import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'legal_screen.dart';

import 'package:image_picker/image_picker.dart';

import '../data/avatars.dart';
import '../data/badges.dart';
import '../data/hindi/hindi_content.dart';
import '../data/library.dart';
import '../data/lessons.dart';
import '../data/study_levels.dart';
import '../services/backend.dart';
import '../services/boojho_voice.dart';
import '../services/library_service.dart';
import '../theme/appearance.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/profile_avatar.dart';
import 'leaderboard_screen.dart';
import 'log_in_screen.dart';
import 'news_approve_screen.dart';
import 'sign_up_screen.dart';
import 'welcome_screen.dart';
import '../l10n/language.dart';

/// The user's own profile: details, progress, and study settings.
/// (No design yet: it follows the app's card style.)
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  /// Opens the gallery or camera and gives back a small photo (at most
  /// 512 px, JPEG quality 80), or null if nothing was picked. Tests
  /// replace it.
  static Future<Uint8List?> Function(ImageSource source) pickPhoto =
      _pickWithPhone;

  static Future<Uint8List?> _pickWithPhone(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
      preferredCameraDevice: CameraDevice.front,
    );
    return file?.readAsBytes();
  }

  /// The photo store refuses files over 1 MB.
  static const int maxPhotoBytes = 1024 * 1024;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Backend _backend = Backend.instance;
  bool _saving = false;

  /// Lesson progress from the account (done / saved lessons).
  late final Future<Map<String, LessonProgress>> _lessons = _backend
      .lessonProgress()
      .catchError((_) => <String, LessonProgress>{});

  /// All courses (for badges and the lessons count).
  late final Future<List<Course>> _courses = LibraryService.instance
      .courses()
      .catchError((_) => coursesInLanguage(builtInCourses));

  /// Only the news admin sees "Approve news" (the server checks it).
  late final Future<bool> _newsAdmin = _backend.isNewsAdmin().catchError(
    (_) => false,
  );

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Saves a changed class, level or goal, then redraws the screen.
  Future<void> _save(Profile changed) async {
    setState(() => _saving = true);
    try {
      await _backend.saveChoices(changed);
    } on BackendException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Saves the bio and avatar ("about me"), then redraws the screen.
  Future<void> _saveAbout({required String bio, required String avatar}) async {
    setState(() => _saving = true);
    try {
      await _backend.saveAboutMe(bio: bio, avatar: avatar);
    } on BackendException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Tap the round picture: pick one of the built-in avatars, or go back
  /// to the first letter of your name.
  Future<void> _changeAvatar(Profile p) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Choose your picture'),
                style: AppTextStyles.display.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('photo-gallery'),
                      onPressed: () => Navigator.of(sheet).pop(_fromGallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(tr('Choose from gallery')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('photo-camera'),
                      onPressed: () => Navigator.of(sheet).pop(_fromCamera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(tr('Take a photo')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final a in avatarChoices)
                    InkWell(
                      key: ValueKey('avatar-${a.id}'),
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(sheet).pop(a.id),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: a.id == p.avatar
                                ? AppColors.indigo
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: ProfileAvatar(
                          name: p.name,
                          avatar: a.id,
                          size: 60,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed: () => Navigator.of(sheet).pop(''),
                icon: const Icon(Icons.text_fields_rounded),
                label: Text(tr('Use my initial')),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == _fromGallery || picked == _fromCamera) {
      await _usePhoto(
        picked == _fromGallery ? ImageSource.gallery : ImageSource.camera,
      );
    } else if (picked != null && picked != p.avatar) {
      await _saveAbout(bio: p.bio, avatar: picked);
    }
  }

  static const _fromGallery = '#gallery';
  static const _fromCamera = '#camera';

  /// Pick (or take) a photo, then save it as the profile picture.
  Future<void> _usePhoto(ImageSource source) async {
    Uint8List? bytes;
    try {
      bytes = await ProfileScreen.pickPhoto(source);
    } catch (_) {
      _tell(tr("Couldn't open the photo. Please try again."));
      return;
    }
    if (bytes == null || !mounted) return; // the user changed their mind
    if (bytes.length > ProfileScreen.maxPhotoBytes) {
      _tell(tr('That photo is too big. Please pick a smaller one.'));
      return;
    }
    setState(() => _saving = true);
    try {
      await _backend.savePhoto(bytes);
    } on BackendException catch (e) {
      _tell(e.message);
    } catch (_) {
      _tell(tr("Couldn't save the photo. Please try again."));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  /// Write or change the short "about me" line.
  Future<void> _editBio(Profile p) async {
    final controller = TextEditingController(text: p.bio);
    final text = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: AppColors.cream,
        title: Text(tr('Your bio')),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: Profile.bioMaxLength,
          maxLines: 3,
          minLines: 2,
          decoration: InputDecoration(
            hintText: tr('A line about you, e.g. “Preparing for UPSC 2027”'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(tr('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(controller.text.trim()),
            child: Text(tr('Save')),
          ),
        ],
      ),
    );
    // Free the text box once the dialog has finished closing.
    Future.delayed(const Duration(seconds: 1), controller.dispose);
    if (text != null && text != p.bio) {
      await _saveAbout(bio: text, avatar: p.avatar);
    }
  }

  /// A panel with choices; returns the one tapped (or null).
  Future<T?> _choose<T>({
    required String title,
    required List<T> options,
    required T current,
    required String Function(T) label,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.display.copyWith(fontSize: 24)),
              const SizedBox(height: 14),
              for (final option in options) ...[
                InkWell(
                  onTap: () => Navigator.of(sheet).pop(option),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: option == current
                            ? AppColors.indigo
                            : AppColors.line,
                        width: option == current ? 2 : 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            label(option),
                            style: AppTextStyles.cardTitle.copyWith(
                              fontSize: 15.5,
                            ),
                          ),
                        ),
                        if (option == current)
                          Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.indigo,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _changeClass(Profile p) async {
    final picked = await _choose<String>(
      title: tr('Your class'),
      options: studentClasses,
      current: p.studentClass,
      label: (c) => tr(c),
    );
    if (picked == null || picked == p.studentClass) return;
    // A new class also moves to the level that suits it.
    await _save(
      p.copyWith(studentClass: picked, level: suggestedLevel(picked)),
    );
    BoojhoVoice.instance.say(
      tr('Got it, {cls}. I’ve set your level to {level}.', {
        'cls': tr(picked),
        'level': tr(suggestedLevel(picked)),
      }),
    );
  }

  Future<void> _changeLevel(Profile p) async {
    final picked = await _choose<String>(
      title: tr('Your level'),
      options: levelNames,
      current: p.level,
      label: (l) =>
          tr('Level {n} · {name}', {'n': levelNumber(l), 'name': tr(l)}),
    );
    if (picked != null && picked != p.level) {
      await _save(p.copyWith(level: picked));
    }
  }

  Future<void> _changeGoal(Profile p) async {
    final picked = await _choose<int>(
      title: tr('Daily goal'),
      options: const [5, 10, 15],
      current: p.dailyGoal,
      label: (g) => tr('{n} questions a day', {'n': g}),
    );
    if (picked != null && picked != p.dailyGoal) {
      await _save(p.copyWith(dailyGoal: picked));
    }
  }

  /// English or हिन्दी: the whole app switches straight away.
  Future<void> _changeLanguage() async {
    final picked = await _choose<String>(
      title: tr('Language'),
      options: [
        for (final l in AppLanguage.all)
          if (l.ready) l.code,
      ],
      current: Language.current.value,
      label: (code) => AppLanguage.all.firstWhere((l) => l.code == code).name,
    );
    if (picked != null && picked != Language.current.value) {
      BoojhoVoice.instance.stop();
      await Language.choose(picked); // the app rebuilds in the new language
    }
  }

  Future<void> _logOut() async {
    await _backend.logOut();
    BoojhoVoice.instance.stop();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  bool _deleting = false;

  /// "Delete my account": asks first, then removes the account and
  /// everything saved with it on the server, and goes back to Welcome.
  Future<void> _deleteAccount() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('delete-account-dialog'),
        backgroundColor: AppColors.card,
        title: Text(
          tr('Delete your account?'),
          style: AppTextStyles.headingSmall,
        ),
        content: Text(
          tr(
            'This deletes your account and everything saved with it: your '
            'profile and photo, streak, XP, lesson progress, saved lessons '
            'and news, league and group places. It can’t be undone.',
          ),
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            key: const ValueKey('delete-account-cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr('Cancel')),
          ),
          TextButton(
            key: const ValueKey('delete-account-confirm'),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tr('Delete forever')),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() {
      _deleting = true;
    });
    try {
      await _backend.deleteAccount();
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('Couldn’t delete your account: {error}', {
              'error': error.message,
            }),
          ),
        ),
      );
      return;
    }
    BoojhoVoice.instance.stop();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
    messenger.showSnackBar(
      SnackBar(content: Text(tr('Your account has been deleted.'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _backend.currentProfile;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              children: [
                BackCircleButton(onPressed: () => Navigator.of(context).pop()),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'My profile',
                    style: AppTextStyles.display.copyWith(fontSize: 26),
                  ),
                ),
                if (_saving)
                  SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.indigo,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            if (p == null) _NotSignedIn() else ..._profileParts(p),
          ],
        ),
      ),
    );
  }

  List<Widget> _profileParts(Profile p) {
    final today = DateTime.now();
    final level = levelNumber(p.level);
    final progress = (p.xp % xpPerLevel) / xpPerLevel;
    final joined = p.joined;
    return [
      // Who you are
      _Card(
        child: Row(
          children: [
            // Tap the picture to change it (a small ✎ shows it can).
            InkWell(
              key: const ValueKey('profile-avatar'),
              customBorder: const CircleBorder(),
              onTap: () => _changeAvatar(p),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ProfileAvatar(name: p.name, avatar: p.avatar),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Icon(
                        Icons.edit_rounded,
                        size: 13,
                        color: AppColors.indigo,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: AppTextStyles.display.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.mobile.isEmpty ? p.email : '+91 ${p.mobile}',
                    style: AppTextStyles.subtitle.copyWith(fontSize: 14),
                  ),
                  if (joined != null)
                    Text(
                      tr('Joined {month} {year}', {
                        'month': tr(_months[joined.month - 1]),
                        'year': joined.year,
                      }),
                      style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                    ),
                  const SizedBox(height: 6),
                  // The bio, or a link to write one. Tap to change it.
                  InkWell(
                    key: const ValueKey('profile-bio'),
                    onTap: () => _editBio(p),
                    child: Text(
                      p.bio.isEmpty ? tr('+ Add a short bio') : p.bio,
                      style: p.bio.isEmpty
                          ? AppTextStyles.link.copyWith(fontSize: 14)
                          : AppTextStyles.cardBody.copyWith(
                              fontSize: 14,
                              color: AppColors.ink,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      // Your progress
      Row(
        children: [
          Expanded(
            child: _Stat(
              icon: Icons.local_fire_department_rounded,
              value: '${p.currentStreak(today)}',
              label: tr('Day streak'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Stat(
              icon: Icons.bolt_rounded,
              value: '${p.xp}',
              label: tr('Total XP'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Stat(
              icon: Icons.school_outlined,
              value: tr('Level {n}', {'n': level}),
              label: tr(p.level),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Expanded: this text gives way if the line is too long.
                Expanded(
                  child: Text(
                    tr('Progress to Level {n}', {'n': level + 1}),
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 14.5),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${p.xp % xpPerLevel} / $xpPerLevel XP',
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: AppColors.indigo,
                backgroundColor: AppColors.track,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              p.doneOn(today)
                  ? tr('Today’s quiz: done ✓')
                  : tr('Today’s quiz: not done yet'),
              style: AppTextStyles.subtitle.copyWith(fontSize: 13.5),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      // Badges: worked out from streaks, XP, lessons and courses.
      FutureBuilder<List<Object>>(
        future: Future.wait<Object>([_lessons, _courses]),
        builder: (context, snapshot) {
          final data = snapshot.data;
          if (data == null) return const SizedBox.shrink();
          final badges = badgesFor(
            profile: p,
            progress: data[0] as Map<String, LessonProgress>,
            courses: data[1] as List<Course>,
          );
          return _BadgeShelf(badges: badges);
        },
      ),
      const SizedBox(height: 20),
      _SectionLabel(tr('STUDY SETTINGS')),
      const SizedBox(height: 10),
      _Card(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            _SettingRow(
              icon: Icons.class_outlined,
              title: tr('Class'),
              value: p.studentClass.isEmpty
                  ? tr('Not set')
                  : tr(p.studentClass),
              onTap: () => _changeClass(p),
            ),
            Divider(height: 1, color: AppColors.track),
            _SettingRow(
              icon: Icons.stairs_outlined,
              title: tr('Level'),
              value: tr('Level {n} · {name}', {
                'n': level,
                'name': tr(p.level),
              }),
              onTap: () => _changeLevel(p),
            ),
            Divider(height: 1, color: AppColors.track),
            _SettingRow(
              icon: Icons.flag_outlined,
              title: tr('Daily goal'),
              value: tr('{n} questions', {'n': p.dailyGoal}),
              onTap: () => _changeGoal(p),
            ),
            Divider(height: 1, color: AppColors.track),
            _SettingRow(
              icon: Icons.translate_rounded,
              title: tr('Language'),
              value: AppLanguage.all
                  .firstWhere((l) => l.code == Language.current.value)
                  .name,
              onTap: _changeLanguage,
            ),
            Divider(height: 1, color: AppColors.track),
            const _AppearanceRow(),
            Divider(height: 1, color: AppColors.track),
            const _BoojhoTalksRow(),
            Divider(height: 1, color: AppColors.track),
            const _BoojhoVoiceRow(),
          ],
        ),
      ),
      const SizedBox(height: 20),
      _SectionLabel(tr('LESSONS')),
      const SizedBox(height: 10),
      // Loaded from the account: lessons done and lessons saved.
      FutureBuilder<List<Object>>(
        future: Future.wait<Object>([_lessons, _courses]),
        builder: (context, snapshot) {
          final data = snapshot.data;
          final progress = data == null
              ? const <String, LessonProgress>{}
              : data[0] as Map<String, LessonProgress>;
          final all = data == null
              ? const <Lesson>[]
              : [for (final c in data[1] as List<Course>) ...c.lessons];
          final done = all
              .where((l) => progress[l.id]?.completed ?? false)
              .length;
          final saved = [
            for (final l in all)
              if (progress[l.id]?.bookmarked ?? false) l.title,
          ];
          return _Card(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.task_alt_rounded,
                  text: done == 1
                      ? tr('1 lesson done')
                      : tr('{n} lessons done', {'n': done}),
                ),
                Divider(height: 1, color: AppColors.track),
                _InfoRow(
                  icon: Icons.bookmark_rounded,
                  text: saved.isEmpty
                      ? tr(
                          'No saved lessons yet. Tap 🔖 on a lesson to save it.',
                        )
                      : 'Saved: ${saved.join(', ')}',
                ),
              ],
            ),
          );
        },
      ),
      const SizedBox(height: 12),
      _Card(
        padding: EdgeInsets.zero,
        child: _SettingRow(
          icon: Icons.emoji_events_rounded,
          title: tr('Leaderboard'),
          value: tr('See your rank'),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
        ),
      ),
      FutureBuilder<bool>(
        future: _newsAdmin,
        builder: (context, snap) => snap.data != true
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _Card(
                  padding: EdgeInsets.zero,
                  child: _SettingRow(
                    icon: Icons.fact_check_rounded,
                    title: tr('Approve news'),
                    value: tr('Pick today’s stories'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const NewsApproveScreen(),
                      ),
                    ),
                  ),
                ),
              ),
      ),
      if (!_backend.isConnected) ...[
        const SizedBox(height: 16),
        Text(
          'Test mode: not connected to Supabase, so this profile is '
          'forgotten when the app closes.',
          style: AppTextStyles.subtitle.copyWith(fontSize: 13),
        ),
      ],
      const SizedBox(height: 20),
      SizedBox(
        height: 52,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: BorderSide(color: AppColors.line, width: 1.2),
            shape: const StadiumBorder(),
            textStyle: AppTextStyles.button.copyWith(fontSize: 16),
          ),
          onPressed: _logOut,
          icon: const Icon(Icons.logout_rounded, size: 20),
          label: Text(tr('Log out')),
        ),
      ),
      const SizedBox(height: 4),
      Center(
        child: TextButton(
          key: const ValueKey('delete-account'),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          onPressed: _deleting ? null : _deleteAccount,
          child: Text(
            _deleting ? tr('Deleting…') : tr('Delete my account'),
            style: AppTextStyles.body.copyWith(
              fontSize: 14,
              color: AppColors.error,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.error,
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      const LegalLinks(),
    ];
  }
}

// ---------- Small pieces ----------

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
        children: [
          Icon(icon, color: AppColors.amber, size: 24),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTextStyles.display.copyWith(fontSize: 21),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTextStyles.subtitle.copyWith(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Badges ----------

/// "BADGES · 3 of 17" and a grid of badges; earned ones in colour first.
class _BadgeShelf extends StatelessWidget {
  const _BadgeShelf({required this.badges});

  final List<AppBadge> badges;

  @override
  Widget build(BuildContext context) {
    final earned = badges.where((b) => b.earned).length;
    // Earned badges first, then the ones closest to being earned.
    final sorted = [...badges]
      ..sort((a, b) {
        if (a.earned != b.earned) return a.earned ? -1 : 1;
        return b.progress.compareTo(a.progress);
      });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(
          tr('BADGES · {n} OF {total}', {'n': earned, 'total': badges.length}),
        ),
        const SizedBox(height: 10),
        _Card(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
          child: LayoutBuilder(
            builder: (context, box) {
              final width = (box.maxWidth - 2 * 8) / 3;
              return Wrap(
                spacing: 8,
                runSpacing: 12,
                children: [
                  for (final b in sorted)
                    SizedBox(
                      width: width,
                      child: _BadgeTile(badge: b),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge});

  final AppBadge badge;

  void _explain(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Column(
          children: [
            Text(badge.emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(
              badge.title,
              textAlign: TextAlign.center,
              style: AppTextStyles.display.copyWith(fontSize: 24),
            ),
          ],
        ),
        content: Text(
          badge.earned
              ? 'Earned! ${badge.howTo}. 🎉'
              : '${badge.howTo} to earn this badge. '
                    'You’re at ${badge.have} of ${badge.need}.',
          textAlign: TextAlign.center,
          style: AppTextStyles.subtitle.copyWith(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('OK'), style: AppTextStyles.link),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final on = badge.earned;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _explain(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? AppColors.amberLight : AppColors.cream,
                border: Border.all(
                  color: on ? AppColors.amber : AppColors.track,
                  width: 2.5,
                ),
              ),
              // Not earned yet: a faded, grey badge.
              child: Opacity(
                opacity: on ? 1 : 0.35,
                child: ColorFiltered(
                  colorFilter: on
                      ? const ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.dst,
                        )
                      : const ColorFilter.matrix([
                          0.33, 0.33, 0.33, 0, 0, //
                          0.33, 0.33, 0.33, 0, 0, //
                          0.33, 0.33, 0.33, 0, 0, //
                          0, 0, 0, 1, 0,
                        ]),
                  child: Text(
                    badge.emoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              badge.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: AppTextStyles.cardTitle.copyWith(
                fontSize: 12.5,
                color: on ? AppColors.ink : AppColors.muted,
              ),
            ),
            if (!on) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: badge.progress,
                    minHeight: 4,
                    color: AppColors.amber,
                    backgroundColor: AppColors.track,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.label.copyWith(
        color: AppColors.muted,
        fontSize: 13,
        letterSpacing: 1.2,
      ),
    );
  }
}

/// One tappable setting: icon, name, current value, and an arrow.
class _SettingRow extends StatelessWidget {
  const _SettingRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: AppColors.indigo, size: 22),
            const SizedBox(width: 12),
            Text(title, style: AppTextStyles.cardTitle.copyWith(fontSize: 15)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: AppTextStyles.subtitle.copyWith(fontSize: 14.5),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

/// "Dark mode": follow the phone, always light or always dark.
class _AppearanceRow extends StatelessWidget {
  const _AppearanceRow();

  static const _labels = {
    'system': '📱 Same as phone',
    'light': '☀️ Light',
    'dark': '🌙 Dark',
  };

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: Appearance.changes,
      builder: (context, _, _) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.dark_mode_outlined,
                  color: AppColors.indigo,
                  size: 22,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    tr('Dark mode'),
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 38),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final choice in Appearance.choices)
                    _AppearanceChip(
                      key: Key('appearance-$choice'),
                      label: tr(_labels[choice]!),
                      selected: Appearance.choice == choice,
                      onTap: () => Appearance.choose(choice),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppearanceChip extends StatelessWidget {
  const _AppearanceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.indigo : AppColors.card,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppColors.indigo : AppColors.line),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            label,
            style: AppTextStyles.cardBody.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// "Boojho talks by himself" on/off. Off: he only speaks when you tap 🔊
/// or his face.
class _BoojhoTalksRow extends StatelessWidget {
  const _BoojhoTalksRow();

  @override
  Widget build(BuildContext context) {
    final voice = BoojhoVoice.instance;
    return ValueListenableBuilder<bool>(
      valueListenable: voice.talksByHimself,
      // Its own Material: list tiles paint on the nearest Material, and the
      // white card would hide that.
      builder: (context, on, _) => Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          key: const Key('boojho-talks-switch'),
          value: on,
          onChanged: voice.setTalksByHimself,
          activeThumbColor: AppColors.white,
          activeTrackColor: AppColors.indigo,
          contentPadding: const EdgeInsets.fromLTRB(16, 2, 10, 2),
          secondary: Icon(
            Icons.record_voice_over_outlined,
            color: AppColors.indigo,
            size: 22,
          ),
          title: Text(
            tr('Boojho talks by himself'),
            style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
          ),
          subtitle: Text(
            on
                ? tr('He speaks when screens open and after answers')
                : tr('He only speaks when you tap 🔊 or his face'),
            style: AppTextStyles.subtitle.copyWith(fontSize: 13),
          ),
        ),
      ),
    );
  }
}

/// "Boojho's voice": opens a list of the phone's voices. Tapping one plays
/// a sample and picks it; "Automatic" lets the app pick the best one.
class _BoojhoVoiceRow extends StatelessWidget {
  const _BoojhoVoiceRow();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: BoojhoVoice.instance.chosenVoice,
      builder: (context, chosen, _) => Material(
        type: MaterialType.transparency,
        child: _SettingRow(
          key: const Key('boojho-voice-row'),
          icon: Icons.graphic_eq_rounded,
          title: tr('Boojho’s voice'),
          value: chosen == null ? tr('Automatic') : tr('Your pick'),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: AppColors.cream,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            builder: (_) => const BoojhoVoicePicker(),
          ),
        ),
      ),
    );
  }
}

/// The list of the phone's voices (best first), each with ▶ to hear it.
class BoojhoVoicePicker extends StatefulWidget {
  const BoojhoVoicePicker({super.key});

  @override
  State<BoojhoVoicePicker> createState() => _BoojhoVoicePickerState();
}

class _BoojhoVoicePickerState extends State<BoojhoVoicePicker> {
  final _voice = BoojhoVoice.instance;
  late final Future<List<Map<String, String>>> _voices = _voice
      .voicesForLanguage();

  @override
  void dispose() {
    _voice.stop();
    super.dispose();
  }

  Future<void> _pick(Map<String, String>? voice) async {
    await _voice.chooseVoice(voice);
    if (voice == null) {
      _voice.sayNow(tr('Hi! I’m Boojho. Let’s learn something new today!'));
    } else {
      _voice.preview(voice);
    }
  }

  Widget _tile({
    required Key key,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? AppColors.indigo : AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Icon(
                  Icons.play_circle_fill_rounded,
                  size: 30,
                  color: selected ? AppColors.amber : AppColors.indigo,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.cardTitle.copyWith(
                          fontSize: 15,
                          color: selected ? AppColors.white : AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTextStyles.subtitle.copyWith(
                          fontSize: 12.5,
                          color: selected
                              ? AppColors.white.withValues(alpha: 0.85)
                              : AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded, color: AppColors.amber),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Boojho’s voice'),
                style: AppTextStyles.display.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 4),
              Text(
                tr('Tap a voice to hear it. The one you tap is kept.'),
                style: AppTextStyles.subtitle.copyWith(fontSize: 13.5),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: FutureBuilder<List<Map<String, String>>>(
                  future: _voices,
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.indigo,
                          ),
                        ),
                      );
                    }
                    final voices = snap.data!;
                    return ValueListenableBuilder<String?>(
                      valueListenable: _voice.chosenVoice,
                      builder: (context, chosen, _) => ListView(
                        shrinkWrap: true,
                        children: [
                          _tile(
                            key: const Key('voice-automatic'),
                            title: tr('Automatic'),
                            subtitle: tr('JaKnow picks the clearest voice'),
                            selected: chosen == null,
                            onTap: () => _pick(null),
                          ),
                          for (final (i, v) in voices.indexed)
                            _tile(
                              key: Key('voice-${v['name']}'),
                              title: BoojhoVoice.voiceLabel(v, i + 1),
                              subtitle: BoojhoVoice.voiceDetails(v),
                              selected: chosen == v['name'],
                              onTap: () => _pick(v),
                            ),
                          if (voices.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                tr('This phone has no other voices to choose.'),
                                style: AppTextStyles.subtitle,
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            tr(
                              'Tip: add more voices in your phone’s Settings → Text-to-speech.',
                            ),
                            style: AppTextStyles.subtitle.copyWith(
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when someone skipped sign-up.
class _NotSignedIn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You’re not signed in',
            style: AppTextStyles.display.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            'Sign up to save your streak, XP and class, and see your progress '
            'here.',
            style: AppTextStyles.subtitle,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.inkSurface,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: const StadiumBorder(),
                textStyle: AppTextStyles.button.copyWith(fontSize: 16),
              ),
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SignUpScreen())),
              child: const Text('Sign up'),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const LogInScreen())),
              child: Text(
                'I already have an account',
                style: AppTextStyles.link.copyWith(fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An icon and a line of text, inside a card.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.indigo, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.body.copyWith(fontSize: 14.5),
            ),
          ),
        ],
      ),
    );
  }
}
