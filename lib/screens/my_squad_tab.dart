import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/operator_art.dart';
import '../core/theme.dart';
import 'common.dart';
import 'squads_tab.dart';

class MySquadTab extends StatefulWidget {
  const MySquadTab({super.key});
  @override
  State<MySquadTab> createState() => _MySquadTabState();
}

class _MySquadTabState extends State<MySquadTab> {
  bool loading = true;
  String error = '';
  List<J> squads = [];
  final Map<String, List<J>> requests = {};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { loading = true; error = ''; });
    try {
      final d = await Api.mySquads();
      final list = asList(d['squads']);
      final reqs = <String, List<J>>{};
      for (final q in list) {
        if (isMe(q['owner'])) {
          try {
            final r = await Api.joinRequests(s(q['_id']));
            reqs[s(q['_id'])] = asList(r['requests']);
          } catch (_) {}
        }
      }
      setState(() { squads = list; requests..clear()..addAll(reqs); });
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> run(Future<J> Function() f, String ok, {String? confirm}) async {
    if (confirm != null && !await confirmDialog(context, 'Are you sure?', confirm)) return;
    try {
      final d = await f();
      if (mounted) toast(context, s(d['message'], ok));
      await load();
    } catch (e) {
      if (mounted) toast(context, e.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: C.pink,
      onRefresh: load,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        const Disp('My squad', size: 38),
        const SizedBox(height: 12),
        GradButton('Create squad', icon: Icons.add_rounded, onPressed: () async {
          if (await showSquadForm(context) == true) load();
        }),
        const SizedBox(height: 14),
        Banner2(error: error),
        if (loading) const Loading() else if (squads.isEmpty) const Empty('You are not in any squad yet. Create one or send a join request.') else
          for (final q in squads) _squad(q),
      ]),
    );
  }

  Widget _squad(J q) {
    final id = s(q['_id']);
    final owner = isMe(q['owner']);
    final members = asList(q['members']);
    final iglId = s(asMap(q['igl'])['_id'], s(q['igl']));
    final reqs = requests[id] ?? [];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Glass(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Operator(variant: 2, height: 64, color: gameColor(q['game']), backdrop: false),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Disp(s(q['squadName']), size: 28),
                const SizedBox(height: 4),
                Wrap(spacing: 6, children: [
                  Pill(gameLabel(q['game']), color: gameColor(q['game'])),
                  Pill(statusLabel(s(q['status'])), color: statusColor(s(q['status']))),
                  Pill(owner ? 'Owner' : 'Member', color: C.violet),
                ]),
              ]),
            ),
          ]),
          if (s(q['description']).isNotEmpty) ...[const SizedBox(height: 10), Text(s(q['description']), style: const TextStyle(color: C.muted, height: 1.4))],
          const SizedBox(height: 14),
          Text('Members (${members.length})', style: const TextStyle(fontWeight: FontWeight.w800, color: C.pinkSoft)),
          const SizedBox(height: 8),
          for (final m in members)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.black.withOpacity(0.25), borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                CircleAvatar(radius: 16, backgroundColor: C.violet, child: Text(s(m['username'], '?')[0].toUpperCase())),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s(asMap(m['playerProfile'])['displayName'], s(m['username'])), style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('@${s(m['username'])}${s(m['_id'] ?? m['id']) == iglId ? ' · IGL' : ''}', style: const TextStyle(color: C.muted, fontSize: 12)),
                  ]),
                ),
                if (owner && !isMe(m)) ...[
                  IconButton(
                    tooltip: 'Make IGL',
                    onPressed: () => run(() => Api.assignIGL(id, s(m['_id'] ?? m['id'])), 'IGL assigned.'),
                    icon: const Icon(Icons.star_border_rounded, color: C.amber),
                  ),
                  IconButton(
                    tooltip: 'Remove',
                    onPressed: () => run(() => Api.removeMember(id, s(m['_id'] ?? m['id'])), 'Member removed.', confirm: 'Remove this member from the squad?'),
                    icon: const Icon(Icons.person_remove_alt_1_rounded, color: C.red),
                  ),
                ],
              ]),
            ),
          if (owner) ...[
            const SizedBox(height: 8),
            Text('Join requests (${reqs.length})', style: const TextStyle(fontWeight: FontWeight.w800, color: C.pinkSoft)),
            const SizedBox(height: 8),
            if (reqs.isEmpty) const Text('No pending requests.', style: TextStyle(color: C.muted)),
            for (final r in reqs)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.25), borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s(asMap(r['player'])['username'], 'Player'), style: const TextStyle(fontWeight: FontWeight.w800)),
                  if (s(r['message']).isNotEmpty) Text(s(r['message']), style: const TextStyle(color: C.muted)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: GradButton('Accept', color: C.green, onPressed: () => run(() => Api.reviewJoinRequest(id, s(r['_id']), 'ACCEPTED'), 'Request accepted.'))),
                    const SizedBox(width: 10),
                    Expanded(child: GradButton('Reject', ghost: true, onPressed: () => run(() => Api.reviewJoinRequest(id, s(r['_id']), 'REJECTED'), 'Request rejected.'))),
                  ]),
                ]),
              ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: GradButton('Edit', ghost: true, icon: Icons.edit_outlined, onPressed: () async { if (await showSquadForm(context, existing: q) == true) load(); })),
              const SizedBox(width: 10),
              Expanded(child: GradButton('Delete', color: C.red, icon: Icons.delete_outline_rounded, onPressed: () => run(() => Api.deleteSquad(id), 'Squad deleted.', confirm: 'Delete this squad permanently?'))),
            ]),
          ] else ...[
            const SizedBox(height: 8),
            GradButton('Leave squad', color: C.red, icon: Icons.logout_rounded, onPressed: () => run(() => Api.leaveSquad(id), 'You left the squad.', confirm: 'Leave this squad?')),
          ],
        ]),
      ),
    );
  }
}