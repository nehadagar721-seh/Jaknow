import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/language.dart';
import '../screens/challenge_screen.dart';
import '../screens/leaderboard_screen.dart';
import '../services/backend.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The Leaderboard's "Groups" tab: make a group (a class, school, family,
/// office, friends…), share its code on WhatsApp, join others' groups with
/// their code, and see each group's leaderboard for this week.
class GroupsPanel extends StatefulWidget {
  const GroupsPanel({super.key});

  @override
  State<GroupsPanel> createState() => _GroupsPanelState();
}

class _GroupsPanelState extends State<GroupsPanel> {
  final Backend _backend = Backend.instance;
  late Future<List<StudyGroup>> _groups = _backend.myGroups();
  int? _selectedId;
  Future<List<LeaderboardEntry>>? _board;

  /// Reloads the list, then shows group [select] (or the one shown before).
  Future<void> _reload({int? select}) async {
    final next = _backend.myGroups();
    setState(() {
      _groups = next;
    });
    final groups = await next;
    if (!mounted) return;
    final id =
        select ??
        (groups.any((g) => g.id == _selectedId) ? _selectedId : null) ??
        groups.firstOrNull?.id;
    _show(id);
  }

  void _show(int? id) {
    setState(() {
      _selectedId = id;
      _board = id == null ? null : _backend.groupLeaderboard(id);
    });
  }

  void _say(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  String _errorText(Object error) => error is BackendException
      ? tr(error.message)
      : tr('Something went wrong. Please try again.');

  Future<String?> _askText({
    required String title,
    required String hint,
    required String button,
    required Key fieldKey,
    required int maxLength,
    bool code = false,
  }) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(title, style: AppTextStyles.cardTitle),
        content: TextField(
          key: fieldKey,
          controller: controller,
          autofocus: true,
          maxLength: maxLength,
          textCapitalization: code
              ? TextCapitalization.characters
              : TextCapitalization.words,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (text) => Navigator.of(context).pop(text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cancel')),
          ),
          FilledButton(
            key: const Key('group-dialog-ok'),
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(button),
          ),
        ],
      ),
    );
  }

  Future<void> _create() async {
    final name = await _askText(
      title: tr('Make a group'),
      hint: tr('e.g. Class 8B, Sharma family, Office quiz club'),
      button: tr('Make group'),
      fieldKey: const Key('group-name-field'),
      maxLength: 40,
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    try {
      final group = await _backend.createGroup(name);
      if (!mounted) return;
      await _reload(select: group.id);
      _say(
        tr('Group made! Share the code {code} so others can join.', {
          'code': group.code,
        }),
      );
    } catch (e) {
      _say(_errorText(e));
    }
  }

  Future<void> _join() async {
    final code = await _askText(
      title: tr('Join a group'),
      hint: tr('Type the 6-letter code'),
      button: tr('Join'),
      fieldKey: const Key('group-code-field'),
      maxLength: 8,
      code: true,
    );
    if (code == null || code.trim().isEmpty || !mounted) return;
    try {
      final group = await _backend.joinGroup(code);
      if (!mounted) return;
      await _reload(select: group.id);
      _say(tr('You joined {name}! 🎉', {'name': group.name}));
    } catch (e) {
      _say(_errorText(e));
    }
  }

  String _inviteText(StudyGroup group) => tr(
    'Join my group "{name}" on JaKnow! Open JaKnow → 🏆 Leaderboard → '
    'Groups → Join with a code, and type: {code}',
    {'name': group.name, 'code': group.code},
  );

  Future<void> _invite(StudyGroup group) async {
    final opened = await ChallengeScreen.openLink(
      ChallengeScreen.whatsAppLink(_inviteText(group)),
    );
    if (!opened && mounted) _copy(group);
  }

  Future<void> _copy(StudyGroup group) async {
    await Clipboard.setData(ClipboardData(text: _inviteText(group)));
    if (mounted) _say(tr('Invite copied. Paste it in any chat.'));
  }

  Future<void> _leave(StudyGroup group) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(
          tr('Leave {name}?', {'name': group.name}),
          style: AppTextStyles.cardTitle,
        ),
        content: Text(
          group.members <= 1
              ? tr('You’re the only one in it, so the group will be deleted.')
              : tr('You can join again later with its code.'),
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr('Cancel')),
          ),
          TextButton(
            key: const Key('group-leave-ok'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              tr('Leave'),
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    try {
      await _backend.leaveGroup(group.id);
      if (!mounted) return;
      setState(() {
        _selectedId = null;
      });
      await _reload();
    } catch (e) {
      _say(_errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<StudyGroup>>(
      future: _groups,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.indigo),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _errorText(snapshot.error!),
              style: AppTextStyles.subtitle,
            ),
          );
        }
        final groups = snapshot.data ?? [];
        if (_selectedId == null && groups.isNotEmpty) {
          // First visit: show the newest group's board.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _selectedId == null) _show(groups.first.id);
          });
        }
        final selected = groups.where((g) => g.id == _selectedId).firstOrNull;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            if (groups.isEmpty) const _Intro(),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    key: const Key('group-create'),
                    icon: Icons.add_rounded,
                    label: tr('Make a group'),
                    filled: groups.isEmpty,
                    onTap: _create,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionButton(
                    key: const Key('group-join'),
                    icon: Icons.login_rounded,
                    label: tr('Join with a code'),
                    filled: false,
                    onTap: _join,
                  ),
                ),
              ],
            ),
            if (groups.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final g in groups)
                    ChoiceChip(
                      key: Key('group-chip-${g.id}'),
                      label: Text(g.name),
                      selected: g.id == _selectedId,
                      onSelected: (_) => _show(g.id),
                      selectedColor: AppColors.indigoLight,
                      backgroundColor: AppColors.white,
                      labelStyle: AppTextStyles.cardTitle.copyWith(
                        fontSize: 14,
                      ),
                      side: const BorderSide(color: AppColors.cardBorder),
                    ),
                ],
              ),
            ],
            if (selected != null) ...[
              const SizedBox(height: 14),
              _GroupCard(
                group: selected,
                onInvite: () => _invite(selected),
                onCopy: () => _copy(selected),
                onLeave: () => _leave(selected),
              ),
              const SizedBox(height: 14),
              Text(
                tr('THIS WEEK'),
                style: AppTextStyles.label.copyWith(
                  color: AppColors.muted,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<LeaderboardEntry>>(
                future: _board,
                builder: (context, board) {
                  if (board.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.indigo,
                        ),
                      ),
                    );
                  }
                  if (board.hasError) {
                    return Text(
                      _errorText(board.error!),
                      style: AppTextStyles.subtitle,
                    );
                  }
                  final rows = board.data ?? [];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (rows.length <= 1)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            tr('Only you so far. Invite people with the code!'),
                            style: AppTextStyles.subtitle,
                          ),
                        ),
                      for (final row in rows) ...[
                        LeaderboardRow(entry: row),
                        const SizedBox(height: 8),
                      ],
                    ],
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Shown when you're in no group yet.
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('👥', style: TextStyle(fontSize: 34)),
          const SizedBox(height: 6),
          Text(
            tr('Play with your own people'),
            style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 4),
          Text(
            tr(
              'Make a group for your class, school, family, office or '
              'friends. Share its code, and everyone in it gets a weekly '
              'leaderboard.',
            ),
            style: AppTextStyles.subtitle,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colour = filled ? AppColors.white : AppColors.indigo;
    return Material(
      color: filled ? AppColors.indigo : AppColors.white,
      shape: StadiumBorder(
        side: filled
            ? BorderSide.none
            : const BorderSide(color: AppColors.indigo, width: 1.4),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: colour),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 14,
                      color: colour,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The chosen group: name, members, its code and the invite buttons.
class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.onInvite,
    required this.onCopy,
    required this.onLeave,
  });

  final StudyGroup group;
  final VoidCallback onInvite;
  final VoidCallback onCopy;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final code = group.code.length == 6
        ? '${group.code.substring(0, 3)} ${group.code.substring(3)}'
        : group.code;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.indigo,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: AppTextStyles.display.copyWith(
                        fontSize: 21,
                        color: AppColors.white,
                      ),
                    ),
                    Text(
                      group.members == 1
                          ? tr('1 member')
                          : tr('{n} members', {'n': group.members}),
                      style: AppTextStyles.subtitle.copyWith(
                        color: AppColors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const Key('group-leave'),
                onPressed: onLeave,
                child: Text(
                  tr('Leave'),
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 13.5,
                    color: AppColors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            tr('JOIN CODE'),
            style: AppTextStyles.label.copyWith(
              color: AppColors.white.withValues(alpha: 0.8),
              letterSpacing: 1.2,
            ),
          ),
          Text(
            code,
            key: const Key('group-code'),
            style: AppTextStyles.display.copyWith(
              fontSize: 30,
              letterSpacing: 4,
              color: AppColors.amber,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const Key('group-invite'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.whatsApp,
                    foregroundColor: AppColors.white,
                  ),
                  onPressed: onInvite,
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(tr('Invite on WhatsApp')),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                key: const Key('group-copy'),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.indigo,
                ),
                tooltip: tr('Copy the invite'),
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded, size: 19),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
