import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/masjid_model.dart';
import '../providers/feed_provider.dart';
import '../providers/masjid_provider.dart';
import '../services/share.dart';
import '../theme.dart';
import '../widgets.dart';
import 'donate.dart';
import 'home.dart';
import 'extras.dart';

const _kBrandGreen = Color(0xFF0E6B3A);
const _kBrandDark = Color(0xFF084B28);
const _kSoftMint = Color(0xFFE7F3EC);
const _kBannerImg =
    'https://images.unsplash.com/photo-1564769625905-50e93615e769?auto=format&fit=crop&w=1100&q=80';
const _kAvatarImg =
    'https://images.unsplash.com/photo-1584551246679-0daf3d275d0f?auto=format&fit=crop&w=400&q=80';

class MasjidProfilePage extends StatefulWidget {
  final MasjidModel masjid;
  const MasjidProfilePage({super.key, required this.masjid});

  @override
  State<MasjidProfilePage> createState() => _MasjidProfilePageState();
}

class _MasjidProfilePageState extends State<MasjidProfilePage> {
  int _tab = 0;
  bool _bell = false;
  MasjidModel? _fresh;

  MasjidModel get m => _fresh ?? widget.masjid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final mp = context.read<MasjidProvider>();
      final fp = context.read<FeedProvider>();
      final detail = await mp.fetchDetail(widget.masjid.id);
      if (mounted && detail != null) {
        setState(() => _fresh = detail);
      }
      await fp.loadAnnouncements(masjidId: widget.masjid.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      body: Column(
        children: [
          Container(
            color: _kBrandGreen,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 10, 10),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Icon(Icons.mosque, color: Colors.white, size: 30),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'MasjidConnect',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => shareMasjid(context, m),
                      icon: const Icon(Icons.share, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Stack(
                  children: [
                    Image.network(
                      _kBannerImg,
                      height: 185,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 185,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [_kBrandDark, _kBrandGreen],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.15),
                              Colors.black.withValues(alpha: 0.45),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GalleryPage(photos: m.photos),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.photo_library,
                                color: Colors.white,
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Gallery',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 90,
                            height: 56,
                            child: OverflowBox(
                              alignment: Alignment.topLeft,
                              minHeight: 90,
                              maxHeight: 90,
                              minWidth: 90,
                              maxWidth: 90,
                              child: Transform.translate(
                                offset: const Offset(0, -34),
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const CircleAvatar(
                                    radius: 42,
                                    backgroundColor: _kSoftMint,
                                    backgroundImage: NetworkImage(_kAvatarImg),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${m.name}, ${m.area}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 17,
                                            height: 1.2,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF1A221E),
                                          ),
                                        ),
                                      ),
                                      if (m.verified)
                                        const Padding(
                                          padding: EdgeInsets.only(
                                            left: 4,
                                            top: 1,
                                          ),
                                          child: Icon(
                                            Icons.verified,
                                            color: _kBrandGreen,
                                            size: 19,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 15,
                                        color: Color(0xFF606E66),
                                      ),
                                      const SizedBox(width: 2),
                                      Expanded(
                                        child: Text(
                                          m.location,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: Color(0xFF606E66),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 42,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: m.following
                                      ? Colors.white
                                      : _kBrandGreen,
                                  foregroundColor: m.following
                                      ? _kBrandGreen
                                      : Colors.white,
                                  elevation: 0,
                                  side: const BorderSide(
                                    color: _kBrandGreen,
                                    width: 1.4,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                ),
                                onPressed: () async {
                                  await context
                                      .read<MasjidProvider>()
                                      .toggleFollow(m);
                                  if (mounted) setState(() {});
                                },
                                icon: Icon(
                                  m.following ? Icons.check : Icons.add,
                                  size: 19,
                                ),
                                label: Text(
                                  m.following ? 'Following' : 'Follow',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 42,
                            width: 46,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                backgroundColor: _bell
                                    ? _kSoftMint
                                    : Colors.white,
                                side: const BorderSide(
                                  color: Color(0xFFD5E0D9),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () {
                                setState(() => _bell = !_bell);
                                toast(
                                  context,
                                  _bell
                                      ? 'Notifications on'
                                      : 'Notifications off',
                                );
                              },
                              child: Icon(
                                _bell
                                    ? Icons.notifications_active
                                    : Icons.notifications_none,
                                color: _kBrandGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE0EAE4)),
                        ),
                        child: Row(
                          children: [
                            _stat(
                              Icons.groups,
                              '${m.supporters}',
                              'Supporters',
                            ),
                            _dividerV(),
                            _stat(
                              Icons.person_add,
                              '${m.followers}',
                              'Followers',
                            ),
                            _dividerV(),
                            _stat(
                              Icons.account_balance,
                              '${m.committee}',
                              'Committee\nMembers',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _kSoftMint,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFCDE3D6)),
                        ),
                        child: const Text(
                          'Supporters: People who have donated or set up monthly support.\nFollowers: People who follow this masjid for updates and announcements.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF28352E),
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _kBrandGreen,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DonatePage(masjid: m),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.favorite_border,
                                  size: 19,
                                ),
                                label: const Text(
                                  'Donate Now',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: _kBrandGreen,
                                  side: const BorderSide(
                                    color: _kBrandGreen,
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DonatePage(masjid: m, monthly: true),
                                  ),
                                ),
                                icon: const Icon(Icons.event_repeat, size: 19),
                                label: const Text(
                                  'Monthly Support',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE0EAE4)),
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (int i = 0; i < 5; i++)
                                GestureDetector(
                                  onTap: () => setState(() => _tab = i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: _tab == i
                                              ? _kBrandGreen
                                              : Colors.transparent,
                                          width: 3,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      const [
                                        'About',
                                        'Committee',
                                        'Imam & Staff',
                                        'Updates',
                                        'Location',
                                      ][i],
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: _tab == i
                                            ? _kBrandGreen
                                            : const Color(0xFF5D6A63),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_tab == 0) _about(),
                      if (_tab == 1)
                        _people(
                          [
                            if (m.phone != null && m.phone!.isNotEmpty)
                              MasjidPerson('Masjid Office', m.phone!),
                            MasjidPerson(
                              'Verified Committee',
                              '${m.committee} Active Members',
                            ),
                          ],
                          'Committee (${m.committee} Members)',
                        ),
                      if (_tab == 2)
                        _people(
                          [
                            if (m.imamName != null && m.imamName!.isNotEmpty)
                              MasjidPerson(m.imamName!, 'Imam (Khateeb)')
                            else
                              const MasjidPerson(
                                'Masjid Imam',
                                'Imam & Khateeb',
                              ),
                          ],
                          'Imam & Religious Staff',
                        ),
                      if (_tab == 3) _updates(),
                      if (_tab == 4) _location(),
                      const SizedBox(height: 24),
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

  Widget _dividerV() =>
      Container(width: 1, height: 42, color: const Color(0xFFE4ECE7));

  Widget _stat(IconData i, String v, String l) => Expanded(
    child: Column(
      children: [
        Icon(i, color: _kBrandGreen, size: 22),
        const SizedBox(height: 2),
        Text(
          v,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Color(0xFF1A221E),
          ),
        ),
        Text(
          l,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: Color(0xFF606E66)),
        ),
      ],
    ),
  );

  int _nextPrayerIndex(List<PrayerTimeItem> pts) {
    final now = TimeOfDay.now();
    final n = now.hour * 60 + now.minute;
    for (int i = 0; i < pts.length; i++) {
      if (pts[i].h * 60 + pts[i].m > n) return i;
    }
    return 0;
  }

  Widget _about() => Column(
    children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0EAE4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(Icons.mosque, 'About Masjid'),
            Text(
              m.about,
              style: const TextStyle(height: 1.4, color: Color(0xFF28312C)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _fact(Icons.event, '${m.established}', 'Established'),
                _fact(Icons.square_foot, '8,500', 'Area (sq. ft.)'),
                _fact(Icons.people, '${m.capacity}+', 'Capacity'),
                _fact(Icons.layers, '2', 'Floors'),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0EAE4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(Icons.access_time, 'Prayer Timings'),
            PrayerRow(
              selected: _nextPrayerIndex(m.prayerTimes),
              items: m.prayerTimes,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _kSoftMint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.notifications_none, color: _kBrandGreen, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Isha timing will be 7:15 PM from 25 Nov (Winter Timing).',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0EAE4)),
        ),
        child: IconGrid(ratio: 0.82, [
          IconTile(
            Icons.access_time,
            'Prayer\nTimings',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrayerTimingsPage()),
            ),
          ),
          IconTile(Icons.layers, 'Facilities', onTap: _facilities),
          IconTile(
            Icons.event_available,
            'Programs',
            onTap: () => toast(context, 'Jumma Bayan • Madrasa • Weekly Dars'),
          ),
          IconTile(
            Icons.photo_library,
            'Gallery',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => GalleryPage(photos: m.photos)),
            ),
          ),
          IconTile(
            Icons.directions,
            'Directions',
            onTap: () => openMapDirections(
              context,
              lat: m.lat,
              lng: m.lng,
              label: m.name,
              address: m.fullAddress,
            ),
          ),
          IconTile(
            Icons.notifications_none,
            'Subscribe',
            onTap: () => toast(context, 'Subscribed to updates & alerts'),
          ),
          IconTile(
            Icons.volunteer_activism,
            'Donate\n(UPI / Bank)',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DonatePage(masjid: m)),
            ),
          ),
          IconTile(
            Icons.event,
            'Events',
            onTap: () => toast(context, 'Jumma • Programs'),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0EAE4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(Icons.account_balance, 'Bank Account Details'),
            _bank('Bank', 'State Bank of India'),
            _bank('A/c Name', '${m.name} Committee'),
            _bank('A/c No.', '123456789012', copy: true),
            _bank('IFSC', 'SBIN0001234', copy: true),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _kSoftMint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.qr_code_2, size: 62, color: _kBrandDark),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Scan & Donate (UPI)\nmasjid@sbi',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _kBrandGreen,
                      side: const BorderSide(color: _kBrandGreen),
                    ),
                    onPressed: () {
                      Clipboard.setData(
                        const ClipboardData(text: 'masjid@sbi'),
                      );
                      toast(context, 'UPI ID copied');
                    },
                    child: const Text('Copy UPI'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      GestureDetector(
        onTap: () => shareMasjid(context, m),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _kSoftMint,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFCDE3D6)),
          ),
          child: const Row(
            children: [
              Icon(Icons.share, color: _kBrandGreen),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Share Masjid Profile',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Icon(Icons.chevron_right, color: _kBrandGreen),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _location() => Column(
    children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0EAE4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(Icons.location_on, 'Masjid Location & Directions'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _kSoftMint,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFCDE3D6)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _kBrandGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.pin_drop,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          m.fullAddress,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF314038),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${m.distanceKm.toStringAsFixed(1)} km away • ${m.lat.toStringAsFixed(4)}, ${m.lng.toStringAsFixed(4)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _kBrandGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kBrandGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => openMapDirections(
                  context,
                  lat: m.lat,
                  lng: m.lng,
                  label: m.name,
                  address: m.fullAddress,
                ),
                icon: const Icon(Icons.directions),
                label: const Text(
                  'Get Directions (Google Maps)',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _kBrandGreen,
                      side: const BorderSide(color: _kBrandGreen),
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: m.fullAddress));
                      toast(context, 'Address copied');
                    },
                    icon: const Icon(Icons.copy, size: 17),
                    label: const Text('Copy Address'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _kBrandGreen,
                      side: const BorderSide(color: _kBrandGreen),
                    ),
                    onPressed: () => showShareSheet(
                      context,
                      title: '${m.name} Location',
                      message:
                          '*${m.name} Location*\n${m.fullAddress}\nhttps://www.google.com/maps/dir/?api=1&destination=${m.lat},${m.lng}',
                      path: '/masjid/${m.id}',
                    ),
                    icon: const Icon(Icons.share, size: 17),
                    label: const Text('Share Location'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );

  Widget _fact(IconData i, String v, String l) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
      decoration: BoxDecoration(
        color: _kSoftMint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(i, color: _kBrandGreen, size: 20),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              v,
              maxLines: 1,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 9.5, color: Color(0xFF5D6A63)),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _bank(String k, String v, {bool copy = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        SizedBox(
          width: 82,
          child: Text('$k:', style: const TextStyle(color: Colors.black54)),
        ),
        Expanded(
          child: Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        if (copy)
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: v));
              toast(context, '$k copied');
            },
            child: const Icon(Icons.copy, size: 18, color: _kBrandGreen),
          ),
      ],
    ),
  );

  Widget _people(List<MasjidPerson> list, String title) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE0EAE4)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(Icons.groups, title),
        for (final p in list)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: PersonAvatar(p.name, size: 44),
            title: Text(
              p.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(p.role),
            trailing: IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: _kSoftMint),
              icon: const Icon(Icons.call, color: _kBrandGreen, size: 20),
              onPressed: () => toast(context, 'Calling ${p.name}...'),
            ),
          ),
      ],
    ),
  );

  Widget _updates() {
    final list = context
        .watch<FeedProvider>()
        .announcements
        .where((a) => a.masjidId == m.id)
        .toList();
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: Text('No updates yet')),
      );
    }
    return Column(
      children: [
        for (final a in list)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: a.important ? const Color(0xFFFDECEC) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: a.important
                  ? const Color(0xFFF5C2C2)
                  : const Color(0xFFE0EAE4),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                a.important ? Icons.push_pin : Icons.campaign,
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
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        if (a.important) const Pill('Important', color: kRed),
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
    );
  }

  void _facilities() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Facilities',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            for (final f in [
              'Wudu area',
              'Ladies prayer section',
              'Madrasa hall',
              'Parking',
              'Drinking water',
              'Library',
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: _kBrandGreen,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(f),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
