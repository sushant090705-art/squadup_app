import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/operator_art.dart';
import '../core/session.dart';
import '../core/theme.dart';

Color statusColor(String st) {
  switch (st) {
    case 'REGISTRATION_OPEN':
    case 'OPEN':
    case 'CONFIRMED':
    case 'ACCEPTED':
      return C.green;
    case 'FULL':
    case 'PENDING':
    case 'WAITLISTED':
      return C.amber;
    case 'IN_PROGRESS':
      return C.cyan;
    case 'COMPLETED':
      return C.violet;
    case 'CANCELLED':
    case 'REJECTED':
      return C.red;
    default:
      return C.muted;
  }
}

String statusLabel(String st) {
  if (st.isEmpty) return '';
  final t = st.replaceAll('_', ' ').toLowerCase();
  return t[0].toUpperCase() + t.substring(1);
}

class Empty extends StatelessWidget {
  final String text;
  const Empty(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Glass(
        child: SizedBox(width: double.infinity, child: Padding(padding: const EdgeInsets.symmetric(vertical: 22), child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: C.muted)))),
      );
}

class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) => const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: C.pink)));
}

class SectionTitle extends StatelessWidget {
  final String text;
  final IconData icon;
  final Widget? trailing;
  const SectionTitle(this.text, this.icon, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12, top: 8),
        child: Row(children: [
          Icon(icon, color: C.pink, size: 22),
          const SizedBox(width: 8),
          Expanded(child: Disp(text, size: 26)),
          if (trailing != null) trailing!,
        ]),
      );
}

class ScrimCard extends StatelessWidget {
  final J scrim;
  final VoidCallback onTap;
  const ScrimCard({super.key, required this.scrim, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final game = s(scrim['game']);
    final st = s(scrim['status']);
    final max = (scrim['maxSlots'] is num) ? (scrim['maxSlots'] as num).toInt() : 0;
    final conf = (scrim['confirmedSlots'] is num) ? (scrim['confirmedSlots'] as num).toInt() : 0;
    final creator = asMap(scrim['createdBy'])['username'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Glass(
        padding: const EdgeInsets.all(10),
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            GameScene(game: game, height: 96),
            Positioned(left: 12, top: 10, child: Pill('${gameLabel(game)} ${s(scrim['mode'])}', color: Colors.white)),
            Positioned(right: 10, top: 8, child: Pill(statusLabel(st), color: statusColor(st))),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Flexible(child: Disp(s(scrim['title'], 'Scrim'), size: 26)),
                const SizedBox(width: 8),
                if (scrim['scrimNumber'] != null) Text('#${scrim['scrimNumber']}', style: const TextStyle(color: C.faint, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 4),
              Text('${s(scrim['region'], 'India')} · ${s(scrim['map'])}${creator != null ? ' · by $creator' : ''}', style: const TextStyle(color: C.muted, fontSize: 13)),
              const SizedBox(height: 10),
              Row(children: [
                const Icon(Icons.schedule_rounded, size: 16, color: C.pinkSoft),
                const SizedBox(width: 6),
                Text(fmtDate(scrim['startsAt']), style: const TextStyle(fontSize: 13)),
                const Spacer(),
                const Icon(Icons.groups_rounded, size: 16, color: C.pinkSoft),
                const SizedBox(width: 6),
                Text('$conf/$max slots', style: const TextStyle(fontSize: 13)),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(value: max == 0 ? 0 : (conf / max).clamp(0.0, 1.0), minHeight: 6, backgroundColor: Colors.white.withOpacity(0.1), color: C.pink),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class SquadCard extends StatelessWidget {
  final J squad;
  final Widget? action;
  const SquadCard({super.key, required this.squad, this.action});
  @override
  Widget build(BuildContext context) {
    final game = s(squad['game']);
    final members = squad['members'] is List ? (squad['members'] as List).length : 0;
    final req = squad['requiredRoles'] is List ? (squad['requiredRoles'] as List).map((e) => e.toString()).toList() : <String>[];
    final owner = asMap(squad['owner'])['username'];
    final st = s(squad['status']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Glass(
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            GameScene(game: game, height: 84),
            Positioned(left: 12, top: 10, child: Pill(gameLabel(game), color: Colors.white)),
            Positioned(right: 10, top: 8, child: Pill(statusLabel(st), color: statusColor(st))),
            Positioned(right: 6, bottom: 0, child: Operator(variant: 2, height: 72, color: gameColor(game), backdrop: false)),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Disp(s(squad['squadName'], 'Squad'), size: 26),
              const SizedBox(height: 4),
              Text('${s(squad['region'], '-')} · $members members${owner != null ? ' · owner $owner' : ''}', style: const TextStyle(color: C.muted, fontSize: 13)),
              if (s(squad['description']).isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(s(squad['description']), maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.muted, height: 1.4)),
              ],
              if (req.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final r in req) Pill(r, color: C.violet)]),
              ],
              if (action != null) ...[const SizedBox(height: 12), action!],
            ]),
          ),
        ]),
      ),
    );
  }
}

class PlayerCard extends StatelessWidget {
  final J player;
  const PlayerCard({super.key, required this.player});

  void _open(BuildContext context) {
    final games = asList(player['games']);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (_, ctrl) => ListView(controller: ctrl, padding: const EdgeInsets.all(22), children: [
          Disp(s(player['displayName'], 'Player'), size: 38),
          Text('@${s(asMap(player['user'])['username'], s(player['username']))}', style: const TextStyle(color: C.pinkSoft, fontSize: 15)),
          if (s(player['bio']).isNotEmpty) ...[const SizedBox(height: 12), Text(s(player['bio']), style: const TextStyle(color: C.muted, height: 1.5))],
          const SizedBox(height: 16),
          const Disp('Gaming details', size: 24),
          const SizedBox(height: 10),
          for (final g in games)
            Glass(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(gameLabel(g['game']), style: TextStyle(color: gameColor(g['game']), fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 6),
                Text('IGN: ${s(g['inGameName'])}\nRole: ${s(g['role'])}\nMode: ${s(g['preferredMode'])}\nExperience: ${s(g['experienceYears'], '0')} years', style: const TextStyle(color: C.muted, height: 1.6)),
              ]),
            ),
          const SizedBox(height: 10),
          if (player['languages'] is List && (player['languages'] as List).isNotEmpty)
            Text('Languages: ${(player['languages'] as List).join(', ')}', style: const TextStyle(color: C.muted)),
          const SizedBox(height: 18),
          GradButton('Close', onPressed: () => Navigator.pop(context)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final games = asList(player['games']);
    final first = games.isNotEmpty ? games.first : <String, dynamic>{};
    final role = s(first['role']);
    final variant = role == 'Sniper' || role == 'IGL' ? 2 : (role == 'Support' || role == 'Flex' ? 3 : 1);
    final col = gameColor(first['game']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Glass(
        onTap: () => _open(context),
        child: Row(children: [
          Operator(variant: variant, color: col, height: 86),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Disp(s(player['displayName'], 'Player'), size: 24),
              Text('@${s(asMap(player['user'])['username'])} · ${s(player['region'], '-')}', style: const TextStyle(color: C.muted, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final g in games) Pill('${gameLabel(g['game'])} · ${s(g['role'])}', color: gameColor(g['game'])),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

bool isMe(dynamic idOrObj) {
  final id = idOrObj is Map ? (idOrObj['_id'] ?? idOrObj['id']) : idOrObj;
  return id != null && Session.userId != null && id.toString() == Session.userId;
}