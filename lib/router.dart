import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main.dart';
import 'models/masjid_model.dart';
import 'models/post_model.dart';
import 'providers/feed_provider.dart';
import 'providers/masjid_provider.dart';
import 'screens/auth.dart';
import 'screens/community.dart';
import 'screens/connect.dart';
import 'screens/feed.dart';
import 'screens/learn.dart';
import 'screens/masjid_profile.dart';
import 'screens/shell.dart';
import 'services/links.dart';
import 'services/masjid_service.dart';
import 'services/post_service.dart';

Widget _page(BuildContext context, AppLink l) {
  switch (l.page) {
    case '':
      return const StartupGate();
    case 'auth':
      return const AuthScreen();
    case 'home':
      return Shell(key: shellKey);
    case 'feed':
      return const FeedPage();
    case 'reels':
      return ReelsPage(initialId: l.id);
    case 'connect':
      return const ConnectPage();
    case 'community':
      return const CommunityPage();
    case 'quran':
      return const LearnPage();
    case 'masjid':
      return _AsyncLoaderPage<MasjidModel>(
        load: () async {
          final cached = context.read<MasjidProvider>().byId(l.id);
          if (cached != null) return cached;
          if (l.id == null) return null;
          return MasjidService().getMasjidDetail(l.id!);
        },
        builder: (m) => MasjidProfilePage(masjid: m),
      );
    case 'donate':
      return _AsyncLoaderPage<MasjidModel>(
        load: () async {
          final cached = context.read<MasjidProvider>().byId(l.id);
          if (cached != null) return cached;
          if (l.id == null) return null;
          return MasjidService().getMasjidDetail(l.id!);
        },
        builder: donatePage,
      );
    case 'announcement':
      return _AsyncLoaderPage<AnnouncementModel>(
        load: () async {
          final cached = context.read<FeedProvider>().announcementById(l.id);
          if (cached != null) return cached;
          if (l.id == null) return null;
          return PostService().getAnnouncementById(l.id!);
        },
        builder: announcementPage,
      );
    case 'jumma':
      return _AsyncLoaderPage<JummaUpdateModel>(
        load: () async {
          final list = context.read<MasjidProvider>().jummaUpdates;
          for (final j in list) {
            if (j.id == l.id) return j;
          }
          final fresh = await MasjidService().getJummaUpdates();
          for (final j in fresh) {
            if (j.id == l.id) return j;
          }
          return null;
        },
        builder: jummaPage,
      );
    case 'post':
      return _AsyncLoaderPage<PostModel>(
        load: () async {
          final cached = context.read<FeedProvider>().postById(l.id);
          if (cached != null) return cached;
          if (l.id == null) return null;
          return PostService().getPostById(l.id!);
        },
        builder: postPage,
      );
    case 'campaign':
      return _AsyncLoaderPage<PostModel>(
        load: () async {
          final cached = context.read<FeedProvider>().postById(l.id);
          if (cached != null && cached.campaign) return cached;
          if (l.id == null) return null;
          final p = await PostService().getPostById(l.id!);
          return p.campaign ? p : null;
        },
        builder: campaignPage,
      );
  }
  return LinkPage(
    title: 'Not found',
    children: (c) => const [
      Center(child: Text('Yeh page available nahi hai.')),
    ],
  );
}

class _AsyncLoaderPage<T> extends StatelessWidget {
  final Future<T?> Function() load;
  final Widget Function(T data) builder;

  const _AsyncLoaderPage({required this.load, required this.builder});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T?>(
      future: load(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final data = snap.data;
        if (data == null) {
          return LinkPage(
            title: 'Not found',
            children: (_) => const [
              Center(child: Text('Yeh page available nahi hai.')),
            ],
          );
        }
        return builder(data);
      },
    );
  }
}

Route<dynamic> onGenerateRoute(RouteSettings s) {
  final link = parseLink(s.name ?? '/');
  return MaterialPageRoute(
    settings: RouteSettings(name: link.path),
    builder: (ctx) => _page(ctx, link),
  );
}

List<Route<dynamic>> onGenerateInitialRoutes(String initial) {
  final link = parseLink(initial);
  if (link.page.isEmpty) {
    return [onGenerateRoute(const RouteSettings(name: '/'))];
  }
  return [
    MaterialPageRoute(
      settings: const RouteSettings(name: '/home'),
      builder: (_) => Shell(key: shellKey),
    ),
    onGenerateRoute(RouteSettings(name: link.path)),
  ];
}
