import 'package:flutter/material.dart';

import '../data/daily_quiz.dart';
import '../services/backend.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/groups_panel.dart';
import '../l10n/language.dart';

/// The four boards a player can switch between.
enum Board { league, groups, myClass, everyone }

/// Your weekly league (Bronze → Diamond, groups of up to 20), your own
/// groups (GroupsPanel), your class this week, and everyone this week or
/// all time.
/// Only first name + last initial, class, streak and XP are shown.
/// (No design yet: it follows the app's card style.)
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key, this.board = Board.league});

  /// The board shown first.
  final Board board;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final Backend _backend = Backend.instance;
  late Board _board = widget.board;

  /// On the Everyone tab: all time instead of this week.
  bool _allTime = false;
  late Future<({League? league, List<LeaderboardEntry> rows})> _rows = _load();

  Future<({League? league, List<LeaderboardEntry> rows})> _load() async {
    switch (_board) {
      case Board.league:
        final league = await _backend.myLeague();
        return (league: league, rows: league.rows);
      case Board.myClass:
        return (league: null, rows: await _backend.classLeaderboard());
      case Board.groups: // GroupsPanel loads its own boards
        return (league: null, rows: <LeaderboardEntry>[]);
      case Board.everyone:
        final rows = await _backend.leaderboard(thisWeek: !_allTime);
        return (league: null, rows: rows);
    }
  }

  void _switchTo(Board board) {
    if (board == _board) return;
    setState(() {
      _board = board;
      _rows = _load();
    });
  }

  void _switchTime(bool allTime) {
    if (allTime == _allTime) return;
    setState(() {
      _allTime = allTime;
      _rows = _load();
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _rows = _load();
    });
    await _rows;
  }

  String _emptyText() => switch (_board) {
    Board.myClass =>
      _backend.currentProfile?.studentClass.isEmpty ?? true
          ? tr('Choose your class in Profile to see your class board.')
          : tr(
              'No one in your class has XP yet this week. Finish today’s '
              'quiz to get on the board!',
            ),
    Board.everyone when _allTime => tr(
      'No XP yet. Finish a quiz to get on the board!',
    ),
    _ => tr('No XP yet this week. Finish today’s quiz to get on the board!'),
  };

  @override
  Widget build(BuildContext context) {
    final tabs = [
      (Board.league, tr('League')),
      (Board.groups, tr('Groups')),
      (Board.myClass, tr('My class')),
      (Board.everyone, tr('Everyone')),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  BackCircleButton(
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.amber,
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr('Leaderboard'),
                      style: AppTextStyles.display.copyWith(fontSize: 26),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  for (final (board, label) in tabs) ...[
                    Expanded(
                      child: _Tab(
                        key: Key('board-${board.name}'),
                        label: label,
                        selected: _board == board,
                        onTap: () => _switchTo(board),
                      ),
                    ),
                    if (board != Board.everyone) const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            if (_board == Board.everyone) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _SmallSwitch(
                      label: tr('This week'),
                      selected: !_allTime,
                      onTap: () => _switchTime(false),
                    ),
                    const SizedBox(width: 6),
                    _SmallSwitch(
                      label: tr('All time'),
                      selected: _allTime,
                      onTap: () => _switchTime(true),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Expanded(
              child: _backend.currentProfile == null
                  ? _Message(
                      text: tr(
                        'Sign up to join the leaderboard and see how you '
                        'rank against other learners.',
                      ),
                    )
                  : _board == Board.groups
                  ? const GroupsPanel()
                  : FutureBuilder<
                      ({League? league, List<LeaderboardEntry> rows})
                    >(
                      future: _rows,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.indigo,
                            ),
                          );
                        }
                        if (snapshot.hasError) {
                          final error = snapshot.error;
                          return _Message(
                            text: error is BackendException
                                ? error.message
                                : tr('Couldn’t load the leaderboard.'),
                          );
                        }
                        final data = snapshot.data;
                        return RefreshIndicator(
                          color: AppColors.indigo,
                          onRefresh: _refresh,
                          child: _List(
                            rows: data?.rows ?? [],
                            league: data?.league,
                            emptyText: _emptyText(),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Days left in the league week (Monday to Sunday, India time), today
/// included: 7 on Monday, 1 on Sunday.
int leagueDaysLeft([DateTime? now]) => 8 - indiaToday(now).weekday;

/// The league card at the top: badge, name, days left, who moves up, and
/// what happened last week.
class _LeagueBanner extends StatelessWidget {
  const _LeagueBanner({required this.league});

  final League league;

  @override
  Widget build(BuildContext context) {
    final tier = league.tier.clamp(0, 4);
    final size = league.rows.length;
    final up = leaguePromoteCount(size);
    final days = leagueDaysLeft();
    final last = league.lastTier;
    final note = last == null
        ? null
        : last < tier
        ? tr('🎉 You moved up to {league} last week!', {
            'league': tr(leagueNames[tier]),
          })
        : last > tier
        ? tr('You moved down to {league}. Earn XP to climb back up!', {
            'league': tr(leagueNames[tier]),
          })
        : tr('You stayed in {league} last week.', {
            'league': tr(leagueNames[tier]),
          });
    return Container(
      key: const Key('league-banner'),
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
              Text(leagueEmojis[tier], style: const TextStyle(fontSize: 40)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('{league} League', {'league': tr(leagueNames[tier])}),
                      style: AppTextStyles.display.copyWith(
                        fontSize: 22,
                        color: AppColors.white,
                      ),
                    ),
                    Text(
                      days == 1
                          ? tr('Last day of the week!')
                          : tr('{n} days left this week', {'n': days}),
                      style: AppTextStyles.subtitle.copyWith(
                        color: AppColors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            tier < 4
                ? tr('Top {n} move up to {league} on Monday.', {
                    'n': up,
                    'league': tr(leagueNames[tier + 1]),
                  })
                : tr('You’re in the top league! Stay in the top {n}.', {
                    'n': up,
                  }),
            style: AppTextStyles.body.copyWith(color: AppColors.white),
          ),
          if (note != null) ...[
            const SizedBox(height: 6),
            Text(
              note,
              style: AppTextStyles.body.copyWith(
                color: AppColors.amber,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A thin label between rows: "▲ MOVING UP" / "▼ MOVING DOWN".
class _ZoneLabel extends StatelessWidget {
  const _ZoneLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Text(
        text,
        style: AppTextStyles.cardTitle.copyWith(
          fontSize: 12.5,
          letterSpacing: 0.8,
          color: color,
        ),
      ),
    );
  }
}

/// "This week" / "All time" under the Everyone tab.
class _SmallSwitch extends StatelessWidget {
  const _SmallSwitch({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: AppTextStyles.cardTitle.copyWith(
            fontSize: 13.5,
            color: selected ? AppColors.indigo : AppColors.muted,
            decoration: selected ? TextDecoration.underline : null,
            decorationColor: AppColors.indigo,
            decorationThickness: 2,
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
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
    return InkWell(
      onTap: onTap,
      customBorder: const StadiumBorder(),
      child: Ink(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: ShapeDecoration(
          color: selected ? AppColors.ink : AppColors.white,
          shape: StadiumBorder(
            side: selected
                ? BorderSide.none
                : const BorderSide(color: AppColors.line, width: 1.2),
          ),
        ),
        child: Center(
          // Four tabs share the width: long words shrink to fit.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTextStyles.cardTitle.copyWith(
                fontSize: 14,
                color: selected ? AppColors.white : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The rows. Your own row is highlighted; if you're below the top 50 it
/// comes last, after a small gap. With a [league], the banner comes first
/// and the moving-up / moving-down zones are marked.
class _List extends StatelessWidget {
  const _List({required this.rows, required this.emptyText, this.league});

  final List<LeaderboardEntry> rows;
  final String emptyText;
  final League? league;

  @override
  Widget build(BuildContext context) {
    final others = rows.where((r) => !r.isMe || r.rank <= 50).toList();
    final meFarDown = rows.where((r) => r.isMe && r.rank > 50).toList();
    final nobodyScored = rows.every((r) => r.xp == 0);
    final league = this.league;
    final up = league == null || league.tier >= 4 || nobodyScored
        ? 0
        : leaguePromoteCount(rows.length);
    final down = league == null || league.tier == 0
        ? 0
        : leagueDemoteCount(rows.length);
    return ListView(
      // Always scrollable, so "pull down to refresh" works.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        if (league != null) ...[
          _LeagueBanner(league: league),
          const SizedBox(height: 14),
        ],
        if (nobodyScored)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(emptyText, style: AppTextStyles.subtitle),
          ),
        for (final (i, row) in others.indexed) ...[
          if (up > 0 && i == 0)
            _ZoneLabel(text: tr('▲ MOVING UP'), color: AppColors.success),
          if (up > 0 && i == up)
            _ZoneLabel(text: tr('SAFE'), color: AppColors.muted),
          if (down > 0 && i == others.length - down)
            _ZoneLabel(text: tr('▼ MOVING DOWN'), color: AppColors.error),
          LeaderboardRow(entry: row),
          const SizedBox(height: 8),
        ],
        if (meFarDown.isNotEmpty) ...[
          const Center(child: Text('⋯', style: TextStyle(fontSize: 22))),
          const SizedBox(height: 8),
          LeaderboardRow(entry: meFarDown.first),
        ],
      ],
    );
  }
}

/// One person on the leaderboard: rank (gold/silver/bronze for the top 3),
/// name, class, streak and XP. Your own row is indigo. Also used on the
/// quiz results page.
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({super.key, required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final me = entry.isMe;
    // Gold, silver and bronze for the top three.
    final medal = switch (entry.rank) {
      1 => AppColors.amber,
      2 => AppColors.silver,
      3 => AppColors.bronze,
      _ => null,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      decoration: BoxDecoration(
        color: me ? AppColors.indigo : AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Rank
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: medal ?? (me ? AppColors.white : AppColors.cream),
            ),
            child: Text(
              '${entry.rank}',
              style: AppTextStyles.cardTitle.copyWith(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: medal != null
                    ? AppColors.ink
                    : (me ? AppColors.indigo : AppColors.muted),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Name and class
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  me ? tr('{name} (you)', {'name': entry.name}) : entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 15.5,
                    color: me ? AppColors.white : AppColors.ink,
                  ),
                ),
                if (entry.studentClass.isNotEmpty)
                  Text(
                    entry.studentClass,
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 12.5,
                      color: me
                          ? AppColors.white.withValues(alpha: 0.8)
                          : AppColors.muted,
                    ),
                  ),
              ],
            ),
          ),
          // Streak
          if (entry.streak > 0) ...[
            const Icon(
              Icons.local_fire_department_rounded,
              color: AppColors.amber,
              size: 18,
            ),
            Text(
              '${entry.streak}',
              style: AppTextStyles.cardTitle.copyWith(
                fontSize: 13.5,
                color: me ? AppColors.white : AppColors.ink,
              ),
            ),
            const SizedBox(width: 12),
          ],
          // XP
          Text(
            tr('{n} XP', {'n': entry.xp}),
            style: AppTextStyles.cardTitle.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: me ? AppColors.white : AppColors.indigo,
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, style: AppTextStyles.subtitle.copyWith(fontSize: 15)),
    );
  }
}

/// The board as it will be once this quiz's [earned] XP is added to your
/// own row (the server adds it a moment later), re-sorted.
/// Also returns your rank before and after.
({List<LeaderboardEntry> rows, int before, int after}) leaderboardWithXp(
  List<LeaderboardEntry> rows,
  int earned,
) {
  final me = rows.where((r) => r.isMe).firstOrNull;
  if (me == null) return (rows: rows, before: 0, after: 0);
  final newXp = me.xp + earned;
  // Everyone above you whose XP you now beat moves down one place.
  final passed = {
    for (final r in rows)
      if (!r.isMe && r.rank < me.rank && r.xp < newXp) r,
  };
  final newRank = me.rank - passed.length;
  LeaderboardEntry copy(LeaderboardEntry r, {int? rank, int? xp}) =>
      LeaderboardEntry(
        rank: rank ?? r.rank,
        name: r.name,
        studentClass: r.studentClass,
        xp: xp ?? r.xp,
        streak: r.streak,
        isMe: r.isMe,
      );
  final updated = [
    for (final r in rows)
      if (r.isMe)
        copy(r, rank: newRank, xp: newXp)
      else if (passed.contains(r))
        copy(r, rank: r.rank + 1)
      else
        r,
  ]..sort((a, b) => a.rank.compareTo(b.rank));
  return (rows: updated, before: me.rank, after: newRank);
}
