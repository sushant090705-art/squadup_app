import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/operator_art.dart';
import '../core/session.dart';
import '../core/theme.dart';
import 'common.dart';
import 'scrim_detail_screen.dart';

class DashboardTab extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const DashboardTab({super.key, required this.onNavigate});
  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  bool loading = true;
  List<J> scrims = [], squads = [], players = [];
  int totalScrims = 0, totalSquads = 0, totalPlayers = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<J> _safe(Future<J> f) async {
    try {
      return await f;
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<void> load() async {
    setState(() => loading = true);
    final r = await Future.wait([
      _safe(Api.scrims({'page': '1', 'limit': '5'})),
      _safe(Api.squads({'status': 'OPEN', 'page': '1', 'limit': '4'})),
      _safe(Api.players({'page': '1', 'limit': '6'})),
    ]);
    if (!mounted) return;
    setState(() {
      scrims = asList(r[0]['scrims']);
      squads = asList(r[1]['squads']);
      players = asList(r[2]['players']);
      totalScrims = (asMap(r[0]['pagination'])['totalScrims'] as num?)?.toInt() ?? scrims.length;
      totalSquads = (asMap(r[1]['pagination'])['totalSquads'] as num?)?.toInt() ?? squads.length;
      totalPlayers = (asMap(r[2]['pagination'])['totalPlayers'] as num?)?.toInt() ?? players.length;
      loading = false;
    });
  }

  void openScrim(J sc) => Navigator.push(context, MaterialPageRoute(builder: (_) => ScrimDetailScreen(scrimId: s(sc['_id']))));

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: C.pink,
      onRefresh: load,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        // HERO
        Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 8, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF5A2A9A), Color(0xFF2A1650), Color(0xFF5A1A5A)]),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Welcome back, ${Session.username}', style: const TextStyle(color: C.pinkSoft, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('BUILD YOUR\nSQUAD.', style: dispStyle(42)),
                  const SizedBox(height: 12),
                  GradButton('Find players', expand: false, onPressed: () => widget.onNavigate(1)),
                ]),
              ),
            ),
            const Operator(variant: 1, height: 150, backdrop: false),
          ]),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _Stat('Players', totalPlayers, Icons.person_rounded)),
          const SizedBox(width: 10),
          Expanded(child: _Stat('Squads', totalSquads, Icons.groups_rounded)),
          const SizedBox(width: 10),
          Expanded(child: _Stat('Scrims', totalScrims, Icons.emoji_events_rounded)),
        ]),
        if (loading) const Loading() else ...[
          SectionTitle('Discover players', Icons.person_search_rounded, trailing: TextButton(onPressed: () => widget.onNavigate(1), child: const Text('View all', style: TextStyle(color: C.pinkSoft)))),
          if (players.isEmpty) const Empty('No players found yet.') else for (final p in players.take(4)) PlayerCard(player: p),
          SectionTitle('Discover squads', Icons.groups_rounded, trailing: TextButton(onPressed: () => widget.onNavigate(2), child: const Text('View all', style: TextStyle(color: C.pinkSoft)))),
          if (squads.isEmpty) const Empty('No open squads found yet.') else for (final q in squads) SquadCard(squad: q),
          SectionTitle('Featured scrims', Icons.emoji_events_outlined, trailing: TextButton(onPressed: () => widget.onNavigate(3), child: const Text('View all', style: TextStyle(color: C.pinkSoft)))),
          if (scrims.isEmpty) const Empty('No scrims yet. Create the first one!') else for (final sc in scrims) ScrimCard(scrim: sc, onTap: () => openScrim(sc)),
        ],
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  const _Stat(this.label, this.value, this.icon);
  @override
  Widget build(BuildContext context) => Glass(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: C.pink, size: 20),
          const SizedBox(height: 6),
          Text('$value', style: dispStyle(30)),
          Text(label, style: const TextStyle(color: C.muted, fontSize: 12)),
        ]),
      );
}