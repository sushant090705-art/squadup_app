import 'package:flutter/material.dart';
import '../core/operator_art.dart';
import '../core/theme.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBg(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(colors: [C.pink, C.violet])),
                  child: const Icon(Icons.sports_esports_rounded, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Text.rich(TextSpan(children: [
                  TextSpan(text: 'SQUAD', style: dispStyle(30)),
                  TextSpan(text: 'UP', style: dispStyle(30, color: C.pink)),
                ])),
                const Spacer(),
                TextButton(onPressed: () => Navigator.pushNamed(context, '/login'), child: const Text('Login', style: TextStyle(fontWeight: FontWeight.w700, color: C.muted))),
              ]),
              const SizedBox(height: 26),
              const Pill('BGMI · FREE FIRE · COD MOBILE', icon: Icons.circle),
              const SizedBox(height: 16),
              Text('FIND YOUR SQUAD.', style: dispStyle(58)),
              ShaderMask(
                shaderCallback: (r) => const LinearGradient(colors: [C.pink, C.pinkSoft, C.violet]).createShader(r),
                child: Text('COMPETE TOGETHER.', style: dispStyle(58, color: Colors.white)),
              ),
              const SizedBox(height: 14),
              const Text(
                'Find teammates, build squads, join scrims, get room details and follow results — all in one place.',
                style: TextStyle(color: C.muted, fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 22),
              GradButton('Get Started', icon: Icons.arrow_forward_rounded, onPressed: () => Navigator.pushNamed(context, '/register')),
              const SizedBox(height: 10),
              GradButton('I already have an account', ghost: true, onPressed: () => Navigator.pushNamed(context, '/login')),
              const SizedBox(height: 28),
              SizedBox(
                height: 230,
                child: Stack(alignment: Alignment.center, children: const [
                  Positioned(left: 0, bottom: 0, child: Operator(variant: 2, color: C.violet, height: 190)),
                  Positioned(right: 0, top: 0, child: Operator(variant: 3, color: C.cyan, height: 190)),
                  Positioned(bottom: 0, child: Operator(variant: 1, color: C.pink, height: 230, backdrop: false)),
                ]),
              ),
              const SizedBox(height: 26),
              Center(child: Disp('One platform, every squad', size: 32, align: TextAlign.center)),
              const SizedBox(height: 14),
              for (final g in const ['BGMI', 'FREE_FIRE', 'COD_MOBILE']) ...[
                Glass(
                  padding: const EdgeInsets.all(10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    GameScene(game: g, height: 130),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
                      child: Row(children: [
                        Disp(gameLabel(g), size: 26),
                        const Spacer(),
                        Pill(g == 'BGMI' ? 'Battle royale' : g == 'FREE_FIRE' ? 'Fast survival' : 'Tactical shooter', color: gameColor(g)),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 10),
              Center(child: Disp('Everything you need', size: 32, align: TextAlign.center)),
              const SizedBox(height: 14),
              const _Feature(Icons.search_rounded, 'Find Players', 'Filter by game, role, region and mode.'),
              const _Feature(Icons.shield_outlined, 'Create Your Squad', 'Build a squad and recruit the roles you need.'),
              const _Feature(Icons.groups_rounded, 'Discover Squads', 'Browse open squads and send join requests.'),
              const _Feature(Icons.emoji_events_outlined, 'Host & Join Scrims', 'Publish scrims, accept teams, manage slots.'),
              const _Feature(Icons.key_rounded, 'Room ID & Password', 'Encrypted, released 15 minutes before start.'),
              const _Feature(Icons.leaderboard_rounded, 'Results & Leaderboards', 'Official standings once the host publishes.'),
              const SizedBox(height: 18),
              GradButton('Create free account', icon: Icons.bolt_rounded, onPressed: () => Navigator.pushNamed(context, '/register')),
              const SizedBox(height: 18),
              const Center(child: Text('Game names belong to their respective owners.', style: TextStyle(color: C.faint, fontSize: 12))),
            ],
          ),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  const _Feature(this.icon, this.title, this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Glass(
          child: Row(children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(color: C.pink.withOpacity(0.2), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: C.pinkSoft),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Disp(title, size: 22),
                const SizedBox(height: 3),
                Text(text, style: const TextStyle(color: C.muted, fontSize: 14)),
              ]),
            ),
          ]),
        ),
      );
}