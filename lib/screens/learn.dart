import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/learning_model.dart';
import '../providers/learning_provider.dart';
import '../theme.dart';
import '../widgets.dart';
import 'extras.dart';

const _kBrandGreen = Color(0xFF0E6B3A);
const _kBrandDark = Color(0xFF084B28);
const _kSoftMint = Color(0xFFE7F3EC);
const _kImgQuranBanner =
    'https://images.unsplash.com/photo-1609599006353-e629aaabfeae?auto=format&fit=crop&w=1000&q=80';
const _kImgClassThumb =
    'https://images.unsplash.com/photo-1585036156171-384164a8c675?auto=format&fit=crop&w=400&q=80';

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  int _t = 0;
  bool _enrolled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LearningProvider>().loadAll();
    });
  }

  void _push(Widget w) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final tabs = [
      ('Quran', Icons.menu_book),
      ('Courses', Icons.layers),
      ('Kids Zone', Icons.child_care),
      ('Duas', Icons.back_hand),
      ('Library', Icons.local_library),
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
                padding: const EdgeInsets.fromLTRB(6, 8, 14, 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Icon(Icons.mosque, color: Colors.white, size: 32),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Learning',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Online Islamic Education',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final sel = _t == i;
                  return GestureDetector(
                    onTap: () => setState(() => _t = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: sel ? _kBrandGreen : const Color(0xFFF1F3F2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            tabs[i].$2,
                            size: 16,
                            color: sel ? Colors.white : const Color(0xFF333A36),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tabs[i].$1,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: sel
                                  ? Colors.white
                                  : const Color(0xFF333A36),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.network(
                          _kImgQuranBanner,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              _kBrandDark.withValues(alpha: 0.94),
                              _kBrandGreen.withValues(alpha: 0.72),
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Learn Quran Online',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Read • Learn • Understand • Practice',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: _kBrandGreen,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              onPressed: () => _push(const ParaListPage()),
                              child: const Text(
                                'Start Learning →',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_t == 0) ...[
                  const SectionTitle(Icons.menu_book, 'Learn Quran'),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE0EAE4)),
                    ),
                    child: IconGrid([
                      IconTile(
                        Icons.menu_book,
                        'Read Quran\n(Uthmani)',
                        onTap: () => _push(const ParaListPage()),
                      ),
                      IconTile(
                        Icons.auto_stories,
                        'Para by Para\n(30 Paras)',
                        onTap: () => _push(const ParaListPage()),
                      ),
                      IconTile(
                        Icons.record_voice_over,
                        'Tajweed\nLearning',
                        onTap: () =>
                            toast(context, 'Tajweed course opening soon'),
                      ),
                      IconTile(
                        Icons.psychology,
                        'Memorization\n(Hifz)',
                        onTap: () =>
                            toast(context, 'Hifz program opening soon'),
                      ),
                    ]),
                  ),
                ],
                if (_t == 1)
                  _dynamicContentList(
                    context,
                    context.watch<LearningProvider>().contents.where(
                      (c) =>
                          c.type == 'COURSE' ||
                          c.type == 'QURAN' ||
                          c.type == 'VIDEO' ||
                          c.type == 'BAYAN',
                    ).toList(),
                    Icons.school,
                    emptyLabel: 'No courses available yet',
                  ),
                if (_t == 2)
                  _dynamicContentList(
                    context,
                    context.watch<LearningProvider>().contents.where(
                      (c) =>
                          c.type == 'KIDS' ||
                          c.type == 'HISTORY' ||
                          c.type == 'VIDEO',
                    ).toList(),
                    Icons.child_care,
                    emptyLabel: 'Kids & history content coming soon',
                  ),
                if (_t == 3)
                  _list(
                    [
                      'Morning Duas',
                      'Evening Duas',
                      'Before Eating',
                      'Travel Dua',
                      'Before Sleeping',
                    ],
                    Icons.back_hand,
                    onItem: (i) => _push(DuaPage(initial: i)),
                  ),
                if (_t == 4)
                  _dynamicContentList(
                    context,
                    context.watch<LearningProvider>().contents.where(
                      (c) =>
                          c.type == 'BOOK' ||
                          c.type == 'ARTICLE' ||
                          c.type == 'HISTORY',
                    ).toList(),
                    Icons.local_library,
                    emptyLabel: 'No library items yet',
                  ),
                const SizedBox(height: 16),
                const SectionTitle(Icons.videocam, 'Live & Online Classes'),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE0EAE4)),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          _kImgClassThumb,
                          width: 78,
                          height: 78,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 78,
                            height: 78,
                            color: _kSoftMint,
                            child: const Icon(
                              Icons.headphones,
                              color: _kBrandGreen,
                              size: 34,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Online Quran Class',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const Text(
                              'For Kids, Adults & Beginners',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF606E66),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Wrap(
                              spacing: 6,
                              children: [
                                Pill('Live Classes', color: kRed),
                                Pill('1-on-1 / Batch'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 34,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _enrolled
                                      ? Colors.grey.shade600
                                      : _kBrandGreen,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                onPressed: () {
                                  setState(() => _enrolled = !_enrolled);
                                  toast(
                                    context,
                                    _enrolled
                                        ? 'Enrolled successfully'
                                        : 'Enrollment cancelled',
                                  );
                                },
                                child: Text(
                                  _enrolled ? 'Enrolled ✓' : 'Enroll Now',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SectionTitle(Icons.school, 'Other Islamic Learning'),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE0EAE4)),
                  ),
                  child: IconGrid([
                    IconTile(
                      Icons.mosque,
                      'Islamic Basics',
                      sub: '(Aqeeda, Salah)',
                      onTap: () => setState(() => _t = 1),
                    ),
                    IconTile(
                      Icons.auto_stories,
                      'Seerah',
                      sub: '(Life of Prophet ﷺ)',
                      onTap: () => setState(() => _t = 1),
                    ),
                    IconTile(
                      Icons.book,
                      'Hadith',
                      sub: '(Selected)',
                      onTap: () => setState(() => _t = 1),
                    ),
                    IconTile(
                      Icons.balance,
                      'Fiqh',
                      sub: '(Daily Guidance)',
                      onTap: () => setState(() => _t = 1),
                    ),
                  ], ratio: 0.85),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _kSoftMint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFCDE3D6)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.groups, color: _kBrandGreen, size: 26),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Learn from Qualified Ustaz & Ustazah. Attend live classes, track progress and get certificates.',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Color(0xFF1E2923),
                          ),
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

  Widget _dynamicContentList(
    BuildContext context,
    List<ContentModel> items,
    IconData icon, {
    required String emptyLabel,
  }) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE0EAE4)),
        ),
        child: Center(child: Text(emptyLabel)),
      );
    }
    return Column(
      children: [
        for (final c in items)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE0EAE4)),
            ),
            child: ListTile(
              leading: Icon(icon, color: _kBrandGreen),
              title: Text(
                c.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: c.summary.isNotEmpty
                  ? Text(
                      c.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    )
                  : null,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openContent(context, c),
            ),
          ),
      ],
    );
  }

  Future<void> _openContent(BuildContext context, ContentModel c) async {
    final lp = context.read<LearningProvider>();
    ContentModel detail = c;
    try {
      detail = await lp.fetchContentDetail(c.id);
    } catch (_) {}
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              detail.title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            if (detail.summary.isNotEmpty)
              Text(
                detail.summary,
                style: const TextStyle(color: Colors.black54),
              ),
            if (detail.body != null && detail.body!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(detail.body!, style: const TextStyle(height: 1.5)),
            ],
            if (detail.lessons.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Lessons',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              for (final l in detail.lessons)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    l.completed ? Icons.check_circle : Icons.play_circle,
                    color: _kBrandGreen,
                  ),
                  title: Text(l.title),
                  trailing: TextButton(
                    onPressed: () async {
                      final ok = await lp.completeLesson(l.id);
                      if (!ctx.mounted) return;
                      if (ok) toast(context, '${l.title} marked complete');
                    },
                    child: const Text('Complete'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _list(
    List<String> items,
    IconData icon, {
    void Function(int)? onItem,
  }) => Column(
    children: [
      for (int i = 0; i < items.length; i++)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE0EAE4)),
          ),
          child: ListTile(
            leading: Icon(icon, color: _kBrandGreen),
            title: Text(
              items[i],
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onItem != null
                ? onItem(i)
                : toast(context, '${items[i]} opening soon'),
          ),
        ),
    ],
  );
}

class ParaListPage extends StatefulWidget {
  const ParaListPage({super.key});

  @override
  State<ParaListPage> createState() => _ParaListPageState();
}

class _ParaListPageState extends State<ParaListPage> {
  static const _names = [
    'Alif-Lām-Mīm',
    'Sayaqūl',
    'Tilkar-Rusul',
    'Lan Tanālū',
    'Wal-Muhsanāt',
    'Lā Yuhibbullāh',
    'Wa Idhā Samiʿū',
    'Wa Law Annanā',
    'Qālal-Malaʾ',
    'Waʿlamū',
    'Yaʿtadhirūn',
    'Wa Mā Min Dābbah',
    'Wa Mā Ubarriʾu',
    'Rubamā',
    'Subḥānalladhī',
    'Qāl Alam',
    'Iqtaraba',
    'Qad Aflaḥ',
    'Wa Qālal-Ladhīn',
    'Amman Khalaq',
    'Utlu Mā Ūḥiya',
    'Wa Man Yaqnut',
    'Wa Mā Lī',
    'Fa Man Aẓlam',
    'Ilayhi Yuraddu',
    'Ḥā Mīm',
    'Qāla Fa Mā Khaṭbukum',
    'Qad Samiʿallāh',
    'Tabārakalladhī',
    'ʿAmma',
  ];
  final Set<int> _done = {0};
  final int _partial = 40;

  @override
  Widget build(BuildContext context) {
    final progress =
        (_done.length + (_done.contains(0) ? 0 : _partial / 100)) / 30;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: const GreenHeader(title: 'Quran – Para by Para', back: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0EAE4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_done.length} / 30 Paras completed',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  ProgressLine(progress),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
              itemCount: 30,
              itemBuilder: (_, i) {
                final done = _done.contains(i);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE0EAE4)),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: done ? _kBrandGreen : _kSoftMint,
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: done ? Colors.white : _kBrandGreen,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(
                      'Para ${i + 1} (${_names[i]})',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      done
                          ? 'Completed'
                          : (i == 0 ? '$_partial% Complete' : 'Tap to read'),
                    ),
                    trailing: Icon(
                      done ? Icons.check_circle : Icons.play_circle_outline,
                      color: _kBrandGreen,
                    ),
                    onTap: () async {
                      final r = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ParaReaderPage(
                            index: i,
                            name: _names[i],
                            done: done,
                          ),
                        ),
                      );
                      if (r != null)
                        setState(() => r ? _done.add(i) : _done.remove(i));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
