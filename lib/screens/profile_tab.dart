import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/operator_art.dart';
import '../core/session.dart';
import '../core/theme.dart';
import 'common.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final displayName = TextEditingController();
  final bio = TextEditingController();
  final region = TextEditingController();
  final languages = TextEditingController();
  final ign = TextEditingController();
  final playerId = TextEditingController();
  final exp = TextEditingController(text: '0');
  String game = 'BGMI', role = 'Assaulter', mode = 'Solo';
  bool exists = false, loading = true, saving = false;
  String error = '', ok = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final d = await Api.myProfile();
      final p = asMap(d['profile']);
      final games = asList(p['games']);
      final g = games.isNotEmpty ? games.first : <String, dynamic>{};
      setState(() {
        exists = true;
        displayName.text = s(p['displayName']);
        bio.text = s(p['bio']);
        region.text = s(p['region']);
        languages.text = p['languages'] is List ? (p['languages'] as List).join(', ') : '';
        game = s(g['game'], 'BGMI');
        ign.text = s(g['inGameName']);
        playerId.text = s(g['playerId']);
        role = roles.contains(s(g['role'])) ? s(g['role']) : 'Other';
        mode = modes.contains(s(g['preferredMode'])) ? s(g['preferredMode']) : 'Solo';
        exp.text = s(g['experienceYears'], '0');
      });
    } on ApiException catch (e) {
      // 404 = no profile yet, user will create one
      if (e.status != 404) setState(() => error = e.message);
      displayName.text = Session.username;
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> save() async {
    if (displayName.text.trim().isEmpty || ign.text.trim().isEmpty || playerId.text.trim().isEmpty) {
      return setState(() { error = 'Please complete all required profile fields.'; ok = ''; });
    }
    setState(() { saving = true; error = ''; ok = ''; });
    try {
      final payload = <String, dynamic>{
        'displayName': displayName.text.trim(),
        'bio': bio.text.trim(),
        'region': region.text.trim(),
        'languages': languages.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        'games': [
          {
            'game': game,
            'inGameName': ign.text.trim(),
            'playerId': playerId.text.trim(),
            'role': role,
            'preferredMode': mode,
            'experienceYears': int.tryParse(exp.text.trim()) ?? 0,
          }
        ],
      };
      final d = await Api.saveProfile(payload, exists: exists);
      setState(() { exists = true; ok = s(d['message'], 'Profile saved successfully.'); });
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Loading();
    final col = gameColor(game);
    final variant = role == 'Sniper' || role == 'IGL' ? 2 : (role == 'Support' || role == 'Flex' ? 3 : 1);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      Glass(
        padding: EdgeInsets.zero,
        child: Column(children: [
          SizedBox(height: 170, child: Stack(children: [
            Positioned.fill(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(22)), child: GameScene(game: game, height: 170))),
            Positioned(right: 16, bottom: 0, child: Operator(variant: variant, color: col, height: 150, backdrop: false)),
            Positioned(left: 16, top: 14, child: Pill(gameLabel(game), color: Colors.white)),
          ])),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('PLAYER CARD', style: TextStyle(color: C.faint, letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(displayName.text.isEmpty ? 'YOUR NAME' : displayName.text.toUpperCase(), style: dispStyle(38, color: C.pink)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [Pill(role, color: C.violet), Pill(mode, color: C.cyan), Pill('${exp.text.isEmpty ? 0 : exp.text} yr', color: C.amber)]),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Banner2(error: error, success: ok),
      Glass(
        child: Column(children: [
          TextField(controller: displayName, onChanged: (_) => setState(() {}), decoration: deco('Display name *')),
          const SizedBox(height: 12),
          TextField(controller: bio, maxLines: 3, maxLength: 300, decoration: deco('Bio')),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(child: TextField(controller: region, decoration: deco('Region'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: languages, decoration: deco('Languages', hint: 'Hindi, English'))),
          ]),
          const SizedBox(height: 12),
          Drop(label: 'Game *', value: game, items: gameNames, onChanged: (v) => setState(() => game = v ?? 'BGMI')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: ign, decoration: deco('In-game name *'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: playerId, keyboardType: TextInputType.number, decoration: deco('Player ID *'))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Drop(label: 'Role', value: role, items: {for (final r in roles) r: r}, onChanged: (v) => setState(() => role = v ?? 'Other'))),
            const SizedBox(width: 10),
            Expanded(child: Drop(label: 'Mode', value: mode, items: {for (final m in modes) m: m}, onChanged: (v) => setState(() => mode = v ?? 'Solo'))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: exp, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: deco('Experience (years)')),
          const SizedBox(height: 16),
          GradButton(exists ? 'Save changes' : 'Create profile', icon: Icons.save_outlined, loading: saving, onPressed: save),
        ]),
      ),
    ]);
  }
}