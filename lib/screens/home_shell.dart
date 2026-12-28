import 'package:flutter/material.dart';
import '../core/operator_art.dart';
import '../core/session.dart';
import '../core/theme.dart';
import 'dashboard_tab.dart';
import 'players_tab.dart';
import 'squads_tab.dart';
import 'scrims_tab.dart';
import 'my_registrations_tab.dart';
import 'my_squad_tab.dart';
import 'profile_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  static const items = <(String, IconData)>[
    ('Dashboard', Icons.grid_view_rounded),
    ('Find Players', Icons.person_search_rounded),
    ('Find Squads', Icons.groups_rounded),
    ('Scrims', Icons.emoji_events_outlined),
    ('My Registrations', Icons.check_circle_outline_rounded),
    ('My Squad', Icons.shield_outlined),
    ('Profile', Icons.account_circle_outlined),
  ];

  void go(int i) => setState(() => tab = i);

  Widget page() {
    switch (tab) {
      case 1:
        return const PlayersTab();
      case 2:
        return const SquadsTab();
      case 3:
        return const ScrimsTab();
      case 4:
        return const MyRegistrationsTab();
      case 5:
        return const MySquadTab();
      case 6:
        return const ProfileTab();
      default:
        return DashboardTab(onNavigate: go);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: Disp(items[tab].$1, size: 30),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: GestureDetector(
              onTap: () => go(6),
              child: CircleAvatar(
                backgroundColor: C.pink,
                child: Text(Session.username.isEmpty ? 'S' : Session.username[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Row(children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(colors: [C.pink, C.violet])),
                  child: const Icon(Icons.sports_esports_rounded),
                ),
                const SizedBox(width: 10),
                Text.rich(TextSpan(children: [TextSpan(text: 'SQUAD', style: dispStyle(30)), TextSpan(text: 'UP', style: dispStyle(30, color: C.pink))])),
              ]),
            ),
            const Divider(color: Colors.white12),
            Expanded(
              child: ListView(children: [
                for (var i = 0; i < items.length; i++)
                  ListTile(
                    selected: tab == i,
                    selectedTileColor: C.pink.withOpacity(0.14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                    leading: Icon(items[i].$2, color: tab == i ? C.pink : C.muted),
                    title: Text(items[i].$1, style: TextStyle(fontWeight: FontWeight.w700, color: tab == i ? Colors.white : C.muted)),
                    onTap: () {
                      Navigator.pop(context);
                      go(i);
                    },
                  ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Glass(
                    child: Row(children: [
                      const Operator(variant: 1, height: 70, backdrop: false),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Disp('Host a scrim', size: 22),
                          const SizedBox(height: 6),
                          GradButton('Create Scrim', expand: false, onPressed: () {
                            Navigator.pop(context);
                            go(3);
                          }),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: GradButton('Logout', icon: Icons.logout_rounded, ghost: true, onPressed: () => Session.clear()),
            ),
          ]),
        ),
      ),
      body: AppBg(child: SafeArea(top: false, child: KeyedSubtree(key: ValueKey(tab), child: page()))),
    );
  }
}