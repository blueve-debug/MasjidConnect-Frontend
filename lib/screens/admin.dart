import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'package:flutter/services.dart';
import 'extras.dart';
import 'masjid_profile.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _tab = 0;
  bool _hide = false;
  int _subs = 428;
  final List<DonationRecord> _recent = List.of(recentDonations);

  static const _util = [
    ['Maintenance', 120000, Color(0xFF0B6B3A)],
    ['Utilities (Electricity, Water)', 46000, Color(0xFF1E88E5)],
    ['Staff Salary', 40000, Color(0xFFF9A825)],
    ['Programs & Events', 20000, Color(0xFF8E24AA)],
    ['Others', 10000, Color(0xFFEF5350)],
  ];

  int get _total => 1248500 + _recent.length * 0;

  void _addAnnouncement() {
    final t = TextEditingController();
    final b = TextEditingController();
    bool imp = false;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('New Announcement'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: t,
                decoration: const InputDecoration(hintText: 'Title'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: b,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Message'),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: imp,
                onChanged: (v) => setS(() => imp = v!),
                title: const Text('Mark as Important'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: kGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (t.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                setState(
                  () => announcements.insert(
                    0,
                    Announcement(
                      t.text.trim(),
                      b.text.trim(),
                      'Just now',
                      important: imp,
                    ),
                  ),
                );
                toast(context, 'Sent to 1,248 subscribers');
              },
              child: const Text('Send'),
            ),
          ],
        ),
      ),
    );
  }

  void _updateTimings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Update Namaz Timings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              for (int i = 0; i < prayers.length; i++)
                ListTile(
                  leading: Icon(prayers[i].icon, color: kGreen),
                  title: Text(prayers[i].name),
                  trailing: Text(
                    prayers[i].time,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: ctx,
                      initialTime: TimeOfDay(
                        hour: prayers[i].h,
                        minute: prayers[i].m,
                      ),
                    );
                    if (t != null) {
                      prayers[i].h = t.hour;
                      prayers[i].m = t.minute;
                      setS(() {});
                      setState(() {});
                      toast(
                        context,
                        '${prayers[i].name} updated to ${prayers[i].time}',
                      );
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const tabs = [
      'Dashboard',
      'Funds & Donations',
      'Donors List',
      'Announcements',
      'Prayers & Timing',
      'Subscribers',
      'Reports',
      'Settings',
    ];
    const icons = [
      Icons.home_outlined,
      Icons.savings_outlined,
      Icons.groups_outlined,
      Icons.campaign_outlined,
      Icons.access_time,
      Icons.bookmark_border,
      Icons.bar_chart,
      Icons.settings_outlined,
    ];
    return Scaffold(
      appBar: const GreenHeader(
        title: 'Masjid Portal',
        subtitle: 'Masjid Management Dashboard',
        back: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Row(
            children: [
              const MosqueAvatar(size: 62),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Jama Masjid, Santoshi Vihar',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.verified, color: kGreen, size: 16),
                      ],
                    ),
                    Text(
                      'Santoshi Vihar, Ghaziabad',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MasjidProfilePage(masjid: masjids.first),
                  ),
                ),
                icon: const Icon(Icons.open_in_new, size: 14),
                label: const Text(
                  'Public\nProfile',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FilterChips(
            tabs,
            _tab,
            (i) => setState(() => _tab = i),
            icons: icons,
          ),
          const SizedBox(height: 12),
          if (_tab == 0 || _tab == 1) _funds(),
          if (_tab == 0 || _tab == 2) _donors(),
          if (_tab == 0 || _tab == 3) _announce(),
          if (_tab == 0 || _tab == 5) _subscribers(),
          if (_tab == 4) _timings(),
          if (_tab == 6) _utilization(),
          if (_tab == 7) _quick(),
          if (_tab == 0 || _tab == 1) _utilization(),
          if (_tab == 0) _quick(),
        ],
      ),
    );
  }

  Widget _timings() => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(Icons.access_time, 'Prayers & Timing'),
        for (final p in prayers)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(p.icon, color: kGreen),
            title: Text(
              p.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: Text(
              p.time,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        PrimaryButton(
          'Update Namaz Timings',
          height: 44,
          onTap: _updateTimings,
        ),
      ],
    ),
  );

  Widget _funds() => Column(
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kDark, kGreen]),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Colors.white24,
              child: Icon(Icons.savings, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Funds Received',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Text(
                    _hide ? '₹ ••••••' : inr(_total),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'This Month: ₹2,36,000   ↑ +18%',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                _hide ? Icons.visibility_off : Icons.visibility,
                color: Colors.white,
              ),
              onPressed: () => setState(() => _hide = !_hide),
            ),
          ],
        ),
      ),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.1,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        children: [
          _fund(Icons.volunteer_activism, 'Chanda', 720000),
          _fund(Icons.nights_stay, 'Zakat', 210000),
          _fund(Icons.favorite, 'Sadaqah', 105500),
          _fund(Icons.event_repeat, 'Monthly Support', 213000),
        ],
      ),
      const SizedBox(height: 12),
    ],
  );

  Widget _fund(IconData i, String t, int v) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(i, color: kGreen, size: 28),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t, style: const TextStyle(fontSize: 12)),
              Text(
                _hide ? '••••' : inr(v),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _donors() => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          Icons.groups,
          'Recent Donations',
          action: 'View All',
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DonorsPage()),
          ),
        ),
        for (final d in _recent)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: PersonAvatar(d.name),
            title: Row(
              children: [
                Flexible(
                  child: Text(
                    d.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 6),
                Pill(d.type),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  inr(d.amount),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(d.when, style: const TextStyle(fontSize: 10)),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _announce() => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: SectionTitle(
                Icons.campaign,
                'Announcements & Notifications',
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: kGreen,
                foregroundColor: Colors.white,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: _addAnnouncement,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add'),
            ),
          ],
        ),
        for (final a in announcements)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: a.important ? const Color(0xFFFDECEC) : kBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  a.important ? Icons.push_pin : Icons.event,
                  color: a.important ? kRed : kGreen,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.title,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(a.body, style: const TextStyle(fontSize: 12)),
                      Text(
                        '${a.date} • Sent to 1,248 Subscribers',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () => setState(() => announcements.remove(a)),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _subscribers() => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(Icons.groups, 'Monthly Support Subscribers'),
        Row(
          children: [
            Text(
              '$_subs',
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Active Subscribers\n↑ +12% vs. last month',
                style: TextStyle(fontSize: 12),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _subs++),
              icon: const Icon(Icons.person_add, color: kGreen),
            ),
          ],
        ),
        PrimaryButton(
          'View Subscribers  ›',
          outlined: true,
          height: 44,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SubscribersPage()),
          ),
        ),
      ],
    ),
  );

  Widget _utilization() {
    final total = _util.fold<int>(0, (a, b) => a + (b[1] as int));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(Icons.pie_chart, 'Funds Utilization (This Month)'),
          Row(
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CustomPaint(
                  painter: _Donut(
                    [for (final u in _util) (u[1] as int).toDouble()],
                    [for (final u in _util) u[2] as Color],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          inr(total),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const Text(
                          'Total Spent',
                          style: TextStyle(fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  children: [
                    for (final u in _util)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: u[2] as Color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                u[0] as String,
                                style: const TextStyle(fontSize: 10.5),
                              ),
                            ),
                            Text(
                              '${inr(u[1] as int)} (${((u[1] as int) * 100 / total).round()}%)',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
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
        ],
      ),
    );
  }

  Widget _quick() => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(Icons.bolt, 'Quick Actions'),
        _q(Icons.campaign, 'Create Announcement', _addAnnouncement),
        _q(Icons.access_time, 'Update Namaz Timings', _updateTimings),
        _q(
          Icons.notifications_none,
          'Send Notification',
          () => toast(context, 'Notification sent to all subscribers'),
        ),
        _q(Icons.link, 'Share Donation Link', () {
          Clipboard.setData(
            const ClipboardData(
              text:
                  'https://masjidconnect.app/donate/jama-masjid-santoshi-vihar',
            ),
          );
          toast(context, 'Donation link copied');
        }),
      ],
    ),
  );

  Widget _q(IconData i, String t, VoidCallback onTap) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      border: Border.all(color: Colors.grey.shade300),
      borderRadius: BorderRadius.circular(12),
    ),
    child: ListTile(
      dense: true,
      leading: Icon(i, color: kGreen),
      title: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class _Donut extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  _Donut(this.values, this.colors);
  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (a, b) => a + b);
    final rect = Rect.fromLTWH(10, 10, size.width - 20, size.height - 20);
    double start = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      canvas.drawArc(
        rect,
        start,
        sweep - 0.03,
        false,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}
