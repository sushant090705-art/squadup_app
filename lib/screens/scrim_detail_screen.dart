import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/api.dart';
import '../core/operator_art.dart';
import '../core/session.dart';
import '../core/theme.dart';
import 'common.dart';
import 'leaderboard_screen.dart';
import 'scrims_tab.dart';

const _activeStatuses = ['PENDING', 'CONFIRMED', 'WAITLISTED'];

String teamLabel(J r) {
  final t = s(r['teamName']);
  if (t.isNotEmpty) return t;
  final sq = s(asMap(r['squad'])['squadName']);
  if (sq.isNotEmpty) return sq;
  final names = asList(r['players']).map((p) => s(p['username'])).where((e) => e.isNotEmpty).toList();
  return names.isEmpty ? 'Team' : names.join(' + ');
}

bool _isMine(J r) {
  if (isMe(r['registeredBy'])) return true;
  final pl = r['players'];
  if (pl is List) return pl.any((p) => isMe(p));
  return false;
}

class ScrimDetailScreen extends StatefulWidget {
  final String scrimId;
  const ScrimDetailScreen({super.key, required this.scrimId});
  @override
  State<ScrimDetailScreen> createState() => _ScrimDetailScreenState();
}

class _ScrimDetailScreenState extends State<ScrimDetailScreen> {
  bool loading = true, busy = false;
  String error = '', joinError = '', joinOk = '';
  J scrim = {};
  List<J> regs = [], board = [], partners = [], mySquads = [];
  bool isHost = false;
  String partnerId = '', squadId = '';

  String get id => widget.scrimId;
  String get status => s(scrim['status']);

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) setState(() { loading = true; error = ''; });
    try {
      final d = await Api.scrim(id);
      scrim = asMap(d['scrim']);
      bool host = isMe(scrim['createdBy']);
      try {
        final r = await Api.scrimRegistrations(id);
        regs = asList(r['registrations']);
        if (r['isHost'] == true) host = true;
      } catch (_) {
        regs = [];
      }
      isHost = host;
      board = [];
      if (status == 'COMPLETED') {
        try {
          final b = await Api.leaderboard(id);
          board = asList(b['leaderboard']);
        } catch (_) {}
      }
      if (!isHost) {
        final mode = s(scrim['mode']);
        if (mode == 'DUO' && partners.isEmpty) {
          try {
            final p = await Api.players({'game': s(scrim['game']), 'page': '1', 'limit': '50'});
            partners = asList(p['players']).where((e) => !isMe(e['user'])).toList();
          } catch (_) {}
        }
        if (mode == 'SQUAD' && mySquads.isEmpty) {
          try {
            final q = await Api.mySquads();
            mySquads = asList(q['squads']).where((e) => isMe(e['owner']) && s(e['game']) == s(scrim['game'])).toList();
          } catch (_) {}
        }
      }
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  J? get activeReg {
    for (final r in regs) {
      if (_isMine(r) && _activeStatuses.contains(s(r['status']))) return r;
    }
    return null;
  }

  J? get rejectedReg {
    for (final r in regs) {
      if (_isMine(r) && s(r['status']) == 'REJECTED') return r;
    }
    return null;
  }

  Future<void> join() async {
    final mode = s(scrim['mode']);
    J payload = {};
    if (mode == 'DUO') {
      if (Session.userId == null || partnerId.isEmpty) return setState(() => joinError = 'Select a teammate before registering for this Duo scrim.');
      payload = {'entryType': 'DUO', 'playerIds': [Session.userId, partnerId]};
    } else if (mode == 'SQUAD') {
      if (squadId.isEmpty) return setState(() => joinError = 'Select one of your eligible squads first.');
      payload = {'entryType': 'SQUAD', 'squadId': squadId};
    }
    setState(() { busy = true; joinError = ''; joinOk = ''; });
    try {
      final r = await Api.registerForScrim(id, payload);
      joinOk = s(r['message'], 'Registration submitted successfully.');
      await load(silent: true);
    } catch (e) {
      joinError = e.toString();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> cancelReg(J r) async {
    if (!await confirmDialog(context, 'Cancel registration', 'Cancel your registration for this scrim?')) return;
    try {
      await Api.cancelRegistration(id, s(r['_id']));
      if (mounted) toast(context, 'Registration cancelled.');
      await load(silent: true);
    } catch (e) {
      if (mounted) toast(context, e.toString(), error: true);
    }
  }

  Future<void> review(J r, String action) async {
    try {
      final d = await Api.reviewRegistration(id, s(r['_id']), action);
      if (mounted) toast(context, s(d['message'], 'Updated.'));
      await load(silent: true);
    } catch (e) {
      if (mounted) toast(context, e.toString(), error: true);
    }
  }

  Future<void> cancelScrim() async {
    if (!await confirmDialog(context, 'Cancel scrim', 'Cancel this scrim for everyone?')) return;
    try {
      await Api.updateScrimStatus(id, 'CANCELLED');
      if (mounted) toast(context, 'Scrim cancelled.');
      await load(silent: true);
    } catch (e) {
      if (mounted) toast(context, e.toString(), error: true);
    }
  }

  Future<void> deleteScrim() async {
    if (!await confirmDialog(context, 'Delete scrim', 'Delete this scrim permanently?')) return;
    try {
      await Api.deleteScrim(id);
      if (mounted) {
        toast(context, 'Scrim deleted.');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) toast(context, e.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Disp(loading ? 'Scrim' : s(scrim['title'], 'Scrim'), size: 28)),
      body: AppBg(
        child: SafeArea(
          child: loading
              ? const Loading()
              : RefreshIndicator(
                  color: C.pink,
                  onRefresh: load,
                  child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 40), children: [
                    Banner2(error: error),
                    if (scrim.isNotEmpty) ..._content(),
                  ]),
                ),
        ),
      ),
    );
  }

  List<Widget> _content() {
    final game = s(scrim['game']);
    final max = (scrim['maxSlots'] as num?)?.toInt() ?? 0;
    final conf = (scrim['confirmedSlots'] as num?)?.toInt() ?? 0;
    final confirmed = regs.where((r) => s(r['status']) == 'CONFIRMED').toList();
    final closed = ['COMPLETED', 'CANCELLED', 'IN_PROGRESS'].contains(status);
    return [
      Glass(
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            GameScene(game: game, height: 110),
            Positioned(left: 12, top: 10, child: Pill('${gameLabel(game)} · ${s(scrim['mode'])}', color: Colors.white)),
            Positioned(right: 10, top: 8, child: Pill(statusLabel(status), color: statusColor(status))),
            Positioned(right: 8, bottom: 0, child: Operator(variant: 3, height: 90, color: gameColor(game), backdrop: false)),
          ]),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Flexible(child: Disp(s(scrim['title']), size: 34)),
                const SizedBox(width: 8),
                if (scrim['scrimNumber'] != null) Text('#${scrim['scrimNumber']}', style: const TextStyle(color: C.faint, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 4),
              Text('${s(scrim['region'], 'India')} · ${s(scrim['map'])} · by ${s(asMap(scrim['createdBy'])['username'], '-')}', style: const TextStyle(color: C.muted)),
              const SizedBox(height: 14),
              _kv('Starts', fmtDate(scrim['startsAt'])),
              _kv('Registration opens', fmtDate(scrim['registrationOpensAt'])),
              _kv('Registration closes', fmtDate(scrim['registrationClosesAt'])),
              _kv('Slots', '$conf / $max'),
              if (s(scrim['description']).isNotEmpty) ...[const SizedBox(height: 10), Text(s(scrim['description']), style: const TextStyle(color: C.muted, height: 1.5))],
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      if (!isHost) _registerCard(closed),
      if (isHost) _hostCard(closed),
      _RoomPanel(scrim: scrim, isHost: isHost, regs: regs, onUpdated: () => load(silent: true)),
      if (status == 'COMPLETED') _leaderboardCard(),
      const SizedBox(height: 14),
      Glass(
        child: Row(children: [
          const Icon(Icons.emoji_events_rounded, color: C.amber, size: 30),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Full match leaderboard', style: TextStyle(fontWeight: FontWeight.w800)),
              Text('Final standings, kills and points', style: TextStyle(color: C.muted, fontSize: 12)),
            ]),
          ),
          OutlinedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaderboardScreen(scrimId: id))),
            child: const Text('View'),
          ),
        ]),
      ),
      if (isHost && !closed && confirmed.isNotEmpty) ...[
        const SizedBox(height: 14),
        GradButton('Enter match results', icon: Icons.emoji_events_rounded, onPressed: () async {
          final saved = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            builder: (_) => Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom), child: _ResultsSheet(scrimId: id, teams: confirmed)),
          );
          if (saved == true) {
            load(silent: true);
            if (mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => LeaderboardScreen(scrimId: id)));
          }
        }),
      ],
    ];
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(k, style: const TextStyle(color: C.muted))),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _registerCard(bool closed) {
    final mine = activeReg;
    final rej = rejectedReg;
    final mode = s(scrim['mode']);
    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Disp('Your registration', size: 26),
        const SizedBox(height: 10),
        Banner2(error: joinError, success: joinOk),
        if (mine != null) ...[
          Row(children: [
            const Text('Status: ', style: TextStyle(color: C.muted)),
            Pill(statusLabel(s(mine['status'])), color: statusColor(s(mine['status']))),
            if (mine['slotNumber'] != null) ...[const SizedBox(width: 8), Pill('Slot #${mine['slotNumber']}', color: C.cyan)],
          ]),
          const SizedBox(height: 12),
          if (!closed) GradButton('Cancel registration', ghost: true, onPressed: () => cancelReg(mine)),
        ] else if (rej != null) ...[
          const Pill('Rejected by host', color: C.red),
        ] else if (closed) ...[
          Text(status == 'CANCELLED' ? 'This scrim was cancelled.' : 'Registration is closed for this scrim.', style: const TextStyle(color: C.muted)),
        ] else ...[
          if (mode == 'DUO') ...[
            Drop(
              label: 'Choose your teammate',
              value: partnerId,
              items: {'': 'Select teammate', for (final p in partners) s(asMap(p['user'])['_id']): '${s(p['displayName'])} (@${s(asMap(p['user'])['username'])})'},
              onChanged: (v) => setState(() => partnerId = v ?? ''),
            ),
            const SizedBox(height: 12),
          ],
          if (mode == 'SQUAD') ...[
            if (mySquads.isEmpty)
              const Text('You need to own a squad for this game to register in a Squad scrim.', style: TextStyle(color: C.muted))
            else
              Drop(
                label: 'Choose your squad',
                value: squadId,
                items: {'': 'Select squad', for (final q in mySquads) s(q['_id']): s(q['squadName'])},
                onChanged: (v) => setState(() => squadId = v ?? ''),
              ),
            const SizedBox(height: 12),
          ],
          GradButton('Register for scrim', icon: Icons.how_to_reg_rounded, loading: busy, onPressed: join),
        ],
      ]),
    );
  }

  Widget _hostCard(bool closed) {
    final pending = regs.where((r) => ['PENDING', 'WAITLISTED'].contains(s(r['status']))).length;
    return Glass(
      color: C.pink.withOpacity(0.08),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Disp('Host panel · ${regs.length} teams · $pending pending', size: 24)),
          IconButton(onPressed: () => load(silent: true), icon: const Icon(Icons.refresh_rounded, color: C.pinkSoft)),
        ]),
        const SizedBox(height: 10),
        if (regs.isEmpty) const Text('No registrations yet.', style: TextStyle(color: C.muted)),
        for (final r in regs)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.black.withOpacity(0.28), borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(teamLabel(r), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                Pill(statusLabel(s(r['status'])), color: statusColor(s(r['status']))),
              ]),
              const SizedBox(height: 4),
              Text('${s(r['entryType'])}${r['slotNumber'] != null ? ' · Slot #${r['slotNumber']}' : ''}${r['checkedInAt'] != null ? ' · Checked in' : ''}', style: const TextStyle(color: C.muted, fontSize: 13)),
              if (!closed) ...[
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (['PENDING', 'WAITLISTED'].contains(s(r['status']))) _mini('Accept', C.green, () => review(r, 'ACCEPT')),
                  if (s(r['status']) == 'CONFIRMED') _mini(r['checkedInAt'] != null ? 'Undo check-in' : 'Check in', C.cyan, () => review(r, r['checkedInAt'] != null ? 'UNDO_CHECK_IN' : 'CHECK_IN')),
                  if (_activeStatuses.contains(s(r['status']))) _mini('Reject', C.red, () => review(r, 'REJECT')),
                ]),
              ],
            ]),
          ),
        const SizedBox(height: 4),
        Wrap(spacing: 10, runSpacing: 10, children: [
          if (!closed) GradButton('Edit scrim', ghost: true, expand: false, icon: Icons.edit_outlined, onPressed: () async { if (await showScrimForm(context, existing: scrim) == true) load(silent: true); }),
          if (!closed) GradButton('Cancel scrim', expand: false, color: C.amber, onPressed: cancelScrim),
          GradButton('Delete', expand: false, color: C.red, icon: Icons.delete_outline_rounded, onPressed: deleteScrim),
        ]),
      ]),
    );
  }

  Widget _mini(String label, Color color, VoidCallback tap) => InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.6)), color: color.withOpacity(0.12)),
          child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800)),
        ),
      );

  Widget _leaderboardCard() {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Glass(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Disp('Final standings', size: 28),
          const Text('Official results published by the scrim host', style: TextStyle(color: C.muted)),
          const SizedBox(height: 12),
          if (board.isEmpty) const Text('No results available.', style: TextStyle(color: C.muted)),
          for (final row in board)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (row['rank'] == 1 ? C.amber : Colors.black).withOpacity(row['rank'] == 1 ? 0.14 : 0.28),
                borderRadius: BorderRadius.circular(14),
                border: row['rank'] == 1 ? Border.all(color: C.amber.withOpacity(0.5)) : null,
              ),
              child: Row(children: [
                SizedBox(width: 34, child: Text('${row['rank']}', style: dispStyle(26, color: row['rank'] == 1 ? C.amber : Colors.white))),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s(row['teamName']), style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text('Slot ${s(row['slotNumber'], '-')} · Place ${s(row['placement'])} · ${s(row['kills'])} kills', style: const TextStyle(color: C.muted, fontSize: 12)),
                  ]),
                ),
                Text('${row['points']}', style: dispStyle(28, color: C.pinkSoft)),
              ]),
            ),
          const SizedBox(height: 6),
          const Text('BMPS scoring: 1st 10, 2nd 6, 3rd 5, 4th 4, 5th 3, 6th 2, 7th 1, 8th 1. 9th onwards 0. Every kill adds 1 point.', style: TextStyle(color: C.faint, fontSize: 12, height: 1.4)),
        ]),
      ),
    );
  }
}

/// Host enters placement + kills for each confirmed team.
class _ResultsSheet extends StatefulWidget {
  final String scrimId;
  final List<J> teams;
  const _ResultsSheet({required this.scrimId, required this.teams});
  @override
  State<_ResultsSheet> createState() => _ResultsSheetState();
}

class _ResultsSheetState extends State<_ResultsSheet> {
  late final Map<String, TextEditingController> place = {for (final t in widget.teams) s(t['_id']): TextEditingController(text: t['placement']?.toString() ?? '')};
  late final Map<String, TextEditingController> kills = {for (final t in widget.teams) s(t['_id']): TextEditingController(text: t['kills']?.toString() ?? '')};
  bool busy = false;
  String error = '';

  Future<void> save() async {
    final results = <J>[];
    final used = <int>{};
    for (final t in widget.teams) {
      final key = s(t['_id']);
      final p = int.tryParse(place[key]!.text.trim());
      final k = int.tryParse(kills[key]!.text.trim());
      if (p == null || k == null) return setState(() => error = 'Placement and kills are missing for ${teamLabel(t)}.');
      if (p < 1 || p > widget.teams.length) return setState(() => error = 'Placement must be between 1 and ${widget.teams.length}.');
      if (k < 0 || k > 99) return setState(() => error = 'Kills must be between 0 and 99.');
      if (!used.add(p)) return setState(() => error = 'Placement $p is used more than once.');
      results.add({'registrationId': key, 'placement': p, 'kills': k});
    }
    setState(() { busy = true; error = ''; });
    try {
      await Api.saveResults(widget.scrimId, results);
      if (mounted) {
        toast(context, 'Results published.');
        Navigator.pop(context, true);
      }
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
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      builder: (_, ctrl) => ListView(controller: ctrl, padding: const EdgeInsets.all(20), children: [
        const Disp('Match results', size: 36),
        const Text('Enter placement and kills for every confirmed team, then publish.', style: TextStyle(color: C.muted)),
        const SizedBox(height: 14),
        Banner2(error: error),
        for (final t in widget.teams)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              Expanded(child: Text('${teamLabel(t)}${t['slotNumber'] != null ? '\nSlot ${t['slotNumber']}' : ''}', style: const TextStyle(fontWeight: FontWeight.w700))),
              const SizedBox(width: 8),
              SizedBox(width: 82, child: TextField(controller: place[s(t['_id'])], keyboardType: TextInputType.number, decoration: deco('Place'))),
              const SizedBox(width: 8),
              SizedBox(width: 82, child: TextField(controller: kills[s(t['_id'])], keyboardType: TextInputType.number, decoration: deco('Kills'))),
            ]),
          ),
        const SizedBox(height: 10),
        GradButton('Publish final leaderboard', loading: busy, onPressed: save),
      ]),
    );
  }
}

/// Room ID & password: host publishes + assigns slots, confirmed team leaders see it 15 min before start.
class _RoomPanel extends StatefulWidget {
  final J scrim;
  final bool isHost;
  final List<J> regs;
  final VoidCallback onUpdated;
  const _RoomPanel({required this.scrim, required this.isHost, required this.regs, required this.onUpdated});
  @override
  State<_RoomPanel> createState() => _RoomPanelState();
}

class _RoomPanelState extends State<_RoomPanel> {
  static const releaseMinutes = 15;
  final roomId = TextEditingController();
  final roomPass = TextEditingController();
  final Map<String, TextEditingController> slots = {};
  Timer? timer;
  bool busy = false, fetching = false;
  String message = '', error = '';
  String? credId, credPass;
  DateTime now = DateTime.now();
  DateTime lastTry = DateTime.fromMillisecondsSinceEpoch(0);

  DateTime? get startsAt => DateTime.tryParse(s(widget.scrim['startsAt']))?.toLocal();
  DateTime? get releaseAt => startsAt?.subtract(const Duration(minutes: releaseMinutes));

  bool get isLeader => widget.regs.any((r) => s(r['status']) == 'CONFIRMED' && isMe(r['teamLeader']));
  List<J> get confirmed => widget.regs.where((r) => s(r['status']) == 'CONFIRMED').toList();

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => now = DateTime.now());
      final rel = releaseAt;
      if (!widget.isHost && isLeader && credId == null && rel != null && !now.isBefore(rel) && !fetching && now.difference(lastTry).inSeconds >= 30) {
        fetch();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> fetch() async {
    fetching = true;
    lastTry = DateTime.now();
    try {
      final d = await Api.getRoomCredentials(s(widget.scrim['_id']));
      if (mounted) setState(() { credId = s(d['roomId']); credPass = s(d['roomPassword']); error = ''; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      fetching = false;
    }
  }

  Future<void> publish() async {
    if (roomId.text.trim().isEmpty || roomPass.text.trim().isEmpty) return setState(() { error = 'Enter both Room ID and password.'; message = ''; });
    setState(() { busy = true; error = ''; message = ''; });
    try {
      final d = await Api.setRoomCredentials(s(widget.scrim['_id']), roomId.text.trim(), roomPass.text.trim());
      setState(() => message = s(d['message'], 'Room credentials published successfully.'));
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> assign(J r) async {
    final c = slots[s(r['_id'])];
    final n = int.tryParse(c?.text.trim() ?? '');
    if (n == null || n < 1) return setState(() { error = 'Enter a valid slot number.'; message = ''; });
    try {
      final d = await Api.assignSlot(s(widget.scrim['_id']), s(r['_id']), n);
      setState(() { message = s(d['message'], 'Slot number updated successfully.'); error = ''; });
      widget.onUpdated();
    } catch (e) {
      setState(() => error = e.toString());
    }
  }

  String countdown(Duration d) {
    if (d.isNegative) return '00:00:00';
    String two(int n) => n.toString().padLeft(2, '0');
    final days = d.inDays;
    final h = d.inHours % 24;
    return '${days > 0 ? '${days}d ' : ''}${two(h)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  Widget credRow(String label, String value) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), borderRadius: BorderRadius.circular(14), border: Border.all(color: C.cyan.withOpacity(0.4))),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label.toUpperCase(), style: const TextStyle(color: C.faint, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              SelectableText(value, style: dispStyle(30, color: C.cyan)),
            ]),
          ),
          IconButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              toast(context, '$label copied');
            },
            icon: const Icon(Icons.copy_rounded, color: C.muted),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    if (!widget.isHost && !isLeader) return const SizedBox.shrink();
    final rel = releaseAt;
    final released = rel != null && !now.isBefore(rel);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Glass(
        color: C.cyan.withOpacity(0.07),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Disp(widget.isHost ? 'Match control · Host' : 'Room credentials', size: 26, color: const Color(0xFFCFFAFE))),
            const Icon(Icons.key_rounded, color: C.cyan),
          ]),
          const SizedBox(height: 12),
          Banner2(error: error, success: message),
          if (widget.isHost) ...[
            const Text('Custom room credentials', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            TextField(controller: roomId, decoration: deco('Room ID', icon: Icons.tag_rounded)),
            const SizedBox(height: 10),
            TextField(controller: roomPass, decoration: deco('Room password', icon: Icons.lock_outline_rounded)),
            const SizedBox(height: 12),
            GradButton('Publish room credentials', color: const Color(0xFF0891B2), loading: busy, onPressed: publish),
            const SizedBox(height: 8),
            const Text('Credentials are encrypted and can only be retrieved by the host and confirmed team leaders during the release window.', style: TextStyle(color: C.muted, fontSize: 12, height: 1.4)),
            if (confirmed.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Manual slot assignment', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              for (final r in confirmed)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.28), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Expanded(child: Text('${teamLabel(r)}\nCurrent slot: ${s(r['slotNumber'], '-')}', style: const TextStyle(fontWeight: FontWeight.w700, height: 1.3))),
                    SizedBox(
                      width: 70,
                      child: TextField(
                        controller: slots.putIfAbsent(s(r['_id']), () => TextEditingController(text: s(r['slotNumber']))),
                        keyboardType: TextInputType.number,
                        decoration: deco('Slot'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GradButton('Assign', expand: false, ghost: true, onPressed: () => assign(r)),
                  ]),
                ),
            ],
            const SizedBox(height: 8),
            GradButton('View current credentials', ghost: true, icon: Icons.visibility_outlined, onPressed: fetch),
            if (credId != null) ...[const SizedBox(height: 10), credRow('Room ID', credId!), credRow('Password', credPass ?? '')],
          ] else ...[
            if (credId != null) ...[
              credRow('Room ID', credId!),
              credRow('Password', credPass ?? ''),
              const Text('Do not share these with anyone outside your team.', style: TextStyle(color: C.muted, fontSize: 12)),
            ] else if (!released) ...[
              const Text('Room ID and password become available 15 minutes before the scrim starts.', style: TextStyle(color: C.muted)),
              const SizedBox(height: 10),
              Center(child: Text(countdown(rel == null ? Duration.zero : rel.difference(now)), style: dispStyle(44, color: C.cyan))),
              const Center(child: Text('until release', style: TextStyle(color: C.faint))),
            ] else ...[
              const Text('Credentials are unlocked. Fetching…', style: TextStyle(color: C.muted)),
              const SizedBox(height: 10),
              GradButton('Check room credentials', color: const Color(0xFF0891B2), loading: fetching, onPressed: fetch),
            ],
          ],
        ]),
      ),
    );
  }
}