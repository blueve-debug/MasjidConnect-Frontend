import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/donation_model.dart';
import '../models/masjid_model.dart';
import '../providers/admin_provider.dart';
import '../providers/home_provider.dart';
import '../providers/masjid_provider.dart';
import '../services/share.dart';
import '../theme.dart';
import '../widgets.dart';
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
  String _fridayMonth = '2026-12';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadAdmin();
    });
  }

  static const _util = [
    ['Maintenance', 120000, Color(0xFF0B6B3A)],
    ['Utilities (Electricity, Water)', 46000, Color(0xFF1E88E5)],
    ['Staff Salary', 40000, Color(0xFFF9A825)],
    ['Programs & Events', 20000, Color(0xFF8E24AA)],
    ['Others', 10000, Color(0xFFEF5350)],
  ];

  int get _total {
    final ap = context.read<AdminProvider>();
    final finTotal = ap.financeSummary['total'];
    if (finTotal is num) return finTotal.toInt();
    return ap.donations.fold<int>(0, (s, d) => s + d.amount);
  }

  int get _subs {
    final f = context.read<AdminProvider>().dashboard['followers'];
    return f is num ? f.toInt() : 0;
  }

  List<DonationRecordModel> get _recent =>
      context.read<AdminProvider>().donations;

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
              onPressed: () async {
                if (t.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                final ap = context.read<AdminProvider>();
                final ok = await ap.publishAnnouncement(
                  title: t.text.trim(),
                  body: b.text.trim(),
                  important: imp,
                );
                if (!mounted) return;
                toast(
                  context,
                  ok
                      ? 'Announcement published'
                      : (ap.error ?? 'Failed to publish'),
                );
              },
              child: const Text('Send'),
            ),
          ],
        ),
      ),
    );
  }

  void _updateJumma() {
    final mp = context.read<MasjidProvider>();
    final ap = context.read<AdminProvider>();
    final j = mp.jummaUpdates.isNotEmpty
        ? mp.jummaUpdates.first
        : JummaUpdateModel(
            id: 'j1',
            masjidId: ap.activeMasjid?.id ?? '1',
            khutbah: '1:00 PM',
            jamaat: '1:30 PM',
            topic: 'Rights of Neighbours',
            speaker: 'Imam Sahab',
          );
    var khutbah = j.khutbah, jamaat = j.jamaat;
    var topic = j.topic, speaker = j.speaker;
    Widget field(String label, String value, ValueChanged<String> set) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextFormField(
            initialValue: value,
            onChanged: set,
            decoration: InputDecoration(labelText: label),
          ),
        );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Jumma Update'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              field('Khutbah time', khutbah, (v) => khutbah = v),
              field('Jamaat time', jamaat, (v) => jamaat = v),
              field('Bayan topic', topic, (v) => topic = v),
              field('Speaker', speaker, (v) => speaker = v),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              j
                ..khutbah = khutbah.trim()
                ..jamaat = jamaat.trim()
                ..topic = topic.trim()
                ..speaker = speaker.trim();
              Navigator.pop(ctx);
              await ap.addJummaUpdate(
                khutbah: j.khutbah,
                jamaat: j.jamaat,
                topic: j.topic,
                speaker: j.speaker,
              );
              if (!mounted) return;
              shareJumma(context, j);
            },
            child: const Text('Save & Share'),
          ),
        ],
      ),
    );
  }

  void _updateTimings() {
    final prayers = context.read<HomeProvider>().prayerTimes;
    final ap = context.read<AdminProvider>();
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
                      await ap.updatePrayerTimes(
                        fajr: prayers[0].raw24h,
                        zuhr: prayers[1].raw24h,
                        asr: prayers[2].raw24h,
                        maghrib: prayers[3].raw24h,
                        isha: prayers[4].raw24h,
                      );
                      if (!mounted) return;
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
                onPressed: () {
                  final ap = context.read<AdminProvider>();
                  final mp = context.read<MasjidProvider>();
                  final hp = context.read<HomeProvider>();
                  final m =
                      ap.activeMasjid ??
                      hp.primaryMasjid ??
                      (mp.masjids.isNotEmpty
                          ? mp.masjids.first
                          : MasjidModel(
                              id: '0',
                              name: 'Masjid',
                              area: '',
                              city: '',
                              about: '',
                            ));
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MasjidProfilePage(masjid: m),
                    ),
                  );
                },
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
          if (_tab == 0 || _tab == 1 || _tab == 6) _fridayReport(),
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
        for (final p in context.watch<HomeProvider>().prayerTimes)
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
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFE7F3EC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFCDE3D6)),
        ),
        child: Row(
          children: [
            const Icon(Icons.mosque, color: kGreen, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Friday (Jumu\'ah) Chanda — This Month',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    _hide ? '₹ ••••••' : inr(_fridayMonthTotal),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: kDark,
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: _recordFridayChanda,
              icon: const Icon(Icons.add_circle_outline, size: 17),
              label: const Text('Record'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
    ],
  );

  int get _fridayMonthTotal => context
      .read<AdminProvider>()
      .fridayReport
      .fold(0, (s, f) => s + f.amount);

  List<String> get _fridayMonths => const ['2026-12', '2026-11', '2026-10'];

  void _recordFridayChanda() {
    final dateCtrl = TextEditingController(text: '01 Jan (1st Friday)');
    final amtCtrl = TextEditingController();
    final countCtrl = TextEditingController(text: '120');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Record Friday Chanda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dateCtrl,
              decoration: const InputDecoration(labelText: 'Friday Label / Date'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: amtCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: countCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Contributors'),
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
            onPressed: () async {
              final amt = int.tryParse(amtCtrl.text.trim()) ?? 0;
              if (amt <= 0) return;
              Navigator.pop(ctx);
              final ap = context.read<AdminProvider>();
              final ok = await ap.recordOfflineDonation(
                method: 'CASH',
                amount: amt,
                category: 'JUMMA_CHANDA',
                donorName: 'Friday Chanda Box',
              );
              if (!mounted) return;
              toast(
                context,
                ok
                    ? 'Friday Chanda ${inr(amt)} recorded'
                    : (ap.error ?? 'Failed to record'),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _sendFridayNotification() {
    final mp = context.read<MasjidProvider>();
    final ap = context.read<AdminProvider>();
    final j = mp.jummaUpdates.isNotEmpty
        ? mp.jummaUpdates.first
        : JummaUpdateModel(
            id: 'j1',
            masjidId: ap.activeMasjid?.id ?? '1',
            khutbah: '1:00 PM',
            jamaat: '1:30 PM',
            topic: 'Friday Prayer',
            speaker: 'Imam Sahab',
          );
    final khutbahCtrl = TextEditingController(text: j.khutbah);
    final jamaatCtrl = TextEditingController(text: j.jamaat);
    final msgCtrl = TextEditingController(
      text:
          'Jumu\'ah Mubarak! Join us for Friday prayer & support the Masjid Friday Chanda.',
    );
    bool shareWa = true;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Send Friday Notification'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: khutbahCtrl,
                  decoration: const InputDecoration(labelText: 'Khutbah Time'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: jamaatCtrl,
                  decoration: const InputDecoration(labelText: 'Jamaat Time'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: msgCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Message'),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: shareWa,
                  onChanged: (v) => setS(() => shareWa = v ?? true),
                  title: const Text('Also open Share Sheet'),
                ),
              ],
            ),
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
              onPressed: () async {
                final a = AnnouncementModel(
                  id: 'a_${DateTime.now().millisecondsSinceEpoch}',
                  masjidId: ap.activeMasjid?.id ?? '1',
                  title: 'Jumu\'ah Reminder (${jamaatCtrl.text.trim()})',
                  body:
                      'Khutbah: ${khutbahCtrl.text.trim()} • Jamaat: ${jamaatCtrl.text.trim()}\n${msgCtrl.text.trim()}',
                  date: 'Just now',
                  important: true,
                );
                Navigator.pop(ctx);
                await ap.publishAnnouncement(
                  title: a.title,
                  body: a.body,
                  important: true,
                  whatsapp: shareWa,
                );
                if (!mounted) return;
                toast(context, 'Friday notification sent');
                if (shareWa) shareAnnouncement(context, a);
              },
              child: const Text('Send'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fridayReport() {
    final rows = context.watch<AdminProvider>().fridayReport;
    final maxAmt = rows.fold<int>(
      1,
      (m, f) => f.amount > m ? f.amount : m,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: SectionTitle(
                  Icons.calendar_month,
                  'Month-wise Friday Report',
                ),
              ),
              DropdownButton<String>(
                value: _fridayMonth,
                underline: const SizedBox.shrink(),
                style: const TextStyle(
                  color: kGreen,
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
                items: _fridayMonths
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _fridayMonth = v);
                    final ap = context.read<AdminProvider>();
                    if (ap.activeMasjid != null) {
                      ap.loadFridayReport(ap.activeMasjid!.id, month: v);
                    }
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F6F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${rows.length} Fridays • ${rows.fold(0, (s, f) => s + f.count)} contributors',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _hide ? '₹ ••••••' : inr(_fridayMonthTotal),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: kGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          for (final f in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        f.date,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      Text(
                        _hide ? '••••' : inr(f.amount),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: f.amount / maxAmt,
                      minHeight: 7,
                      backgroundColor: const Color(0xFFE5EDE8),
                      valueColor: const AlwaysStoppedAnimation(kGreen),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${f.count} contributors • Jumu\'ah Chanda Box + UPI',
                    style: const TextStyle(fontSize: 10.5, color: Colors.black54),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _recordFridayChanda,
                  icon: const Icon(Icons.add, size: 17),
                  label: const Text('Add Friday Chanda'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _sendFridayNotification,
                  icon: const Icon(Icons.notifications_active, size: 17),
                  label: const Text('Friday Alert'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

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
            IconButton(
              tooltip: 'Send Friday Notification',
              onPressed: _sendFridayNotification,
              icon: const Icon(Icons.mosque, color: kGreen),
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
        for (final a in context.watch<AdminProvider>().announcements)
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
                  icon: const Icon(Icons.share, size: 20),
                  onPressed: () => shareAnnouncement(context, a),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () {
                    setState(() =>
                        context.read<AdminProvider>().announcements.remove(a));
                  },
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
              onPressed: () =>
                  toast(context, 'Subscribers synced from MasjidConnect'),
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
        _q(
          Icons.link,
          'Share Donation Link',
          () {
            final ap = context.read<AdminProvider>();
            final mp = context.read<MasjidProvider>();
            final m =
                ap.activeMasjid ??
                (mp.masjids.isNotEmpty
                    ? mp.masjids.first
                    : MasjidModel(
                        id: '0',
                        name: 'Masjid',
                        area: '',
                        city: '',
                        about: '',
                      ));
            shareDonation(context, m);
          },
        ),
        _q(Icons.mosque, 'Update Jumma & Share', _updateJumma),
        _q(
          Icons.share,
          'WhatsApp Connect',
          () => Navigator.of(context).pushNamed('/connect'),
        ),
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
