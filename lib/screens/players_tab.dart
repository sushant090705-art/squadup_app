import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import 'common.dart';

class PlayersTab extends StatefulWidget {
  const PlayersTab({super.key});
  @override
  State<PlayersTab> createState() => _PlayersTabState();
}

class _PlayersTabState extends State<PlayersTab> {
  final search = TextEditingController();
  final region = TextEditingController();
  String game = '', role = '', mode = '';
  List<J> players = [];
  int page = 1, totalPages = 1, total = 0;
  bool loading = true, more = false;
  String error = '';

  @override
  void initState() {
    super.initState();
    load(reset: true);
  }

  Future<void> load({bool reset = false}) async {
    if (reset) page = 1;
    setState(() { error = ''; if (reset) { loading = true; } else { more = true; } });
    try {
      final q = <String, String>{'page': '$page', 'limit': '12'};
      if (search.text.trim().isNotEmpty) q['search'] = search.text.trim();
      if (game.isNotEmpty) q['game'] = game;
      if (role.isNotEmpty) q['role'] = role;
      if (region.text.trim().isNotEmpty) q['region'] = region.text.trim();
      if (mode.isNotEmpty) q['preferredMode'] = mode;
      final d = await Api.players(q);
      final list = asList(d['players']);
      final pg = asMap(d['pagination']);
      setState(() {
        players = reset ? list : [...players, ...list];
        totalPages = (pg['totalPages'] as num?)?.toInt() ?? 1;
        total = (pg['totalPlayers'] as num?)?.toInt() ?? players.length;
      });
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() { loading = false; more = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: C.pink,
      onRefresh: () => load(reset: true),
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        const Disp('Find your teammates', size: 38),
        const SizedBox(height: 4),
        const Text('Discover players and build your perfect squad.', style: TextStyle(color: C.muted)),
        const SizedBox(height: 14),
        Glass(
          child: Column(children: [
            TextField(controller: search, onSubmitted: (_) => load(reset: true), decoration: deco('Search players', icon: Icons.search_rounded)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: Drop(label: 'Game', value: game, items: {'': 'All games', ...gameNames}, onChanged: (v) { game = v ?? ''; load(reset: true); })),
              const SizedBox(width: 10),
              Expanded(child: Drop(label: 'Role', value: role, items: {'': 'All roles', for (final r in roles) r: r}, onChanged: (v) { role = v ?? ''; load(reset: true); })),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextField(controller: region, onSubmitted: (_) => load(reset: true), decoration: deco('Region'))),
              const SizedBox(width: 10),
              Expanded(child: Drop(label: 'Mode', value: mode, items: {'': 'All modes', for (final m in modes) m: m}, onChanged: (v) { mode = v ?? ''; load(reset: true); })),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Text('$total players found', style: const TextStyle(color: C.muted)),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  search.clear(); region.clear();
                  game = ''; role = ''; mode = '';
                  load(reset: true);
                },
                icon: const Icon(Icons.refresh_rounded, size: 18, color: C.pinkSoft),
                label: const Text('Reset', style: TextStyle(color: C.pinkSoft)),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        Banner2(error: error),
        if (loading) const Loading() else if (players.isEmpty) const Empty('No players match your filters.') else ...[
          for (final p in players) PlayerCard(player: p),
          if (page < totalPages) GradButton('Load more', ghost: true, loading: more, onPressed: () { page += 1; load(); }),
        ],
      ]),
    );
  }
}