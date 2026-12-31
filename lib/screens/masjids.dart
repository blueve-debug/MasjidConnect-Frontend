import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/masjid_provider.dart';
import '../services/share.dart';
import '../widgets.dart';
import 'masjid_profile.dart';
import 'extras.dart';
import 'profile.dart';

const _kBrandGreen = Color(0xFF0E6B3A);
const _kBrandDark = Color(0xFF084B28);
const _kAccentGold = Color(0xFFD4AF37);
const _kSoftMint = Color(0xFFE7F3EC);
const _kBorderMint = Color(0xFFDFE9E3);
const _kSurfaceBg = Color(0xFFF3F6F4);
const _kAvatarUrl =
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80';
const _kMasjidPhotos = [
  'https://images.unsplash.com/photo-1564769625905-50e93615e769?auto=format&fit=crop&w=500&q=80',
  'https://images.unsplash.com/photo-1584551246679-0daf3d275d0f?auto=format&fit=crop&w=500&q=80',
  'https://images.unsplash.com/photo-1591604129939-f1efa4d9f7fa?auto=format&fit=crop&w=500&q=80',
  'https://images.unsplash.com/photo-1519817650390-64a93db51149?auto=format&fit=crop&w=500&q=80',
];

class MasjidsPage extends StatefulWidget {
  const MasjidsPage({super.key});

  @override
  State<MasjidsPage> createState() => _MasjidsPageState();
}

class _MasjidsPageState extends State<MasjidsPage> {
  String _q = '';
  int _f = 0;

  @override
  Widget build(BuildContext context) {
    final masjidProv = context.watch<MasjidProvider>();
    final auth = context.watch<AuthProvider>();
    final unread = auth.unreadCount;

    var list = masjidProv.masjids
        .where(
          (m) => ('${m.name} ${m.area} ${m.location}').toLowerCase().contains(
            _q.toLowerCase(),
          ),
        )
        .toList();
    if (_f == 1) list = list.where((m) => m.following).toList();
    if (_f == 2) list = list.where((m) => m.verified).toList();
    if (_f == 3) {
      list = List.of(list)..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }

    return Scaffold(
      backgroundColor: _kSurfaceBg,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_kBrandDark, _kBrandGreen],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 13),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _kAccentGold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: const Icon(
                        Icons.mosque,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Find Masjid',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20.5,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Nearby masjids in your area',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddMasjidPage(),
                            ),
                          );
                          setState(() {});
                        },
                        icon: const Icon(
                          Icons.add_location_alt_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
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
                              toast(context, 'Notifications synced');
                            },
                            icon: const Icon(
                              Icons.notifications_none,
                              color: Colors.white,
                              size: 22,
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
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfilePage()),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(1.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _kAccentGold.withValues(alpha: 0.8),
                            width: 1.5,
                          ),
                        ),
                        child: const CircleAvatar(
                          radius: 17,
                          backgroundColor: Colors.white24,
                          backgroundImage: NetworkImage(_kAvatarUrl),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: _kBorderMint)),
            ),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                    hintText: 'Search masjid or area',
                    hintStyle: const TextStyle(
                      color: Color(0xFF7B8981),
                      fontSize: 13.5,
                    ),
                    prefixIcon: const Icon(Icons.search, color: _kBrandGreen),
                    filled: true,
                    fillColor: const Color(0xFFF3F6F4),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _kBorderMint),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _kBorderMint),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: _kBrandGreen,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final entry in const [
                        (0, 'All'),
                        (1, 'Following'),
                        (2, 'Verified'),
                        (3, 'Location'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            avatar: entry.$1 == 3
                                ? Icon(
                                    Icons.location_on,
                                    size: 16,
                                    color: _f == 3 ? Colors.white : _kBrandGreen,
                                  )
                                : null,
                            label: Text(entry.$2),
                          selected: _f == entry.$1,
                          selectedColor: _kBrandGreen,
                          backgroundColor: const Color(0xFFF1F5F3),
                          side: BorderSide(
                            color: _f == entry.$1 ? _kBrandGreen : _kBorderMint,
                          ),
                          showCheckmark: false,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          labelStyle: TextStyle(
                            color: _f == entry.$1
                                ? Colors.white
                                : const Color(0xFF28312C),
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                          onSelected: (_) => setState(() => _f = entry.$1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: masjidProv.loading && list.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : list.isEmpty
                    ? RefreshIndicator(
                        onRefresh: () => masjidProv.fetchMasjids(q: _q),
                        child: ListView(
                          children: const [
                            SizedBox(height: 120),
                            Center(child: Text('No masjid found')),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => masjidProv.fetchMasjids(q: _q),
                        child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final m = list[i];
                      final img =
                          m.imageUrl ??
                          _kMasjidPhotos[i % _kMasjidPhotos.length];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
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
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MasjidProfilePage(masjid: m),
                              ),
                            );
                            setState(() {});
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.network(
                                        img,
                                        width: 66,
                                        height: 66,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 66,
                                          height: 66,
                                          decoration: const BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                _kBrandDark,
                                                _kBrandGreen,
                                              ],
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.mosque,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  '${m.name}, ${m.area}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 15.5,
                                                    color: Color(0xFF15201A),
                                                  ),
                                                ),
                                              ),
                                              if (m.verified)
                                                const Padding(
                                                  padding: EdgeInsets.only(
                                                    left: 4,
                                                  ),
                                                  child: Icon(
                                                    Icons.verified,
                                                    color: _kBrandGreen,
                                                    size: 17,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            m.location,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Color(0xFF606E66),
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: m.following
                                            ? Colors.white
                                            : _kBrandGreen,
                                        backgroundColor: m.following
                                            ? _kBrandGreen
                                            : _kSoftMint.withValues(
                                                alpha: 0.45,
                                              ),
                                        side: const BorderSide(
                                          color: _kBrandGreen,
                                          width: 1.3,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 13,
                                          vertical: 6,
                                        ),
                                        minimumSize: const Size(0, 34),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () async {
                                        final ok = await masjidProv.toggleFollow(m);
                                        if (!context.mounted) return;
                                        if (ok) {
                                          toast(
                                            context,
                                            m.following
                                                ? 'Following ${m.name}'
                                                : 'Unfollowed ${m.name}',
                                          );
                                        }
                                      },
                                      child: Text(
                                        m.following ? 'Following' : 'Follow',
                                        maxLines: 1,
                                        softWrap: false,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF6F9F7),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: _kBorderMint),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _kSoftMint,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          '${m.followers} followers',
                                          maxLines: 1,
                                          softWrap: false,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: _kBrandGreen,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _f == 3
                                              ? '${m.distanceKm.toStringAsFixed(1)} km • ${m.supporters} supporters'
                                              : '${m.supporters} supporters',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF5A6860),
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        borderRadius: BorderRadius.circular(14),
                                        onTap: () => openMapDirections(
                                          context,
                                          lat: m.lat,
                                          lng: m.lng,
                                          label: m.name,
                                          address: m.fullAddress,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _kSoftMint,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.directions,
                                                color: _kBrandGreen,
                                                size: 14,
                                              ),
                                              SizedBox(width: 3),
                                              Text(
                                                'Go',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
                                                  color: _kBrandGreen,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: _kBrandGreen,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
