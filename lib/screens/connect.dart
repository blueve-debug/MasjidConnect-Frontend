import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/masjid_model.dart';
import '../models/post_model.dart';
import '../providers/feed_provider.dart';
import '../providers/masjid_provider.dart';
import '../services/share.dart';
import '../theme.dart';
import '../widgets.dart';
import 'campaign.dart';
import 'donate.dart';

const _kDefaultBanner =
    'https://images.unsplash.com/photo-1584551246679-0daf3d275d0f?auto=format&fit=crop&w=900&q=80';

void openPath(BuildContext c, String path) =>
    Navigator.of(c).pushNamed(path);

Widget _card({
  required String title,
  required String body,
  required VoidCallback onShare,
  required String path,
  required BuildContext context,
  bool open = true,
}) => AppCard(
  onTap: open ? () => openPath(context, path) : null,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      Text(body),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: kGreen),
            onPressed: onShare,
            icon: const Icon(Icons.share, size: 18),
            label: const Text('WhatsApp'),
          ),
          OutlinedButton.icon(
            onPressed: () => copyLink(context, path),
            icon: const Icon(Icons.link, size: 18),
            label: const Text('Copy link'),
          ),
        ],
      ),
    ],
  ),
);

Widget _announcement(
  BuildContext c,
  AnnouncementModel a, {
  bool open = true,
}) => _card(
  context: c,
  title: a.title,
  body: '${a.body}\n${a.masjidName ?? ''} • ${a.date}',
  path: '/announcement/${a.id}',
  onShare: () => shareAnnouncement(c, a),
  open: open,
);

Widget _jumma(BuildContext c, JummaUpdateModel j, {bool open = true}) => _card(
  context: c,
  title: 'Jumma • ${j.masjidName ?? ''}',
  body:
      'Khutbah: ${j.khutbah}\nJamaat: ${j.jamaat}\n'
      'Bayan: ${j.topic}\nBy: ${j.speaker}',
  path: '/jumma/${j.id}',
  onShare: () => shareJumma(c, j),
  open: open,
);

class ConnectPage extends StatefulWidget {
  const ConnectPage({super.key});
  @override
  State<ConnectPage> createState() => _ConnectPageState();
}

class _ConnectPageState extends State<ConnectPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedProvider>().loadAnnouncements();
      context.read<FeedProvider>().loadFeed();
      context.read<MasjidProvider>().fetchJummaUpdates();
    });
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.watch<FeedProvider>();
    final mp = context.watch<MasjidProvider>();

    final tabs = <List<Widget>>[
      [for (final a in fp.announcements) _announcement(context, a)],
      [for (final j in mp.jummaUpdates) _jumma(context, j)],
      [
        for (final p in fp.posts.where((p) => p.campaign))
          _card(
            context: context,
            title: p.title,
            body:
                '${p.body}\n${inr(p.collected)} of ${inr(p.required)} collected',
            path: '/campaign/${p.id}',
            onShare: () => sharePost(context, p),
          ),
      ],
      [
        for (final m in mp.masjids)
          _card(
            context: context,
            title: 'Donate • ${m.name}',
            body: m.location,
            path: '/donate/${m.id}',
            onShare: () => shareDonation(context, m),
          ),
      ],
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          title: const Text('WhatsApp Connect'),
          backgroundColor: kGreen,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Announcements'),
              Tab(text: 'Jumma'),
              Tab(text: 'Fundraising'),
              Tab(text: 'Donation Links'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final list in tabs)
              ListView(
                padding: const EdgeInsets.all(14),
                children: list.isEmpty
                    ? const [Center(child: Text('Abhi koi update nahi'))]
                    : list,
              ),
          ],
        ),
      ),
    );
  }
}

/// Shared link se khulne wala single page.
class LinkPage extends StatelessWidget {
  final String title;
  final List<Widget> Function(BuildContext) children;
  const LinkPage({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: kBg,
    appBar: AppBar(
      title: Text(title),
      backgroundColor: kGreen,
      foregroundColor: Colors.white,
    ),
    body: ListView(
      padding: const EdgeInsets.all(14),
      children: children(context),
    ),
  );
}

Widget announcementPage(AnnouncementModel a) => LinkPage(
  title: 'Announcement',
  children: (c) => [_announcement(c, a, open: false)],
);

Widget jummaPage(JummaUpdateModel j) => LinkPage(
  title: 'Jumma Update',
  children: (c) => [_jumma(c, j, open: false)],
);

Widget postPage(PostModel p) => LinkPage(
  title: p.masjid,
  children: (c) => [
    _card(
      context: c,
      title: p.title,
      body: p.body,
      path: '/post/${p.id}',
      onShare: () => sharePost(c, p),
      open: false,
    ),
  ],
);

Widget campaignPage(PostModel p) => CampaignDetailPage(
  masjidName: p.masjid,
  city: p.city,
  title: p.title,
  body: p.body,
  bannerUrl: p.imageUrl ?? _kDefaultBanner,
  avatarUrl: p.avatarUrl ?? _kDefaultBanner,
  requiredAmt: p.required,
  collectedAmt: p.collected,
  masjidId: p.masjidId,
  campaignId: p.id,
);

Widget donatePage(MasjidModel m) => DonatePage(masjid: m);
