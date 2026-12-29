import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data.dart';
import '../models/donation_model.dart';
import '../models/masjid_model.dart';
import '../providers/auth_provider.dart';
import '../providers/donation_provider.dart';
import '../providers/home_provider.dart';
import '../providers/masjid_provider.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';
import 'masjid_profile.dart';

const Color _kBrandGreen = Color(0xFF0E6B3A);
const Color _kBrandDark = Color(0xFF084B28);
const Color _kAccentGold = Color(0xFFD4AF37);
const Color _kSoftMint = Color(0xFFE7F3EC);
const Color _kBorderMint = Color(0xFFDFE9E3);
const Color _kSurfaceBg = Color(0xFFF3F6F4);

Widget _polishedCard({
  required Widget child,
  EdgeInsetsGeometry? padding,
  Color? color,
  Border? border,
}) {
  return Container(
    padding: padding ?? const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color ?? Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: border ?? Border.all(color: _kBorderMint),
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

InputDecoration _polishedInput(
  String hint, {
  IconData? icon,
  String? counterText,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF819088), fontSize: 13.5),
    prefixIcon: icon == null ? null : Icon(icon, color: _kBrandGreen, size: 20),
    counterText: counterText,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
      borderSide: const BorderSide(color: _kBrandGreen, width: 1.5),
    ),
  );
}

// ───────────── Prayer Timings ─────────────
class PrayerTimingsPage extends StatelessWidget {
  const PrayerTimingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    final prayers = home.prayerTimes;
    final next = home.nextPrayerIndex();
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(
        title: 'Prayer Timings',
        subtitle: 'Azaan & Salah schedule',
        back: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        children: [
          _polishedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(Icons.access_time, "Today's Prayer Timings"),
                PrayerRow(selected: next),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < prayers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _polishedCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                color: i == next ? const Color(0xFFEAF5EF) : Colors.white,
                border: Border.all(
                  color: i == next
                      ? _kBrandGreen.withValues(alpha: 0.45)
                      : _kBorderMint,
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: i == next
                          ? const LinearGradient(
                              colors: [_kBrandGreen, _kBrandDark],
                            )
                          : null,
                      color: i == next ? null : _kSoftMint,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      prayers[i].icon,
                      color: i == next ? Colors.white : _kBrandGreen,
                    ),
                  ),
                  title: Text(
                    prayers[i].name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF15201A),
                    ),
                  ),
                  subtitle: i == next
                      ? const Text(
                          'Next prayer',
                          style: TextStyle(
                            color: _kBrandGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        )
                      : null,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: i == next ? _kBrandGreen : const Color(0xFFF3F7F5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      prayers[i].time,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: i == next
                            ? Colors.white
                            : const Color(0xFF15201A),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          _polishedCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _kSoftMint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.groups, color: _kBrandGreen),
              ),
              title: const Text(
                'Jumma',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: const Text('Khutba 1:00 PM • Jamaat 1:30 PM'),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _kSoftMint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFC5DFD0)),
            ),
            child: const Row(
              children: [
                Icon(Icons.notifications_none, color: _kBrandGreen, size: 19),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Isha timing will be 7:15 PM from 25 Nov (Winter Timing).',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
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

// ───────────── Subscribers ─────────────
class SubscribersPage extends StatefulWidget {
  const SubscribersPage({super.key});
  @override
  State<SubscribersPage> createState() => _SubscribersPageState();
}

class _SubscribersPageState extends State<SubscribersPage> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final list = subscribers
        .where((s) => s.name.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    final total = list.fold<int>(0, (a, b) => a + b.amount);
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(
        title: 'Monthly Subscribers',
        subtitle: 'AutoPay supporters',
        back: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: _polishedInput(
                'Search subscriber',
                icon: Icons.search,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _polishedCard(
              color: _kSoftMint,
              border: Border.all(color: const Color(0xFFC5DFD0)),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.event_repeat,
                      color: _kBrandGreen,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${list.length} subscribers',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                  Text(
                    '${inr(total)} / month',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: _kBrandGreen,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No subscriber found'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                    children: [
                      for (final s in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: _polishedCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: PersonAvatar(s.name, size: 44),
                              title: Text(
                                s.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              subtitle: Text(
                                'Since ${s.since}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Text(
                                '${inr(s.amount)}/mo',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: _kBrandGreen,
                                ),
                              ),
                            ),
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

// ───────────── All Donors ─────────────
class DonorsPage extends StatefulWidget {
  const DonorsPage({super.key});
  @override
  State<DonorsPage> createState() => _DonorsPageState();
}

class _DonorsPageState extends State<DonorsPage> {
  int _f = 0;
  static const _types = [
    'All',
    'Chanda',
    'Zakat',
    'Sadaqah',
    'Monthly Support',
  ];
  @override
  Widget build(BuildContext context) {
    final list = allDonations
        .where((d) => _f == 0 || d.type == _types[_f])
        .toList();
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(
        title: 'Donors List',
        subtitle: 'All donations received',
        back: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          FilterChips(_types, _f, (i) => setState(() => _f = i)),
          const SizedBox(height: 8),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No donations'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                    children: [
                      for (final d in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: _polishedCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: PersonAvatar(d.name, size: 44),
                              title: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      d.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Pill(d.type),
                                ],
                              ),
                              subtitle: Text(
                                d.when,
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Text(
                                inr(d.amount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: _kBrandGreen,
                                ),
                              ),
                            ),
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

// ───────────── My Donations & Receipts ─────────────
class MyDonationsPage extends StatelessWidget {
  const MyDonationsPage({super.key});
  void _receipt(BuildContext c, DonationRecordModel d, int i) {
    showDialog(
      context: c,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.receipt_long, color: _kBrandGreen),
            SizedBox(width: 8),
            Text('Donation Receipt'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Receipt No: MC-2026-${1000 + i}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('Masjid: ${d.name}'),
            Text('Type: ${d.type}'),
            Text('Date: ${d.when}'),
            const SizedBox(height: 8),
            Text(
              'Amount: ${inr(d.amount)}',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: _kBrandGreen,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _kBrandGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              toast(c, 'Receipt saved');
            },
            child: const Text('Download'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dp = context.watch<DonationProvider>();
    final myDonations = dp.myDonations;
    final total = myDonations.fold<int>(0, (a, b) => a + b.amount);
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(
        title: 'My Donations',
        subtitle: 'History and receipts',
        back: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        children: [
          _polishedCard(
            color: _kSoftMint,
            border: Border.all(color: const Color(0xFFC5DFD0)),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.favorite,
                    color: _kBrandGreen,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Total Donated',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
                Text(
                  inr(total),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: _kBrandGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (myDonations.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text('No donations yet')),
            ),
          for (int i = 0; i < myDonations.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _polishedCard(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _receipt(context, myDonations[i], i),
                  child: Row(
                    children: [
                      const MosqueAvatar(size: 46),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              myDonations[i].name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${myDonations[i].type} • ${myDonations[i].when}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        inr(myDonations[i].amount),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: _kBrandGreen,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.download, color: _kBrandGreen),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────────── Payment Methods ─────────────
class PaymentMethodsPage extends StatefulWidget {
  const PaymentMethodsPage({super.key});
  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  final List<String> _upi = ['shahrukh@upi'];
  int _def = 0;

  void _add() {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add UPI ID'),
        content: TextField(
          controller: c,
          decoration: _polishedInput('name@bank'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _kBrandGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final v = c.text.trim();
              if (!RegExp(r'^[\w.\-]{2,}@[a-zA-Z]{2,}$').hasMatch(v)) {
                toast(context, 'Enter a valid UPI ID');
                return;
              }
              Navigator.pop(ctx);
              setState(() => _upi.add(v));
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(
        title: 'Payment Methods',
        subtitle: 'Manage UPI and bank accounts',
        back: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        children: [
          const SectionTitle(Icons.account_balance_wallet, 'UPI IDs'),
          for (int i = 0; i < _upi.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _polishedCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _kSoftMint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet,
                      color: _kBrandGreen,
                    ),
                  ),
                  title: Text(
                    _upi[i],
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: i == _def
                      ? const Text(
                          'Default',
                          style: TextStyle(
                            color: _kBrandGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                          ),
                          onPressed: () => setState(() => _def = i),
                          child: const Text('Make default'),
                        ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: kRed),
                    onPressed: () => setState(() {
                      _upi.removeAt(i);
                      if (_def >= _upi.length) _def = 0;
                    }),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          PrimaryButton(
            'Add UPI ID',
            icon: Icons.add,
            outlined: true,
            onTap: _add,
          ),
        ],
      ),
    );
  }
}

// ───────────── My Masjids ─────────────
class MyMasjidsPage extends StatefulWidget {
  const MyMasjidsPage({super.key});
  @override
  State<MyMasjidsPage> createState() => _MyMasjidsPageState();
}

class _MyMasjidsPageState extends State<MyMasjidsPage> {
  int _t = 0;
  @override
  Widget build(BuildContext context) {
    final mp = context.watch<MasjidProvider>();
    final dp = context.watch<DonationProvider>();
    final list = mp.masjids.where((m) {
      if (_t == 0) return m.following;
      return dp.myDonations.any((d) => d.masjidId == m.id) ||
          dp.autoPays.any((a) => a.masjidId == m.id);
    }).toList();
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(
        title: 'My Masjids',
        subtitle: 'Following & supporting',
        back: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          FilterChips(
            const ['Following', 'Supporting'],
            _t,
            (i) => setState(() => _t = i),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No masjids here yet'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                    children: [
                      for (final m in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _polishedCard(
                            padding: const EdgeInsets.all(10),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MasjidProfilePage(masjid: m),
                                  ),
                                );
                                setState(() {});
                              },
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: m.imageUrl != null
                                        ? Image.network(
                                            m.imageUrl!,
                                            width: 64,
                                            height: 64,
                                            fit: BoxFit.cover,
                                          )
                                        : const MosqueAvatar(size: 64),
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
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            if (m.verified) ...[
                                              const SizedBox(width: 4),
                                              const Icon(
                                                Icons.verified,
                                                color: _kBrandGreen,
                                                size: 16,
                                              ),
                                            ],
                                          ],
                                        ),
                                        Text(
                                          m.location,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: _kBrandGreen,
                                  ),
                                ],
                              ),
                            ),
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

// ───────────── Settings ─────────────
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _on = [true, true, true, false];
  static const _items = [
    ['Prayer Time Reminders', 'Azaan alerts for every namaz'],
    ['Masjid Announcements', 'Updates from masjids you follow'],
    ['Class Reminders', 'Live Quran class alerts'],
    ['Donation Campaign Updates', 'Progress of campaigns you support'],
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(
        title: 'Settings',
        subtitle: 'Notifications & preferences',
        back: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        children: [
          const SectionTitle(Icons.notifications_none, 'Notifications'),
          for (int i = 0; i < _items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _polishedCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: _kBrandGreen,
                  thumbColor: WidgetStateProperty.all(Colors.white),
                  title: Text(
                    _items[i][0],
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    _items[i][1],
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: _on[i],
                  onChanged: (v) => setState(() => _on[i] = v),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────────── Help & Support ─────────────
class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});
  static const _faq = [
    [
      'How do I donate to my masjid?',
      'Open the Donate tab, choose a purpose and amount, then pay via UPI, bank transfer or QR.',
    ],
    [
      'What is Monthly Support (AutoPay)?',
      'A fixed amount is donated automatically every month. You can pause or cancel it any time from Profile > My AutoPay.',
    ],
    [
      'Where can I get my receipt?',
      'Go to Profile > My Donations and tap a donation to view or download the receipt.',
    ],
    [
      'How is a masjid verified?',
      'Our team checks committee details and bank account before a masjid gets the verified badge.',
    ],
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(
        title: 'Help & Support',
        subtitle: 'FAQs and contact',
        back: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        children: [
          const SectionTitle(Icons.help_outline, 'Frequently Asked Questions'),
          for (final f in _faq)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _polishedCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  iconColor: _kBrandGreen,
                  title: Text(
                    f[0],
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f[1],
                      style: const TextStyle(
                        color: Colors.black87,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          PrimaryButton(
            'Copy Support Email',
            icon: Icons.mail_outline,
            outlined: true,
            onTap: () {
              Clipboard.setData(
                const ClipboardData(text: 'support@masjidconnect.app'),
              );
              toast(context, 'support@masjidconnect.app copied');
            },
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            'Raise a Request',
            icon: Icons.support_agent,
            onTap: () {
              final c = TextEditingController();
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: const Text('Raise a Request'),
                  content: TextField(
                    controller: c,
                    maxLines: 4,
                    decoration: _polishedInput('Describe your issue...'),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kBrandGreen,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        if (c.text.trim().isEmpty) return;
                        Navigator.pop(ctx);
                        toast(
                          context,
                          'Request submitted. We will contact you soon.',
                        );
                      },
                      child: const Text('Submit'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ───────────── Gallery ─────────────
class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});
  @override
  Widget build(BuildContext context) {
    const imgs = [
      kMasjidImg1,
      kMasjidImg2,
      kMasjidImg3,
      kMasjidImg4,
      kImgQuran,
      kImgCommunity,
    ];
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(
        title: 'Gallery',
        subtitle: 'Masjid photos',
        back: true,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.05,
        ),
        itemCount: imgs.length,
        itemBuilder: (_, i) => ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                imgs[i],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: _kSoftMint,
                  child: const Icon(
                    Icons.mosque,
                    color: _kBrandGreen,
                    size: 36,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        _kBrandDark.withValues(alpha: 0.78),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Text(
                    'View ${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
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
}

// ───────────── Add / Verify Masjid ─────────────
class AddMasjidPage extends StatefulWidget {
  const AddMasjidPage({super.key});
  @override
  State<AddMasjidPage> createState() => _AddMasjidPageState();
}

class _AddMasjidPageState extends State<AddMasjidPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _area = TextEditingController();
  final _city = TextEditingController(text: 'Ghaziabad, Uttar Pradesh');
  final _about = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _area, _city, _about, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().length < 2) ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(
        title: 'Add / Verify Masjid',
        subtitle: 'Submit for verification',
        back: true,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
          children: [
            _polishedCard(
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    validator: _req,
                    decoration: _polishedInput(
                      'Masjid name',
                      icon: Icons.mosque,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _area,
                    validator: _req,
                    decoration: _polishedInput(
                      'Area / Colony',
                      icon: Icons.location_on_outlined,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _city,
                    validator: _req,
                    decoration: _polishedInput(
                      'City, State',
                      icon: Icons.location_city,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    validator: (v) =>
                        (v == null || !RegExp(r'^[6-9]\d{9}$').hasMatch(v))
                        ? 'Enter valid 10-digit mobile'
                        : null,
                    decoration: _polishedInput(
                      'Committee contact number',
                      icon: Icons.phone_outlined,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _about,
                    maxLines: 3,
                    decoration: _polishedInput('About the masjid (optional)'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              'Submit for Verification',
              icon: Icons.verified_user,
              onTap: () async {
                if (!_form.currentState!.validate()) return;
                final mp = context.read<MasjidProvider>();
                final ok = await mp.registerMasjid({
                  'name': _name.text.trim(),
                  'area': _area.text.trim(),
                  'city': _city.text.trim(),
                  'about': _about.text.trim().isEmpty
                      ? 'A community masjid on MasjidConnect.'
                      : _about.text.trim(),
                });
                if (!mounted) return;
                if (ok) {
                  toast(context, 'Submitted. Verification pending.');
                  Navigator.pop(context);
                } else {
                  toast(context, mp.error ?? 'Could not submit masjid');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────── Duas ─────────────
class DuaPage extends StatefulWidget {
  final int initial;
  const DuaPage({super.key, this.initial = 0});
  @override
  State<DuaPage> createState() => _DuaPageState();
}

class _DuaPageState extends State<DuaPage> {
  late int _i = widget.initial;
  @override
  Widget build(BuildContext context) {
    final d = duas[_i];
    return Scaffold(
      backgroundColor: _kSurfaceBg,
      appBar: const GreenHeader(title: 'Daily Duas', back: true),
      body: Column(
        children: [
          const SizedBox(height: 12),
          FilterChips(
            [for (final x in duas) x.title],
            _i,
            (i) => setState(() => _i = i),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
              children: [
                _polishedCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _kSoftMint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          d.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: _kBrandGreen,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FAF8),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _kBorderMint),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            d.arabic,
                            style: const TextStyle(
                              fontSize: 26,
                              height: 1.85,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF15201A),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        d.translit,
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 14,
                          color: _kBrandDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        d.meaning,
                        style: const TextStyle(
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        'Copy Dua',
                        icon: Icons.copy,
                        outlined: true,
                        height: 44,
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(
                              text: '${d.arabic}\n${d.translit}\n${d.meaning}',
                            ),
                          );
                          toast(context, 'Dua copied');
                        },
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

// ───────────── Para Reader ─────────────
class ParaReaderPage extends StatefulWidget {
  final int index;
  final String name;
  final bool done;
  const ParaReaderPage({
    super.key,
    required this.index,
    required this.name,
    required this.done,
  });
  @override
  State<ParaReaderPage> createState() => _ParaReaderPageState();
}

class _ParaReaderPageState extends State<ParaReaderPage> {
  late bool _done = widget.done;
  double _size = 26;

  static const _fatiha = [
    [
      'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
      'In the name of Allah, the Most Gracious, the Most Merciful.',
    ],
    [
      'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ',
      'All praise is for Allah, Lord of all the worlds.',
    ],
    ['ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ', 'The Most Gracious, the Most Merciful.'],
    ['مَـٰلِكِ يَوْمِ ٱلدِّينِ', 'Master of the Day of Judgement.'],
    [
      'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
      'You alone we worship, and You alone we ask for help.',
    ],
    ['ٱهْدِنَا ٱلصِّرَٰطَ ٱلْمُسْتَقِيمَ', 'Guide us to the straight path.'],
    [
      'صِرَٰطَ ٱلَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ ٱلْمَغْضُوبِ عَلَيْهِمْ وَلَا ٱلضَّآلِّينَ',
      'The path of those You have blessed, not of those who earned anger, nor of those who went astray.',
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final first = widget.index == 0;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _done);
      },
      child: Scaffold(
        backgroundColor: _kSurfaceBg,
        appBar: GreenHeader(
          title: 'Para ${widget.index + 1}',
          subtitle: widget.name,
          back: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.text_decrease, color: Colors.white),
              onPressed: () =>
                  setState(() => _size = (_size - 2).clamp(18, 40)),
            ),
            IconButton(
              icon: const Icon(Icons.text_increase, color: Colors.white),
              onPressed: () =>
                  setState(() => _size = (_size + 2).clamp(18, 40)),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
          children: [
            if (first)
              for (int i = 0; i < _fatiha.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _polishedCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _kSoftMint,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _kAccentGold.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: _kBrandGreen,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: SizedBox(
                            width: double.infinity,
                            child: Text(
                              _fatiha[i][0],
                              style: TextStyle(
                                fontSize: _size,
                                height: 1.9,
                                color: const Color(0xFF15201A),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _fatiha[i][1],
                          style: const TextStyle(
                            color: Color(0xFF5D6A63),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
            else
              _polishedCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                        style: TextStyle(
                          fontSize: _size,
                          height: 1.9,
                          color: const Color(0xFF15201A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Full text of this Para will be available soon.',
                      style: TextStyle(color: Color(0xFF5D6A63)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            PrimaryButton(
              _done ? 'Completed ✓  (tap to undo)' : 'Mark Para as Complete',
              icon: _done ? Icons.check_circle : Icons.done,
              outlined: _done,
              onTap: () {
                setState(() => _done = !_done);
                toast(
                  context,
                  _done
                      ? 'Para ${widget.index + 1} completed. MashaAllah!'
                      : 'Marked as incomplete',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
