import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/community_model.dart';
import '../models/masjid_model.dart';
import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../providers/home_provider.dart';
import '../providers/masjid_provider.dart';
import '../theme.dart';
import '../widgets.dart';
import 'masjid_profile.dart';
import 'donate.dart';
import 'community.dart';
import 'learn.dart';
import 'madrasas.dart';
import 'marketplace.dart';
import 'profile.dart';

const kImgHero =
    'https://images.unsplash.com/photo-1564769625905-50e93615e769?auto=format&fit=crop&w=1000&q=80';
const kImgMosque2 =
    'https://images.unsplash.com/photo-1519817650390-64a93db51149?auto=format&fit=crop&w=1000&q=80';
const kImgMosque3 =
    'https://images.unsplash.com/photo-1591604129939-f1efa4d9f7fa?auto=format&fit=crop&w=1000&q=80';
const kImgQuran =
    'https://images.unsplash.com/photo-1609599006353-e629aaabfeae?auto=format&fit=crop&w=1000&q=80';
const kImgCommunity =
    'https://images.unsplash.com/photo-1597000143396-6a1d4b7d0a5b?auto=format&fit=crop&w=1000&q=80';
const kImgAvatar =
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80';

const Color _kBrandGreen = Color(0xFF0E6B3A);
const Color _kBrandDark = Color(0xFF084B28);
const Color _kAccentGold = Color(0xFFD4AF37);
const Color _kSoftMint = Color(0xFFE7F3EC);
const Color _kBorderMint = Color(0xFFDFE9E3);
const Color _kSurfaceBg = Color(0xFFF3F6F4);

class NetImg extends StatelessWidget {
  final String url;
  final double? height, width;
  final double radius;
  final BoxFit fit;
  const NetImg(
    this.url, {
    super.key,
    this.height,
    this.width,
    this.radius = 0,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      height: height,
      width: width,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_kBrandDark, _kBrandGreen, Color(0xFF3E9A68)],
        ),
      ),
      child: const Icon(Icons.mosque, color: Colors.white70, size: 42),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        height: height,
        width: width,
        fit: fit,
        loadingBuilder: (c, child, p) => p == null
            ? child
            : Container(
                height: height,
                width: width,
                color: _kSoftMint,
                child: const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _kBrandGreen,
                    ),
                  ),
                ),
              ),
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final ValueChanged<int> onTab;
  const HomePage({super.key, required this.onTab});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _pc = PageController(viewportFraction: 0.93);
  Timer? _timer;
  Timer? _tick;
  int _banner = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_pc.hasClients) return;
      _pc.animateToPage(
        (_banner + 1) % 3,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
    _tick = Timer.periodic(
      const Duration(seconds: 30),
      (_) => mounted ? setState(() {}) : null,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommunityProvider>().loadAll(
        city: context.read<AuthProvider>().selectedCity,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tick?.cancel();
    _pc.dispose();
    super.dispose();
  }

  void _push(Widget w) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => w)).then((_) {
        if (mounted) setState(() {});
      });

  String _countdown(List<PrayerTimeItem> prayers, int idx) {
    final now = DateTime.now();
    var t = DateTime(
      now.year,
      now.month,
      now.day,
      prayers[idx].h,
      prayers[idx].m,
    );
    if (!t.isAfter(now)) t = t.add(const Duration(days: 1));
    final d = t.difference(now);
    final h = d.inHours;
    final m = d.inMinutes % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final auth = context.watch<AuthProvider>();
    final community = context.watch<CommunityProvider>();
    final prayers = home.prayerTimes;
    final next = home.nextPrayerIndex();
    final my =
        home.primaryMasjid ??
        MasjidModel(
          id: '0',
          name: 'Discover Masjids',
          area: auth.selectedCity,
          city: auth.selectedCity,
          about: 'Find and follow nearby masjids in your city.',
        );
    final announcements = home.announcements;
    final events = community.events;

    return Scaffold(
      backgroundColor: _kSurfaceBg,
      body: RefreshIndicator(
        color: _kBrandGreen,
        onRefresh: () async {
          await Future.wait([
            home.load(city: auth.selectedCity),
            community.loadAll(city: auth.selectedCity),
            auth.loadNotifications(),
          ]);
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _topHeader(auth, home),
          const SizedBox(height: 14),
          SizedBox(
            height: 172,
            child: PageView(
              controller: _pc,
              onPageChanged: (i) => setState(() => _banner = i),
              children: [
                _promo(
                  home.primaryMasjid?.coverUrl ??
                      home.primaryMasjid?.imageUrl ??
                      kImgHero,
                  home.primaryMasjid?.name ?? 'Connect with\nYour Masjid',
                  home.primaryMasjid != null
                      ? '${home.primaryMasjid!.area}, ${home.primaryMasjid!.city}'
                      : 'Find • Support • Participate',
                  'Explore Masjids',
                  () => widget.onTab(1),
                ),
                _promo(
                  kImgQuran,
                  'Learn Quran\nOnline',
                  'Read • Learn • Practice',
                  'Start Learning',
                  () => _push(const LearnPage()),
                ),
                _promo(
                  kImgCommunity,
                  'Support Your\nCommunity',
                  'Donate • Volunteer • Help',
                  'Join Community',
                  () => widget.onTab(3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < 3; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3.5),
                  width: i == _banner ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: i == _banner
                        ? _kBrandGreen
                        : const Color(0xFFC8D5CD),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _nextPrayerCard(prayers, next),
                const SizedBox(height: 14),
                _surfaceCard(
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Row(
                          children: [
                            _iconBox(Icons.access_time_filled),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                "Today's Prayer Timings",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF15201A),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F7F5),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _kBorderMint),
                              ),
                              child: Text(
                                _today(),
                                maxLines: 1,
                                style: const TextStyle(
                                  color: Color(0xFF4B5A52),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      PrayerRow(selected: next),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _surfaceCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 6,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _quickTile(
                            Icons.mosque,
                            'Find\nMasjid',
                            _kBrandGreen,
                            () => widget.onTab(1),
                          ),
                          _quickTile(
                            Icons.volunteer_activism,
                            'Donate\n(Chanda/Zakat)',
                            const Color(0xFFE07A22),
                            () => widget.onTab(2),
                          ),
                          _quickTile(
                            Icons.groups,
                            'Community\nSupport',
                            _kBrandGreen,
                            () => widget.onTab(3),
                          ),
                          _quickTile(
                            Icons.menu_book,
                            'Islamic\nKnowledge',
                            _kBrandGreen,
                            () => _push(const LearnPage()),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _quickTile(
                            Icons.event_note,
                            'Events &\nPrograms',
                            _kBrandGreen,
                            () => _push(const CommunityPage(initial: 2)),
                          ),
                          _quickTile(
                            Icons.school,
                            'Education\n(Madrasah)',
                            _kBrandGreen,
                            () => _push(const MadrasasPage()),
                          ),
                          _quickTile(
                            Icons.handshake,
                            'Help &\nWelfare',
                            const Color(0xFFE07A22),
                            () => _push(const CommunityPage(initial: 3)),
                          ),
                          _quickTile(
                            Icons.storefront,
                            'Marketplace\n(Halal)',
                            const Color(0xFFE07A22),
                            () => _push(const MarketplacePage()),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _myMasjidCard(my),
                const SizedBox(height: 14),
                _madrasaSection(home.madrasas),
                const SizedBox(height: 18),
                _sectionHead(
                  'Latest Updates',
                  onAll: () => _push(const NotificationsPage()),
                ),
                const SizedBox(height: 8),
                if (announcements.isEmpty)
                  _surfaceCard(
                    child: const Text(
                      'No recent announcements in your area.',
                      style: TextStyle(color: Color(0xFF5D6A63)),
                    ),
                  )
                else
                  for (final a in announcements.take(2)) _updateTile(a),
                const SizedBox(height: 10),
                _sectionHead(
                  'Upcoming Events',
                  onAll: () => _push(const CommunityPage(initial: 2)),
                ),
                const SizedBox(height: 8),
                if (events.isEmpty)
                  _surfaceCard(
                    child: const Text(
                      'No upcoming events yet.',
                      style: TextStyle(color: Color(0xFF5D6A63)),
                    ),
                  )
                else
                  SizedBox(
                    height: 178,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: events.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => _eventCard(events[i]),
                    ),
                  ),
                const SizedBox(height: 16),
                _supportBanner(my),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _iconBox(IconData i) => Container(
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: _kSoftMint,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Icon(i, color: _kBrandGreen, size: 18),
  );

  Widget _sectionHead(String t, {VoidCallback? onAll}) => Row(
    children: [
      Expanded(
        child: Text(
          t,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Color(0xFF15201A),
          ),
        ),
      ),
      if (onAll != null)
        InkWell(
          onTap: onAll,
          borderRadius: BorderRadius.circular(10),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'View All',
                  style: TextStyle(
                    color: _kBrandGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
                Icon(Icons.chevron_right, color: _kBrandGreen, size: 18),
              ],
            ),
          ),
        ),
    ],
  );

  Widget _surfaceCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kBorderMint),
        boxShadow: [
          BoxShadow(
            color: _kBrandDark.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _nextPrayerCard(List<PrayerTimeItem> prayers, int next) {
    final p = prayers[next];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_kBrandGreen, _kBrandDark],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _kBrandDark.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _kAccentGold.withValues(alpha: 0.6)),
            ),
            child: Icon(p.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NEXT PRAYER',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10.5,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${p.name}  •  ${p.time}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'in',
                  style: TextStyle(fontSize: 10, color: Color(0xFF5D6A63)),
                ),
                Text(
                  _countdown(prayers, next),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: _kBrandGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _madrasaSection(List<MasjidModel> madrasas) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHead(
          'Madrasas & Search',
          onAll: () => _push(const MadrasasPage()),
        ),
        const SizedBox(height: 8),
        _surfaceCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _push(const MadrasasPage()),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F6F4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _kBorderMint),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: _kBrandGreen, size: 19),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Search madrasa, area or course (Hifz, Nazra)...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFF7B8981),
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              for (final md in madrasas.take(2))
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _push(const MadrasasPage()),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _kSoftMint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.school,
                            color: _kBrandGreen,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                md.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                '${md.area} • ${md.city}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF5D6A63),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: _kBrandGreen,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _myMasjidCard(MasjidModel my) {
    return _surfaceCard(
      padding: const EdgeInsets.all(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _push(MasjidProfilePage(masjid: my)),
        child: Row(
          children: [
            Stack(
              children: [
                NetImg(
                  my.imageUrl ?? kImgMosque3,
                  width: 94,
                  height: 86,
                  radius: 13,
                ),
                if (my.verified)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified,
                            color: Color(0xFF7CE0A8),
                            size: 11,
                          ),
                          SizedBox(width: 2),
                          Text(
                            'Verified',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Masjid',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                      color: Color(0xFF15201A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${my.name}, ${my.area}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF5A6860),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: _kSoftMint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          my.following
                              ? Icons.check_circle
                              : Icons.add_circle_outline,
                          color: _kBrandGreen,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          my.following ? 'Following' : 'Follow Masjid',
                          style: const TextStyle(
                            color: _kBrandGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: _kBrandGreen,
                backgroundColor: _kSoftMint.withValues(alpha: 0.45),
                side: const BorderSide(color: _kBrandGreen, width: 1.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                minimumSize: const Size(0, 34),
              ),
              onPressed: () => _push(MasjidProfilePage(masjid: my)),
              child: const Text(
                'View',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _updateTile(AnnouncementModel a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: a.important ? const Color(0xFFFDECEC) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: a.important ? const Color(0xFFF5C2C2) : _kBorderMint,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: a.important ? const Color(0xFFFAD4D4) : _kSoftMint,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              a.important ? Icons.push_pin : Icons.campaign,
              color: a.important ? kRed : _kBrandGreen,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        a.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (a.important) const Pill('Important', color: kRed),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  a.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, height: 1.3),
                ),
                const SizedBox(height: 4),
                Text(
                  a.date,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventCard(CommunityItemModel e) {
    final dateStr = e.eventAt != null
        ? '${e.eventAt!.day}/${e.eventAt!.month}/${e.eventAt!.year}'
        : 'Upcoming';
    return Container(
      width: 230,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorderMint),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NetImg(kImgMosque2, height: 82, width: 230),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateStr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF5D6A63),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 13,
                      color: _kBrandGreen,
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        e.city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        final ok = await context
                            .read<CommunityProvider>()
                            .toggleInterest(e);
                        if (!mounted) return;
                        if (ok) {
                          toast(context, 'Joined ${e.title}');
                        }
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: e.interested ? _kSoftMint : _kBrandGreen,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _kBrandGreen),
                        ),
                        child: Text(
                          e.interested ? 'Joined' : 'Join',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: e.interested ? _kBrandGreen : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _supportBanner(MasjidModel my) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEAF5EF), Color(0xFFDCEEE4)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC5DFD0)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFC8E1D3)),
            ),
            child: const Icon(Icons.mosque, color: _kBrandGreen, size: 29),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Support Your Masjid',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF142019),
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Contribute for maintenance, education and welfare.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF45554C),
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _kBrandGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            onPressed: () => _push(DonatePage(masjid: my)),
            child: const Text(
              'Donate',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topHeader(AuthProvider auth, HomeProvider home) {
    final unread = auth.unreadCount;
    final cityNames = <String>{
      auth.selectedCity,
      ...home.cities.map((c) => c.name),
      'Ghaziabad',
      'Delhi',
      'Noida',
    }.toList();
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_kBrandDark, _kBrandGreen],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _kAccentGold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Icon(
                      Icons.mosque,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Assalamu Alaikum, ${auth.user?.name.split(' ').first ?? 'Guest'} 👋',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 1),
                        const Text(
                          'MasjidConnect',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20.5,
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            auth.markAllNotificationsRead();
                            _push(const NotificationsPage());
                          },
                          icon: const Icon(
                            Icons.notifications_none,
                            color: Colors.white,
                            size: 23,
                          ),
                        ),
                      ),
                      if (unread > 0)
                        Positioned(
                          right: 2,
                          top: 2,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE53935),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _kBrandDark,
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              '$unread',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _push(const ProfilePage()),
                    child: Container(
                      padding: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _kAccentGold.withValues(alpha: 0.85),
                          width: 1.5,
                        ),
                      ),
                      child: const CircleAvatar(
                        radius: 17,
                        backgroundColor: Colors.white24,
                        backgroundImage: NetworkImage(kImgAvatar),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: _kBrandGreen,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: auth.selectedCity,
                          isDense: true,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Color(0xFF28312C),
                          ),
                          items: cityNames
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(
                                    c,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF15201A),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) async {
                            if (v == null) return;
                            await auth.setCity(v);
                            if (!mounted) return;
                            await home.load(city: v);
                            if (!mounted) return;
                            await context.read<MasjidProvider>().fetchMasjids(
                              city: v,
                            );
                          },
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () =>
                          toast(context, 'Location updated to ${auth.selectedCity}'),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: _kSoftMint,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.my_location,
                          color: _kBrandGreen,
                          size: 17,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickTile(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.15),
                      color.withValues(alpha: 0.06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: color.withValues(alpha: 0.18)),
                ),
                child: Icon(icon, color: color, size: 25),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 28,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: const TextStyle(
                      fontSize: 10.8,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2823),
                      height: 1.15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _promo(
    String img,
    String title,
    String sub,
    String cta,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.5),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Positioned.fill(child: NetImg(img)),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        _kBrandDark.withValues(alpha: 0.94),
                        _kBrandDark.withValues(alpha: 0.52),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          height: 1.08,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            cta,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 13,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _today() {
    final n = DateTime.now();
    const d = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d[n.weekday - 1]}, ${n.day} ${m[n.month - 1]}';
  }
}

class PrayerRow extends StatelessWidget {
  final int selected;
  final List<PrayerTimeItem>? items;
  const PrayerRow({super.key, required this.selected, this.items});

  @override
  Widget build(BuildContext context) {
    final prayers = items ?? context.watch<HomeProvider>().prayerTimes;
    return Row(
      children: [
        for (int i = 0; i < prayers.length; i++)
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
              decoration: BoxDecoration(
                gradient: i == selected
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [_kBrandGreen, _kBrandDark],
                      )
                    : null,
                color: i == selected ? null : const Color(0xFFF6F9F7),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: i == selected ? _kBrandGreen : _kBorderMint,
                ),
                boxShadow: i == selected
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
                children: [
                  Icon(
                    prayers[i].icon,
                    size: 19,
                    color: i == selected ? Colors.white : _kBrandGreen,
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      prayers[i].name,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: i == selected
                            ? Colors.white
                            : const Color(0xFF1F2723),
                      ),
                    ),
                  ),
                  const SizedBox(height: 1),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      prayers[i].time,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 9.6,
                        fontWeight: FontWeight.w600,
                        color: i == selected
                            ? Colors.white70
                            : const Color(0xFF5D6A63),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final announcements = context.watch<HomeProvider>().announcements;
    final notifications = context.watch<AuthProvider>().notifications;
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(title: 'Notifications', back: true),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          if (notifications.isEmpty && announcements.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No notifications yet'),
              ),
            ),
          for (final n in notifications)
            AppCard(
              color: n.read ? Colors.white : const Color(0xFFEAF5EF),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.notifications_active, color: _kBrandGreen),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.title,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(n.body, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          for (final a in announcements)
            AppCard(
              color: a.important ? const Color(0xFFFDECEC) : Colors.white,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    a.important ? Icons.push_pin : Icons.event,
                    color: a.important ? kRed : _kBrandGreen,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                a.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (a.important)
                              const Pill('Important', color: kRed),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(a.body, style: const TextStyle(fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(
                          a.date,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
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
}
