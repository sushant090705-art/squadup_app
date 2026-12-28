import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/session.dart';
import '../core/theme.dart';
import 'common.dart';

class SquadsTab extends StatefulWidget {
  const SquadsTab({super.key});
  @override
  State<SquadsTab> createState() => _SquadsTabState();
}

class _SquadsTabState extends State<SquadsTab> {
  final region = TextEditingController();
  String game = '', status = 'OPEN';
  List<J> squads = [];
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
      final q = <String, String>{'page': '$page', 'limit': '10', 'status': status};
      if (game.isNotEmpty) q['game'] = game;
      if (region.text.trim().isNotEmpty) q['region'] = region.text.trim();
      final d = await Api.squads(q);
      final list = asList(d['squads']);
      final pg = asMap(d['pagination']);
      setState(() {
        squads = reset ? list : [...squads, ...list];
        totalPages = (pg['totalPages'] as num?)?.toInt() ?? 1;
        total = (pg['totalSquads'] as num?)?.toInt() ?? squads.length;
      });
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() { loading = false; more = false; });
    }
  }

  Future<void> requestJoin(J squad) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: C.bg2,
        title: Text('Join ${s(squad['squadName'])}'),
        content: TextField(controller: ctrl, maxLength: 200, maxLines: 3, decoration: deco('Message (optional)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Send request', style: TextStyle(color: C.pink))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final d = await Api.requestJoin(s(squad['_id']), message: ctrl.text.trim());
      if (mounted) toast(context, s(d['message'], 'Join request sent.'));
    } catch (e) {
      if (mounted) toast(context, e.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: C.pink,
      onRefresh: () => load(reset: true),
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        const Disp('Discover squads', size: 38),
        const SizedBox(height: 4),
        const Text('Find a team that matches your game, region and play style.', style: TextStyle(color: C.muted)),
        const SizedBox(height: 14),
        GradButton('Create squad', icon: Icons.add_rounded, onPressed: () async {
          final saved = await showSquadForm(context);
          if (saved == true) load(reset: true);
        }),
        const SizedBox(height: 14),
        Glass(
          child: Column(children: [
            Row(children: [
              Expanded(child: Drop(label: 'Game', value: game, items: {'': 'All games', ...gameNames}, onChanged: (v) { game = v ?? ''; load(reset: true); })),
              const SizedBox(width: 10),
              Expanded(child: Drop(label: 'Availability', value: status, items: const {'OPEN': 'Looking for players', 'FULL': 'Full'}, onChanged: (v) { status = v ?? 'OPEN'; load(reset: true); })),
            ]),
            const SizedBox(height: 10),
            TextField(controller: region, onSubmitted: (_) => load(reset: true), decoration: deco('Region', hint: 'e.g. India', icon: Icons.place_outlined)),
            const SizedBox(height: 8),
            Row(children: [
              Text('$total squads found', style: const TextStyle(color: C.muted)),
              const Spacer(),
              TextButton(onPressed: () { region.clear(); game = ''; status = 'OPEN'; load(reset: true); }, child: const Text('Reset', style: TextStyle(color: C.pinkSoft))),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        Banner2(error: error),
        if (loading) const Loading() else if (squads.isEmpty) const Empty('No squads found.') else ...[
          for (final q in squads)
            SquadCard(
              squad: q,
              action: (isMe(q['owner']) || s(q['status']) == 'FULL')
                  ? null
                  : GradButton('Request to join', icon: Icons.person_add_alt_1_rounded, onPressed: () => requestJoin(q)),
            ),
          if (page < totalPages) GradButton('Load more', ghost: true, loading: more, onPressed: () { page += 1; load(); }),
        ],
      ]),
    );
  }
}

/// Create (existing == null) or edit a squad. Returns true when saved.
Future<bool?> showSquadForm(BuildContext context, {J? existing}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _SquadForm(existing: existing),
    ),
  );
}

class _SquadForm extends StatefulWidget {
  final J? existing;
  const _SquadForm({this.existing});
  @override
  State<_SquadForm> createState() => _SquadFormState();
}

class _SquadFormState extends State<_SquadForm> {
  late final name = TextEditingController(text: s(widget.existing?['squadName']));
  late final desc = TextEditingController(text: s(widget.existing?['description']));
  late final region = TextEditingController(text: s(widget.existing?['region']));
  late final langs = TextEditingController(
      text: widget.existing?['languages'] is List ? (widget.existing!['languages'] as List).join(', ') : 'Hindi, English');
  late String game = s(widget.existing?['game'], 'BGMI');
  late final Set<String> req = {
    if (widget.existing?['requiredRoles'] is List) ...(widget.existing!['requiredRoles'] as List).map((e) => e.toString()),
  };
  bool busy = false;
  String error = '';

  Future<void> save() async {
    if (name.text.trim().isEmpty) return setState(() => error = 'Squad name is required.');
    if (name.text.trim().length > 40) return setState(() => error = 'Squad name cannot exceed 40 characters.');
    final languages = langs.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final payload = <String, dynamic>{
      'squadName': name.text.trim(),
      'description': desc.text.trim(),
      'region': region.text.trim(),
      'languages': languages,
      'requiredRoles': req.toList(),
    };
    setState(() { busy = true; error = ''; });
    try {
      if (widget.existing == null) {
        payload['game'] = game;
        await Api.createSquad(payload);
      } else {
        await Api.updateSquad(s(widget.existing!['_id']), payload);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      maxChildSize: 0.95,
      builder: (_, ctrl) => ListView(controller: ctrl, padding: const EdgeInsets.all(20), children: [
        Disp(widget.existing == null ? 'Create your squad' : 'Edit squad', size: 36),
        const SizedBox(height: 14),
        Banner2(error: error),
        TextField(controller: name, maxLength: 40, decoration: deco('Squad name *', hint: 'e.g. Alpha Warriors')),
        const SizedBox(height: 8),
        if (widget.existing == null) ...[
          Drop(label: 'Game *', value: game, items: gameNames, onChanged: (v) => setState(() => game = v ?? 'BGMI')),
          const SizedBox(height: 12),
        ],
        TextField(controller: region, decoration: deco('Region', hint: 'e.g. India')),
        const SizedBox(height: 12),
        TextField(controller: langs, decoration: deco('Languages', hint: 'Separate with commas')),
        const SizedBox(height: 12),
        TextField(controller: desc, maxLength: 300, maxLines: 3, decoration: deco('Description')),
        const SizedBox(height: 8),
        const Text('Required roles', style: TextStyle(fontWeight: FontWeight.w700, color: C.muted)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final r in roles)
            FilterChip(
              label: Text(r),
              selected: req.contains(r),
              selectedColor: C.pink.withOpacity(0.35),
              checkmarkColor: Colors.white,
              backgroundColor: Colors.black.withOpacity(0.25),
              onSelected: (v) => setState(() => v ? req.add(r) : req.remove(r)),
            ),
        ]),
        const SizedBox(height: 18),
        GradButton(widget.existing == null ? 'Create squad' : 'Save changes', loading: busy, onPressed: save),
        const SizedBox(height: 8),
        GradButton('Cancel', ghost: true, onPressed: () => Navigator.pop(context, false)),
      ]),
    );
  }
}