import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/session.dart';
import '../core/theme.dart';
import 'common.dart';
import 'scrim_detail_screen.dart';

class ScrimsTab extends StatefulWidget {
  const ScrimsTab({super.key});
  @override
  State<ScrimsTab> createState() => _ScrimsTabState();
}

class _ScrimsTabState extends State<ScrimsTab> {
  bool mine = false, loading = true;
  String error = '';
  List<J> scrims = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { loading = true; error = ''; });
    try {
      final q = <String, String>{'page': '1', 'limit': '20'};
      if (mine && Session.userId != null) q['createdBy'] = Session.userId!;
      final d = await Api.scrims(q);
      setState(() => scrims = asList(d['scrims']));
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget chip(String label, bool on, VoidCallback tap) => GestureDetector(
        onTap: tap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            gradient: on ? const LinearGradient(colors: [C.pink, C.pinkDark]) : null,
            color: on ? null : Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: Colors.white.withOpacity(on ? 0 : 0.18)),
          ),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: C.pink,
      onRefresh: load,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        SectionTitle('Featured scrims', Icons.emoji_events_outlined),
        GradButton('Create scrim', icon: Icons.add_rounded, onPressed: () async {
          if (await showScrimForm(context) == true) load();
        }),
        const SizedBox(height: 14),
        Row(children: [
          chip('All scrims', !mine, () { mine = false; load(); }),
          const SizedBox(width: 10),
          chip('My scrims', mine, () { mine = true; load(); }),
        ]),
        const SizedBox(height: 14),
        Banner2(error: error),
        if (loading) const Loading() else if (scrims.isEmpty) const Empty('No scrims found.') else
          for (final sc in scrims)
            ScrimCard(scrim: sc, onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => ScrimDetailScreen(scrimId: s(sc['_id']))));
              load();
            }),
      ]),
    );
  }
}

const slotLimits = {'SOLO': 100, 'DUO': 50, 'SQUAD': 16};

/// Create (existing == null) or edit a scrim. Returns true when saved.
Future<bool?> showScrimForm(BuildContext context, {J? existing}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _ScrimForm(existing: existing),
    ),
  );
}

class _ScrimForm extends StatefulWidget {
  final J? existing;
  const _ScrimForm({this.existing});
  @override
  State<_ScrimForm> createState() => _ScrimFormState();
}

class _ScrimFormState extends State<_ScrimForm> {
  late final title = TextEditingController(text: s(widget.existing?['title']));
  late final desc = TextEditingController(text: s(widget.existing?['description']));
  late final map = TextEditingController(text: s(widget.existing?['map'], 'Erangel'));
  late final region = TextEditingController(text: s(widget.existing?['region'], 'India'));
  late String game = s(widget.existing?['game'], 'BGMI');
  late String mode = s(widget.existing?['mode'], 'SQUAD');
  late DateTime? opens = _p(widget.existing?['registrationOpensAt']);
  late DateTime? closes = _p(widget.existing?['registrationClosesAt']);
  late DateTime? starts = _p(widget.existing?['startsAt']);
  bool busy = false;
  String error = '';

  DateTime? _p(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

  Future<DateTime?> pick(DateTime? cur) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: cur ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d == null || !mounted) return null;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(cur ?? now));
    if (t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  Widget dateField(String label, DateTime? v, ValueChanged<DateTime> set) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          final r = await pick(v);
          if (r != null) setState(() => set(r));
        },
        child: InputDecorator(
          decoration: deco(label, icon: Icons.event_rounded),
          child: Text(v == null ? 'Select date & time' : fmtDate(v.toIso8601String()), style: TextStyle(color: v == null ? C.faint : Colors.white)),
        ),
      );

  Future<void> save() async {
    if (title.text.trim().isEmpty) return setState(() => error = 'Scrim title is required.');
    if (opens == null || closes == null || starts == null) return setState(() => error = 'Please select valid registration and scrim dates.');
    if (!(opens!.isBefore(closes!) && closes!.isBefore(starts!))) {
      return setState(() => error = 'Registration must open first, close next, and the scrim must start after registration closes.');
    }
    final payload = <String, dynamic>{
      'title': title.text.trim(),
      'description': desc.text.trim(),
      'map': map.text.trim(),
      'region': region.text.trim(),
      'registrationOpensAt': opens!.toUtc().toIso8601String(),
      'registrationClosesAt': closes!.toUtc().toIso8601String(),
      'startsAt': starts!.toUtc().toIso8601String(),
    };
    setState(() { busy = true; error = ''; });
    try {
      if (widget.existing == null) {
        payload['game'] = game;
        payload['mode'] = mode;
        payload['maxSlots'] = slotLimits[mode];
        await Api.createScrim(payload);
      } else {
        await Api.updateScrim(s(widget.existing!['_id']), payload);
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
    final editing = widget.existing != null;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.94,
      maxChildSize: 0.96,
      builder: (_, ctrl) => ListView(controller: ctrl, padding: const EdgeInsets.all(20), children: [
        Disp(editing ? 'Edit scrim' : 'Publish a new scrim', size: 36),
        const SizedBox(height: 4),
        const Text('Create a free community scrim. No entry fees or prize pools.', style: TextStyle(color: C.muted)),
        const SizedBox(height: 14),
        Banner2(error: error),
        TextField(controller: title, decoration: deco('Scrim title', hint: 'e.g. SquadUp Weekend Scrim')),
        const SizedBox(height: 12),
        if (!editing) ...[
          Drop(label: 'Game', value: game, items: gameNames, onChanged: (v) => setState(() => game = v ?? 'BGMI')),
          const SizedBox(height: 12),
          Drop(label: 'Mode', value: mode, items: const {'SOLO': 'Solo - 100 players', 'DUO': 'Duo - 50 teams', 'SQUAD': 'Squad - 16 teams'}, onChanged: (v) => setState(() => mode = v ?? 'SQUAD')),
          const SizedBox(height: 12),
        ],
        TextField(controller: map, decoration: deco('Map')),
        const SizedBox(height: 12),
        TextField(controller: region, decoration: deco('Region')),
        const SizedBox(height: 12),
        dateField('Registration opens', opens, (v) => opens = v),
        const SizedBox(height: 12),
        dateField('Registration closes', closes, (v) => closes = v),
        const SizedBox(height: 12),
        dateField('Scrim starts at', starts, (v) => starts = v),
        const SizedBox(height: 12),
        TextField(controller: desc, maxLines: 4, decoration: deco('Description (optional)', hint: 'Rules, match format, other details...')),
        const SizedBox(height: 8),
        if (!editing) Text('Maximum capacity: ${slotLimits[mode]} registrations. Set automatically based on mode.', style: const TextStyle(color: C.muted)),
        const SizedBox(height: 16),
        GradButton(editing ? 'Save changes' : 'Publish scrim', loading: busy, onPressed: save),
        const SizedBox(height: 8),
        GradButton('Cancel', ghost: true, onPressed: () => Navigator.pop(context, false)),
      ]),
    );
  }
}