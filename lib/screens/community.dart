import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/post_model.dart';
import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../providers/donation_provider.dart';
import '../providers/feed_provider.dart';
import '../services/share.dart';
import '../widgets.dart';
import 'campaign.dart';
import 'profile.dart';

const Color _kBrandGreen = Color(0xFF0E6B3A);
const Color _kBrandDark = Color(0xFF084B28);
const Color _kAccentGold = Color(0xFFD4AF37);
const Color _kSoftMint = Color(0xFFE7F3EC);
const Color _kBorderMint = Color(0xFFDFE9E3);
const Color _kSurfaceBg = Color(0xFFF3F6F4);

class CommunityPage extends StatefulWidget {
  final int initial;
  const CommunityPage({super.key, this.initial = 0});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  int _filter = 0;
  String _city = 'Ghaziabad';
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _city = context.read<AuthProvider>().selectedCity;
      context.read<FeedProvider>().loadFeed();
      context.read<CommunityProvider>().loadAll(city: _city);
    });
  }

  static const _masjidAvatar =
      'https://images.unsplash.com/photo-1584551246679-0daf3d275d0f?auto=format&fit=crop&w=300&q=80';
  static const _hallPhoto =
      'https://images.unsplash.com/photo-1564769625905-50e93615e769?auto=format&fit=crop&w=900&q=80';
  static const _profileAvatar =
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80';

  final List<_Supporter> _supporters = const [
    _Supporter(
      name: 'Arif Khan',
      amount: 1000,
      time: '2h ago',
      avatar:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=200&q=80',
    ),
    _Supporter(
      name: 'Ayesha Begum',
      amount: 500,
      time: '3h ago',
      avatar:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=200&q=80',
    ),
    _Supporter(
      name: 'Imran Ahmad',
      amount: 1000,
      time: '4h ago',
      avatar:
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=200&q=80',
    ),
    _Supporter(name: 'Zeeshan Ali', amount: 500, time: '5h ago', avatar: null),
    _Supporter(
      name: 'Rizwan Khan',
      amount: 2000,
      time: '6h ago',
      avatar:
          'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=200&q=80',
    ),
    _Supporter(
      name: 'Sana Fatima',
      amount: 1000,
      time: '7h ago',
      avatar:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=200&q=80',
    ),
  ];

  void _openSearch() {
    final c = TextEditingController(text: _query);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Search Community'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Masjid, campaign, city...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _query = '');
              Navigator.pop(ctx);
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _kBrandGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() => _query = c.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _pickCity() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final city in [
              'Ghaziabad, UP',
              'Noida, UP',
              'Delhi NCR',
              'Bareilly, UP',
            ])
              ListTile(
                leading: const Icon(Icons.location_on, color: _kBrandGreen),
                title: Text(city),
                trailing: _city == city
                    ? const Icon(Icons.check, color: _kBrandGreen)
                    : null,
                onTap: () {
                  setState(() => _city = city);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.watch<FeedProvider>();
    final auth = context.watch<AuthProvider>();
    final unreadNotifs = auth.unreadCount;
    final chips = ['All Posts', 'My City', 'Masjid', 'Donations', 'Education'];
    final filtered = fp.posts.where((p) {
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final match =
            p.title.toLowerCase().contains(q) ||
            p.masjid.toLowerCase().contains(q) ||
            p.body.toLowerCase().contains(q);
        if (!match) return false;
      }
      if (_filter == 1) {
        return p.city.toLowerCase().contains(
          _city.split(',').first.toLowerCase(),
        );
      }
      if (_filter == 2) return p.masjid.toLowerCase().contains('masjid');
      if (_filter == 3) return p.campaign;
      if (_filter == 4) {
        return p.title.toLowerCase().contains('quran') ||
            p.title.toLowerCase().contains('educ');
      }
      return true;
    }).toList();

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
                            'Masjid Connect',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20.5,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Our Community, Our Support',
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
                        onPressed: _openSearch,
                        icon: const Icon(
                          Icons.search,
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
                              toast(context, 'Notifications marked as read');
                            },
                            icon: const Icon(
                              Icons.notifications_none,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                        if (unreadNotifs > 0)
                          Positioned(
                            right: 2,
                            top: 2,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE53935),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _kBrandDark,
                                  width: 1.2,
                                ),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              child: Text(
                                '$unreadNotifs',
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
                          backgroundImage: NetworkImage(_profileAvatar),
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
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: chips.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) {
                  final active = _filter == i;
                  final label = i == 1 ? 'My City ⌄' : chips[i];
                  return GestureDetector(
                    onTap: () {
                      setState(() => _filter = i);
                      if (i == 1) _pickCity();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? _kBrandGreen : const Color(0xFFF1F5F3),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: active ? _kBrandGreen : _kBorderMint,
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: active
                              ? Colors.white
                              : const Color(0xFF333A36),
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await Future.wait([
                  fp.loadFeed(),
                  context.read<CommunityProvider>().loadAll(city: _city),
                ]);
              },
              child: fp.loading && filtered.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                      children: [
                        if (filtered.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text('No posts or campaigns found'),
                            ),
                          )
                        else
                          for (final p in filtered)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _ReferenceCampaignCard(
                                key: ValueKey(p.id),
                                post: p,
                                masjid: p.masjid,
                                city: p.city.isNotEmpty ? p.city : _city,
                                time: p.time,
                                title: p.title,
                                body: p.body,
                                avatarUrl: p.avatarUrl ?? _masjidAvatar,
                                bannerUrl: p.imageUrl ?? _hallPhoto,
                                requiredAmt: p.required,
                                collectedAmt: p.collected,
                                supportersCount: p.supporters,
                                supporters: _supporters,
                                likes: p.likes,
                                comments: p.comments,
                              ),
                            ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Supporter {
  final String name;
  final int amount;
  final String time;
  final String? avatar;
  const _Supporter({
    required this.name,
    required this.amount,
    required this.time,
    this.avatar,
  });
}

class _ReferenceCampaignCard extends StatefulWidget {
  final PostModel post;
  final String masjid;
  final String city;
  final String time;
  final String title;
  final String body;
  final String avatarUrl;
  final String bannerUrl;
  final int requiredAmt;
  final int collectedAmt;
  final int supportersCount;
  final List<_Supporter> supporters;
  final int likes;
  final int comments;

  const _ReferenceCampaignCard({
    super.key,
    required this.post,
    required this.masjid,
    required this.city,
    required this.time,
    required this.title,
    required this.body,
    required this.avatarUrl,
    required this.bannerUrl,
    required this.requiredAmt,
    required this.collectedAmt,
    required this.supportersCount,
    required this.supporters,
    required this.likes,
    required this.comments,
  });

  @override
  State<_ReferenceCampaignCard> createState() => _ReferenceCampaignCardState();
}

class _ReferenceCampaignCardState extends State<_ReferenceCampaignCard> {
  bool _followed = false;
  bool _liked = false;
  int _pollIndex = 0;
  late int _collected = widget.collectedAmt;
  late int _likes = widget.likes;
  late int _comments = widget.comments;
  late int _supportersCount = widget.supportersCount;

  void _openSupportSheet() {
    int selected = 500;
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Support ${widget.masjid}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final a in [250, 500, 1000, 2500])
                    ChoiceChip(
                      label: Text(inr(a)),
                      selected: selected == a && ctrl.text.isEmpty,
                      selectedColor: _kSoftMint,
                      onSelected: (_) => setS(() {
                        selected = a;
                        ctrl.clear();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setS(() {}),
                decoration: const InputDecoration(
                  prefixText: '₹ ',
                  hintText: 'Custom amount',
                ),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                'Support Now',
                icon: Icons.favorite_border,
                onTap: () async {
                  final amt = ctrl.text.trim().isNotEmpty
                      ? int.tryParse(ctrl.text.trim())
                      : selected;
                  if (amt == null || amt <= 0) return;
                  Navigator.pop(ctx);
                  if (widget.post.masjidId != null) {
                    final dp = context.read<DonationProvider>();
                    final res = await dp.donate(
                      masjidId: widget.post.masjidId!,
                      amount: amt,
                      category: widget.post.campaign ? 'CAMPAIGN' : 'GENERAL',
                      campaignId: widget.post.campaign ? widget.post.id : null,
                      purpose: widget.title,
                    );
                    if (!mounted) return;
                    if (res == null) {
                      toast(context, dp.error ?? 'Could not process support');
                      return;
                    }
                  }
                  setState(() {
                    _collected += amt;
                    _supportersCount++;
                  });
                  toast(context, 'JazakAllah Khair! ${inr(amt)} added');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openCommentSheet() {
    final c = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: c,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Write a comment...',
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send, color: _kBrandGreen),
              onPressed: () async {
                final text = c.text.trim();
                if (text.isEmpty) return;
                Navigator.pop(ctx);
                final res = await context.read<FeedProvider>().addComment(
                  widget.post.id,
                  text,
                );
                if (!mounted) return;
                if (res != null) {
                  setState(() => _comments++);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pct = widget.requiredAmt == 0
        ? 0.0
        : (_collected / widget.requiredAmt).clamp(0.0, 1.0);

    return Container(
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
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(widget.avatarUrl),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.masjid,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF15201A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified,
                          color: _kBrandGreen,
                          size: 17,
                        ),
                      ],
                    ),
                    Text(
                      '${widget.city} • ${widget.time}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF67726C),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _followed ? Colors.white : _kBrandGreen,
                  backgroundColor: _followed ? _kBrandGreen : Colors.white,
                  side: const BorderSide(color: _kBrandGreen, width: 1.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 6,
                  ),
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => setState(() => _followed = !_followed),
                child: Text(
                  _followed ? 'Following' : 'Follow',
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => toast(context, 'Report & bookmark options'),
                icon: const Icon(Icons.more_vert, color: Color(0xFF2B332F)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('📢', style: TextStyle(fontSize: 19)),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CampaignDetailPage(
                        masjidName: widget.masjid,
                        city: widget.city,
                        title: widget.title,
                        body: widget.body,
                        bannerUrl: widget.bannerUrl,
                        avatarUrl: widget.avatarUrl,
                        requiredAmt: widget.requiredAmt,
                        collectedAmt: _collected,
                      ),
                    ),
                  ),
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF15201A),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.body,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF2A312D),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 46,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    widget.bannerUrl,
                    height: 124,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(height: 124, color: _kSoftMint),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 54,
                child: Container(
                  height: 124,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _kSoftMint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFCDE3D6)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.track_changes,
                                      size: 13,
                                      color: _kBrandGreen,
                                    ),
                                    SizedBox(width: 3),
                                    Flexible(
                                      child: Text(
                                        'Required Amount',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  inr(widget.requiredAmt),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF16201A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      size: 13,
                                      color: _kBrandGreen,
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      'Collected',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  inr(_collected),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: _kBrandGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 10,
                              backgroundColor: Colors.white,
                              valueColor: const AlwaysStoppedAnimation(
                                _kBrandGreen,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${(pct * 100).round()}% Completed',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF16201A),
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
          const SizedBox(height: 14),
          const Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: _kBrandGreen, size: 20),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Poll: How would you like to support?',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _pollTile(
                0,
                Icons.payments_outlined,
                'Donate Money',
                '(Any Amount)',
              ),
              const SizedBox(width: 7),
              _pollTile(1, Icons.layers_outlined, 'Sponsor a', 'Carpet'),
              const SizedBox(width: 7),
              _pollTile(
                2,
                Icons.view_module_outlined,
                'Support',
                'Construction',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F9F7),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _kBorderMint),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.groups_2, color: _kBrandGreen, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Our Supporters ($_supportersCount)',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => toast(
                        context,
                        'Showing all $_supportersCount supporters',
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFD5E0D9)),
                        ),
                        child: const Text(
                          'View All >',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 98,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.supporters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final s = widget.supporters[i];
                      return SizedBox(
                        width: 72,
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: const Color(0xFFDCE4DF),
                              backgroundImage: s.avatar != null
                                  ? NetworkImage(s.avatar!)
                                  : null,
                              child: s.avatar == null
                                  ? const Icon(
                                      Icons.person,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              inr(s.amount),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A221E),
                              ),
                            ),
                            Text(
                              s.time,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF7B8680),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFE5EAE7)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    await context.read<FeedProvider>().toggleLike(widget.post);
                    if (mounted) {
                      setState(() {
                        _liked = widget.post.liked;
                        _likes = widget.post.likes;
                      });
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _liked ? Icons.favorite : Icons.favorite_border,
                          size: 18,
                          color: _liked ? Colors.red : const Color(0xFF28312C),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Like ($_likes)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _openCommentSheet,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline,
                          size: 18,
                          color: Color(0xFF28312C),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Comment ($_comments)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () =>
                    shareByTitle(context, widget.title, widget.body),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shortcut, size: 19, color: Color(0xFF28312C)),
                      SizedBox(width: 3),
                      Text(
                        'Share',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _kBrandGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              onPressed: _openSupportSheet,
              icon: const Icon(Icons.favorite_border, size: 18),
              label: const Text(
                'Support Now',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pollTile(int idx, IconData icon, String title, String sub) {
    final sel = _pollIndex == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _pollIndex = idx),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
          decoration: BoxDecoration(
            color: sel ? const Color(0xFFF3FAF6) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: sel ? _kBrandGreen : const Color(0xFFDDE3DF),
              width: sel ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: _kBrandGreen, size: 22),
              const SizedBox(width: 5),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.8,
                        color: Color(0xFF5A655F),
                      ),
                    ),
                  ],
                ),
              ),
              if (sel)
                const Icon(Icons.check_circle, color: _kBrandGreen, size: 15),
            ],
          ),
        ),
      ),
    );
  }
}
