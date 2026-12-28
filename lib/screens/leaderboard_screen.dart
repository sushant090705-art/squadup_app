import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import 'common.dart';

/// Dedicated leaderboard page (same as web /scrims/:id/leaderboard).
class LeaderboardScreen extends StatefulWidget {
  final String scrimId;
  const LeaderboardScreen({super.key, required this.scrimId});
  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool loading = true;
  String error = '';
  J scrim = {};
  List<J> board = [];
  bool published = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = '';
    });
    try {
      final d = await Api.scrim(widget.scrimId);
      scrim = asMap(d['scrim']);
      final b = await Api.leaderboard(widget.scrimId);
      board = asList(b['leaderboard']);
      published = b['published'] == true;
    } on ApiException catch (e) {
      error = e.message;
    } catch (e) {
      error = 'Unable to load leaderboard.';
    }
    if (mounted) setState(() => loading = false);
  }

  Color rankColor(int r) {
    if (r == 1) return C.amber;
    if (r == 2) return const Color(0xFFCBD5E1);
    if (r == 3) return const Color(0xFFFB923C);
    return Colors.white70;
  }

  int num2(dynamic v) => int.tryParse(s(v)) ?? 0;

  Widget stat(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Glass(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: dispStyle(24, color: color)),
          Text(label, style: const TextStyle(color: C.muted, fontSize: 11)),
        ]),
      ),
    );
  }

  List<Widget> body() {
    final title = s(scrim['title'], 'Scrim');
    final head = <Widget>[
      Disp(title, size: 32),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 6, children: [
        if (s(scrim['game']).isNotEmpty) Pill(gameLabel(scrim['game']), color: C.cyan),
        if (s(scrim['mode']).isNotEmpty) Pill(s(scrim['mode']), color: C.violet),
        Pill(published ? 'Published' : 'Not published', color: published ? C.green : C.amber),
      ]),
      const SizedBox(height: 16),
    ];
    if (error.isNotEmpty) return [...head, Banner2(error: error), GradButton('Retry', onPressed: load)];
    if (!published || board.isEmpty) {
      return [
        ...head,
        const Glass(
          child: Column(children: [
            Icon(Icons.emoji_events_outlined, color: C.amber, size: 44),
            SizedBox(height: 10),
            Text('Leaderboard not available yet', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            SizedBox(height: 6),
            Text('The host has not published the final match results. Check again after the results are submitted.',
                textAlign: TextAlign.center, style: TextStyle(color: C.muted, height: 1.4)),
          ]),
        ),
      ];
    }
    final totalKills = board.fold<int>(0, (a, r) => a + num2(r['kills']));
    final winner = board.first;
    return [
      ...head,
      Row(children: [
        stat('Teams scored', '${board.length}', Icons.groups_rounded, C.cyan),
        const SizedBox(width: 8),
        stat('Total kills', '$totalKills', Icons.gps_fixed_rounded, C.pink),
        const SizedBox(width: 8),
        stat('Top points', s(winner['points'], '0'), Icons.star_rounded, C.amber),
      ]),
      const SizedBox(height: 14),
      Glass(
        color: C.amber.withOpacity(0.12),
        child: Row(children: [
          const Icon(Icons.emoji_events_rounded, color: C.amber, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('MATCH WINNER', style: TextStyle(color: C.amber, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 1.5)),
              Text(s(winner['teamName'], '-'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
              Text('Placement #${s(winner['placement'])} · ${s(winner['kills'])} kills', style: const TextStyle(color: C.muted, fontSize: 12)),
            ]),
          ),
          Text(s(winner['points']), style: dispStyle(40, color: C.amber)),
        ]),
      ),
      const SizedBox(height: 18),
      const Disp('Final standings', size: 26),
      const Text('Official results published by the scrim host', style: TextStyle(color: C.muted, fontSize: 12)),
      const SizedBox(height: 10),
      for (var i = 0; i < board.length; i++) rowTile(board[i], i),
    ];
  }

  Widget rowTile(J row, int index) {
    final rank = int.tryParse(s(row['rank'])) ?? (index + 1);
    final col = rankColor(rank);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: rank <= 3 ? col.withOpacity(0.10) : Colors.black.withOpacity(0.28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: rank <= 3 ? col.withOpacity(0.4) : Colors.white.withOpacity(0.08)),
      ),
      child: Row(children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: col.withOpacity(0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: col.withOpacity(0.5))),
          child: Text('$rank', style: TextStyle(color: col, fontWeight: FontWeight.w900, fontSize: 16)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s(row['teamName'], '-'), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text('Slot ${s(row['slotNumber'], '-')} · Place ${s(row['placement'])} · ${s(row['kills'])} kills',
                style: const TextStyle(color: C.muted, fontSize: 12)),
          ]),
        ),
        Text(s(row['points'], '0'), style: dispStyle(28, color: C.pinkSoft)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Disp('Leaderboard', size: 28), actions: [
        IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: load),
      ]),
      body: AppBg(
        child: loading
            ? const Loading()
            : RefreshIndicator(
                onRefresh: load,
                child: ListView(padding: const EdgeInsets.all(16), physics: const AlwaysScrollableScrollPhysics(), children: body()),
              ),
      ),
    );
  }
}