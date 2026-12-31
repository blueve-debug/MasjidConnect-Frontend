import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_strings.dart';
import '../models/masjid_model.dart';
import '../providers/auth_provider.dart';
import '../providers/home_provider.dart';
import '../providers/masjid_provider.dart';
import 'community.dart';
import 'donate.dart';
import 'home.dart';
import 'masjids.dart';
import 'more.dart';

const Color _kBrandGreen = Color(0xFF0E6B3A);
const Color _kBrandDark = Color(0xFF084B28);
const Color _kInactive = Color(0xFF5A655F);

final GlobalKey<ShellState> shellKey = GlobalKey<ShellState>();

void goTab(BuildContext c, int i) {
  Navigator.of(c).popUntil((r) => r.isFirst);
  shellKey.currentState?.goTo(i);
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => ShellState();
}

class ShellState extends State<Shell> {
  int _i = 0;
  void goTo(int i) => setState(() => _i = i);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().load();
      context.read<MasjidProvider>().fetchMasjids();
      context.read<AuthProvider>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final masjidProv = context.watch<MasjidProvider>();
    final MasjidModel activeMasjid =
        home.primaryMasjid ??
        (masjidProv.masjids.isNotEmpty
            ? masjidProv.masjids.first
            : MasjidModel(
                id: '0',
                name: 'Select Masjid',
                area: 'Nearby',
                city: context.watch<AuthProvider>().selectedCity,
                about: 'Find and support your nearby masjid.',
              ));

    final pages = [
      HomePage(onTab: goTo),
      const MasjidsPage(),
      DonateTab(masjid: activeMasjid),
      const CommunityPage(),
      const MorePage(tab: true),
    ];

    return Scaffold(
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: Color(0xFFE3EAE5))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Row(
              children: [
                _item(0, Icons.home_outlined, Icons.home_rounded, AppStrings.of(context, 'home')),
                _item(
                  1,
                  Icons.mosque_outlined,
                  Icons.mosque_rounded,
                  AppStrings.of(context, 'masjids'),
                ),
                _item(
                  2,
                  Icons.favorite_border_rounded,
                  Icons.favorite_rounded,
                  AppStrings.of(context, 'donate'),
                ),
                _item(
                  3,
                  Icons.groups_outlined,
                  Icons.groups_rounded,
                  'Community',
                ),
                _item(
                  4,
                  Icons.grid_view_outlined,
                  Icons.grid_view_rounded,
                  'More',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int i, IconData off, IconData on, String label) {
    final sel = _i == i;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => goTo(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            gradient: sel
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_kBrandGreen, _kBrandDark],
                  )
                : null,
            color: sel ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: sel
                ? [
                    BoxShadow(
                      color: _kBrandGreen.withValues(alpha: 0.24),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                sel ? on : off,
                size: 23,
                color: sel ? Colors.white : _kInactive,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                  color: sel ? Colors.white : _kInactive,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
