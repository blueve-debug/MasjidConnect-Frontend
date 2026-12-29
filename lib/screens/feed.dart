import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../models/post_model.dart';
import '../providers/feed_provider.dart';
import '../providers/masjid_provider.dart';
import '../services/share.dart';
import '../theme.dart';
import '../widgets.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});
  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedProvider>().loadFeed();
    });
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.watch<FeedProvider>();
    final posts = fp.posts;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('Feed'),
        backgroundColor: kGreen,
        foregroundColor: Colors.white,
      ),
      body: fp.loading && posts.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => fp.loadFeed(),
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  if (posts.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('No posts yet'),
                      ),
                    ),
                  for (final p in posts)
                    AppCard(
                      onTap: () => Navigator.of(context).pushNamed(
                        p.campaign ? '/campaign/${p.id}' : '/post/${p.id}',
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p.masjid} • ${p.time}',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            p.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(p.body),
                          if (p.imageUrl != null) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                p.imageUrl!,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox(height: 60),
                              ),
                            ),
                          ],
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: () => fp.toggleLike(p),
                                icon: Icon(
                                  p.liked
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                ),
                                label: Text('${p.likes}'),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: () => sharePost(context, p),
                                icon: const Icon(Icons.share),
                                label: const Text('Share'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class ReelsPage extends StatefulWidget {
  final String? initialId;
  const ReelsPage({super.key, this.initialId});
  @override
  State<ReelsPage> createState() => _ReelsPageState();
}

class _ReelsPageState extends State<ReelsPage> {
  PageController? _pages;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final fp = context.read<FeedProvider>();
      await fp.loadReels();
      if (!mounted) return;
      final idx = fp.reels.indexWhere((r) => r.id == widget.initialId);
      setState(() {
        _current = idx < 0 ? 0 : idx;
        _pages = PageController(initialPage: _current);
      });
    });
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.watch<FeedProvider>();
    final reels = fp.reels;
    final masjidProv = context.watch<MasjidProvider>();
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Reels'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      body: fp.loading && reels.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : reels.isEmpty
              ? const Center(
                  child: Text(
                    'No reels yet',
                    style: TextStyle(color: Colors.white70),
                  ),
                )
              : PageView.builder(
                  controller: _pages ??= PageController(initialPage: _current),
                  scrollDirection: Axis.vertical,
                  itemCount: reels.length,
                  onPageChanged: (i) => setState(() => _current = i),
                  itemBuilder: (context, i) {
                    final r = reels[i];
                    final mName = r.masjidName.isNotEmpty
                        ? r.masjidName
                        : (masjidProv.byId(r.masjidId)?.name ?? '');
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        _Media(reel: r, active: i == _current),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 24,
                          child: SafeArea(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Text(
                                    '$mName\n${r.caption}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      shadows: [Shadow(blurRadius: 8)],
                                    ),
                                  ),
                                ),
                                Column(
                                  children: [
                                    IconButton.filledTonal(
                                      onPressed: () => fp.toggleReelLike(r),
                                      icon: Icon(
                                        r.liked
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                      ),
                                    ),
                                    Text(
                                      '${r.likes}',
                                      style:
                                          const TextStyle(color: Colors.white),
                                    ),
                                    const SizedBox(height: 10),
                                    IconButton.filledTonal(
                                      onPressed: () => shareOnWhatsApp(
                                        context,
                                        '*${r.caption}*',
                                        '/reels/${r.id}',
                                      ),
                                      icon: const Icon(Icons.share),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
    );
  }
}

class _Media extends StatefulWidget {
  final ReelModel reel;
  final bool active;
  const _Media({required this.reel, required this.active});
  @override
  State<_Media> createState() => _MediaState();
}

class _MediaState extends State<_Media> {
  VideoPlayerController? _video;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    if (widget.reel.videoUrl.isEmpty) return;
    final c = VideoPlayerController.networkUrl(Uri.parse(widget.reel.videoUrl));
    _video = c;
    c
        .initialize()
        .then((_) async {
          if (!mounted) return;
          await c.setLooping(true);
          if (!mounted) return;
          setState(() => _ready = true);
          if (widget.active) await c.play();
        })
        .catchError((Object _) {});
  }

  @override
  void didUpdateWidget(_Media old) {
    super.didUpdateWidget(old);
    if (!_ready || old.active == widget.active) return;
    widget.active ? _video!.play() : _video!.pause();
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = _video;
    if (v != null && _ready) {
      // Browser autoplay block kare to tap se play hoga.
      return GestureDetector(
        onTap: () => v.value.isPlaying ? v.pause() : v.play(),
        child: Center(
          child: AspectRatio(
            aspectRatio: v.value.aspectRatio,
            child: VideoPlayer(v),
          ),
        ),
      );
    }
    return Image.network(
      widget.reel.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black),
    );
  }
}
