import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/masjid_model.dart';
import '../providers/home_provider.dart';
import '../providers/masjid_provider.dart';
import '../widgets.dart';
import 'community.dart';
import 'admin.dart';
import 'shell.dart';
import 'extras.dart';
import 'masjid_profile.dart';
import 'learn.dart';
import 'madrasas.dart';
import 'profile.dart';

class MorePage extends StatelessWidget {
  final bool tab;
  const MorePage({super.key, this.tab = false});

  static const _kBrandGreen = Color(0xFF0E6B3A);
  static const _kSoftMint = Color(0xFFE7F3EC);
  static const _kAvatar =
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80';

  @override
  Widget build(BuildContext context) {
    void push(Widget w) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => w));

    final home = context.watch<HomeProvider>();
    final mp = context.watch<MasjidProvider>();
    final MasjidModel primaryMasjid =
        home.primaryMasjid ??
        (mp.masjids.isNotEmpty
            ? mp.masjids.first
            : MasjidModel(
                id: '0',
                name: 'MasjidConnect',
                area: 'Nearby',
                city: 'India',
                about: '',
              ));

    final services = <(IconData, String, String, VoidCallback)>[
      (
        Icons.mosque,
        'My Masjid',
        'Follow & get updates',
        () => push(MasjidProfilePage(masjid: primaryMasjid)),
      ),
      (
        Icons.volunteer_activism,
        'Donations',
        'Chanda, Zakat, Sadaqah',
        () => goTab(context, 2),
      ),
      (
        Icons.dynamic_feed,
        'Feed',
        'Masjid posts & updates',
        () => Navigator.of(context).pushNamed('/feed'),
      ),
      (
        Icons.play_circle_outline,
        'Reels',
        'Short videos',
        () => Navigator.of(context).pushNamed('/reels'),
      ),
      (
        Icons.share,
        'WhatsApp Connect',
        'Announcements, Jumma, donation links',
        () => Navigator.of(context).pushNamed('/connect'),
      ),
      (
        Icons.access_time,
        'Prayer Timings',
        'Azaan & Salah schedule',
        () => push(const PrayerTimingsPage()),
      ),
      (
        Icons.menu_book,
        'Islamic Knowledge',
        'Quran, Hadith, Bayans',
        () => push(const LearnPage()),
      ),
      (
        Icons.event,
        'Events & Programs',
        'Jumma, Ijtima, Classes',
        () => push(const CommunityPage(initial: 2)),
      ),
      (
        Icons.school,
        'Education',
        'Madrasah & Schools',
        () => push(const MadrasasPage()),
      ),
      (
        Icons.groups,
        'Community Support',
        'Help for needy families',
        () => push(const CommunityPage(initial: 3)),
      ),
      (
        Icons.storefront,
        'Marketplace',
        'Halal products & services',
        () => toast(context, 'Coming soon'),
      ),
      (
        Icons.work_outline,
        'Jobs & Opportunities',
        'For community members',
        () => toast(context, 'Coming soon'),
      ),
      (
        Icons.savings,
        'Community Chit Fund',
        'Group savings (Comety)',
        () => toast(context, 'Coming soon'),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      body: Column(
        children: [
          Container(
            color: _kBrandGreen,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Row(
                  children: [
                    if (!tab)
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    const Icon(Icons.mosque, color: Colors.white, size: 36),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MasjidConnect',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Masjids • Community • Ummah',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => toast(context, 'Notifications synced'),
                      icon: const Icon(
                        Icons.notifications_none,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => push(const ProfilePage()),
                      child: const CircleAvatar(
                        radius: 17,
                        backgroundColor: Colors.white24,
                        backgroundImage: NetworkImage(_kAvatar),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
              children: [
                const Text(
                  'More Services',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A221E),
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: services.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 2.35,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (_, i) {
                    final s = services[i];
                    return InkWell(
                      onTap: s.$4,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFDDE7E1)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: _kSoftMint,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(s.$1, color: _kBrandGreen, size: 21),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.$2,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                      color: Color(0xFF1A221E),
                                    ),
                                  ),
                                  Text(
                                    s.$3,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF606E66),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: Color(0xFF7D8B83),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                const Text(
                  'Community Welfare',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A221E),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _kSoftMint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFCDE3D6)),
                  ),
                  child: Row(
                    children: [
                      for (final w in [
                        (Icons.medical_services, 'Medical\nHelp'),
                        (Icons.school, 'Education\nSupport'),
                        (Icons.diamond_outlined, 'Marriage\nSupport'),
                        (Icons.emergency, 'Emergency\nHelp'),
                      ])
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => push(const CommunityPage(initial: 3)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Column(
                                children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Icon(
                                      w.$1,
                                      color: _kBrandGreen,
                                      size: 25,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    w.$2,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1A221E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE1EAE4)),
                  ),
                  child: Column(
                    children: [
                      _row(
                        Icons.receipt_long,
                        'Transaction History',
                        () => push(const MyDonationsPage()),
                      ),
                      const Divider(height: 1, indent: 54),
                      _row(
                        Icons.verified_user,
                        'Verify Masjid / Add Masjid',
                        () => push(const AddMasjidPage()),
                      ),
                      const Divider(height: 1, indent: 54),
                      _row(
                        Icons.dashboard,
                        'Masjid Admin Dashboard',
                        () => push(const AdminDashboard()),
                      ),
                      const Divider(height: 1, indent: 54),
                      _row(
                        Icons.settings,
                        'Settings',
                        () => push(const SettingsPage()),
                      ),
                      const Divider(height: 1, indent: 54),
                      _row(
                        Icons.headset_mic,
                        'Help & Support',
                        () => push(const HelpSupportPage()),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: _kBrandGreen),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14.5,
          color: Color(0xFF1A221E),
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFF7D8B83)),
      onTap: onTap,
    );
  }
}
