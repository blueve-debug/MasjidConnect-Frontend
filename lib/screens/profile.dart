import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';
import 'admin.dart';
import 'donate.dart';
import 'learn.dart';
import 'extras.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _name = 'Shahrukh Khan';
  String _phone = '+91 98765 43210';
  String _email = 'shahrukh@email.com';
  String _lang = 'English';

  void _push(Widget w) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => w),
  ).then((_) => setState(() {}));

  void _edit() {
    final n = TextEditingController(text: _name);
    final p = TextEditingController(text: _phone);
    final e = TextEditingController(text: _email);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Edit Profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: n,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: p,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: e,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              'Save',
              onTap: () {
                setState(() {
                  _name = n.text.trim().isEmpty ? _name : n.text.trim();
                  _phone = p.text;
                  _email = e.text;
                });
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _language() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final l in ['English', 'हिन्दी', 'اردو', 'العربية'])
            ListTile(
              title: Text(l),
              trailing: _lang == l
                  ? const Icon(Icons.check, color: kGreen)
                  : null,
              onTap: () {
                setState(() => _lang = l);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final following = masjids.where((m) => m.following).length;
    final auto = autoPays.where((a) => a.active).length;
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              18,
              MediaQuery.of(context).padding.top + 10,
              18,
              22,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [kDark, kGreen]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    const Spacer(),
                    const Icon(Icons.nights_stay, color: kGold),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.settings, color: Colors.white),
                      onPressed: _language,
                    ),
                  ],
                ),
                const Text(
                  'My Profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  'Your Islamic Journey with MasjidConnect',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                AppCard(
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 38,
                        backgroundColor: kLight,
                        child: Icon(Icons.person, size: 44, color: kGreen),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _name,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified,
                                  color: kGreen,
                                  size: 18,
                                ),
                              ],
                            ),
                            Text(_phone, style: const TextStyle(fontSize: 13)),
                            Text(_email, style: const TextStyle(fontSize: 13)),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 34,
                              child: OutlinedButton.icon(
                                onPressed: _edit,
                                icon: const Icon(Icons.edit, size: 16),
                                label: const Text('Edit Profile'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    _stat(Icons.mosque, '$following', 'Following\nMasjids'),
                    _stat(
                      Icons.favorite_border,
                      '${masjids.where((m) => m.supporters > 0).length}',
                      'Supporting\nMasjids',
                    ),
                    _stat(Icons.autorenew, '$auto', 'Monthly\nAutoPay'),
                    _stat(Icons.menu_book, '3', 'Enrolled\nCourses'),
                    _stat(Icons.bookmark_border, '5', 'Saved\nMasjids'),
                  ],
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle(Icons.bar_chart, 'My Activity'),
                      for (final d in myDonations.take(3))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const MosqueAvatar(size: 44),
                          title: Text(
                            'Donation to ${d.name}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          subtitle: Text(
                            '${inr(d.amount)} (${d.type})\n${d.when}',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(
                            Icons.check_circle,
                            color: kGreen,
                          ),
                        ),
                      for (final a in autoPays)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const MosqueAvatar(size: 44),
                          title: Text(
                            'Monthly Support – ${a.masjid}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          subtitle: Text(
                            '${inr(a.amount)} / Month (${a.active ? 'Active' : 'Paused'})',
                          ),
                          trailing: Switch(
                            value: a.active,
                            activeColor: kGreen,
                            onChanged: (v) => setState(() => a.active = v),
                          ),
                        ),
                      const ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.menu_book, color: kGreen, size: 36),
                        title: Text(
                          'Enrolled: Quran Para by Para',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: ProgressLine(0.4),
                      ),
                    ],
                  ),
                ),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle(Icons.bolt, 'Quick Actions'),
                      IconGrid([
                        IconTile(
                          Icons.favorite_border,
                          'Donate\nNow',
                          onTap: () => _push(DonatePage(masjid: masjids.first)),
                        ),
                        IconTile(
                          Icons.menu_book,
                          'Continue\nLearning',
                          onTap: () => _push(const ParaListPage()),
                        ),
                        IconTile(
                          Icons.event_repeat,
                          'My\nAutoPay',
                          onTap: () => _autopayList(),
                        ),
                        IconTile(
                          Icons.download,
                          'Donation\nReceipts',
                          onTap: () => _push(const MyDonationsPage()),
                        ),
                      ]),
                    ],
                  ),
                ),
                _menu(
                  Icons.person_outline,
                  'Edit Profile',
                  'Update your personal information',
                  _edit,
                ),
                _menu(
                  Icons.credit_card,
                  'Payment Methods',
                  'Manage UPI, bank accounts and more',
                  () => _push(const PaymentMethodsPage()),
                ),
                _menu(
                  Icons.autorenew,
                  'My AutoPay',
                  'View, update or cancel monthly support',
                  _autopayList,
                ),
                _menu(
                  Icons.favorite_border,
                  'My Donations',
                  'Donation history and receipts',
                  () => _push(const MyDonationsPage()),
                ),
                _menu(
                  Icons.mosque,
                  'My Masjids',
                  'Following, supporting and saved masjids',
                  () => _push(const MyMasjidsPage()),
                ),
                _menu(
                  Icons.school,
                  'My Learning',
                  'Enrolled courses, progress and certificates',
                  () => _push(const ParaListPage()),
                ),
                _menu(
                  Icons.notifications_none,
                  'Notifications',
                  'Prayer times, class reminders and updates',
                  () => _push(const SettingsPage()),
                ),
                _menu(
                  Icons.translate,
                  'Language',
                  'English, Hindi, Urdu, Arabic  •  $_lang',
                  _language,
                ),
                _menu(
                  Icons.dashboard,
                  'Masjid Admin Dashboard',
                  'Manage your masjid funds & announcements',
                  () => _push(const AdminDashboard()),
                ),
                _menu(
                  Icons.headset_mic,
                  'Help & Support',
                  'FAQs, contact us and raise a request',
                  () => _push(const HelpSupportPage()),
                ),
                _menu(
                  Icons.info_outline,
                  'About MasjidConnect',
                  'Our mission, privacy policy and terms',
                  () => showAboutDialog(
                    context: context,
                    applicationName: 'MasjidConnect',
                    applicationVersion: '1.0.0',
                  ),
                ),
                _menu(Icons.logout, 'Logout', '', () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const AuthScreen()),
                    (r) => false,
                  );
                }, red: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _autopayList() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My AutoPay',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              if (autoPays.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No active monthly support'),
                ),
              for (final a in List.of(autoPays))
                ListTile(
                  title: Text(a.masjid),
                  subtitle: Text('${inr(a.amount)} / month'),
                  trailing: TextButton(
                    onPressed: () {
                      autoPays.remove(a);
                      setS(() {});
                      setState(() {});
                    },
                    child: const Text('Cancel', style: TextStyle(color: kRed)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _donations() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView(
        padding: const EdgeInsets.all(18),
        shrinkWrap: true,
        children: [
          const Text(
            'My Donations',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          for (final d in myDonations)
            ListTile(
              leading: const Icon(Icons.receipt_long, color: kGreen),
              title: Text(d.name),
              subtitle: Text('${d.type} • ${d.when}'),
              trailing: Text(
                inr(d.amount),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stat(IconData i, String v, String l) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: kLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(i, color: kGreen, size: 22),
          Text(
            v,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          Text(
            l,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 9.5),
          ),
        ],
      ),
    ),
  );

  Widget _menu(
    IconData i,
    String t,
    String s,
    VoidCallback onTap, {
    bool red = false,
  }) => AppCard(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    onTap: onTap,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(i, color: red ? kRed : kGreen),
      title: Text(
        t,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: red ? kRed : Colors.black87,
        ),
      ),
      subtitle: s.isEmpty
          ? null
          : Text(s, style: const TextStyle(fontSize: 11.5)),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}
