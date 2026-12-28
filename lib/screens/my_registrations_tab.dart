import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import 'common.dart';
import 'scrim_detail_screen.dart';

class MyRegistrationsTab extends StatefulWidget {
  const MyRegistrationsTab({super.key});
  @override
  State<MyRegistrationsTab> createState() => _MyRegistrationsTabState();
}

class _MyRegistrationsTabState extends State<MyRegistrationsTab> {
  bool loading = true;
  String error = '';
  List<J> regs = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { loading = true; error = ''; });
    try {
      final d = await Api.myRegistrations();
      setState(() => regs = asList(d['registrations']));
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: C.pink,
      onRefresh: load,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        const Disp('My registrations', size: 38),
        const SizedBox(height: 12),
        Banner2(error: error),
        if (loading) const Loading() else if (regs.isEmpty) const Empty('You have not registered for any scrim yet.') else
          for (final r in regs) _card(r),
      ]),
    );
  }

  Widget _card(J r) {
    final sc = asMap(r['scrim']);
    final st = s(r['status']);
    final game = s(sc['game']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Glass(
        onTap: sc['_id'] == null ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => ScrimDetailScreen(scrimId: s(sc['_id'])))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Pill('${gameLabel(game)} ${s(sc['mode'])}', color: gameColor(game)),
            const Spacer(),
            Pill(statusLabel(st), color: statusColor(st)),
          ]),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Flexible(child: Disp(s(sc['title'], 'Scrim'), size: 26)),
            const SizedBox(width: 8),
            if (sc['scrimNumber'] != null) Text('#${sc['scrimNumber']}', style: const TextStyle(color: C.faint, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 4),
          Text('Starts ${fmtDate(sc['startsAt'])} · by ${s(asMap(sc['createdBy'])['username'], '-')}', style: const TextStyle(color: C.muted, fontSize: 13)),
          if (r['slotNumber'] != null) ...[const SizedBox(height: 6), Text('Slot #${r['slotNumber']}', style: const TextStyle(color: C.pinkSoft, fontWeight: FontWeight.w700))],
          const SizedBox(height: 10),
          const Align(alignment: Alignment.centerRight, child: Text('View scrim  →', style: TextStyle(color: C.pink, fontWeight: FontWeight.w800))),
        ]),
      ),
    );
  }
}