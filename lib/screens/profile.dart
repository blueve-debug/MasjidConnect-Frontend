import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/masjid_model.dart';
import '../providers/auth_provider.dart';
import '../providers/donation_provider.dart';
import '../providers/home_provider.dart';
import '../providers/learning_provider.dart';
import '../providers/masjid_provider.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';
import 'donate.dart';
import 'learn.dart';
import 'extras.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfile());
  }

  Future<void> _loadProfile() async {
    final auth = context.read<AuthProvider>();
    final dp = context.read<DonationProvider>();
    final lp = context.read<LearningProvider>();
    await Future.wait([
      auth.refreshProfile(),
      dp.loadMyHistory(),
      auth.loadFollowing(),
      auth.loadSavedPosts(),
      lp.loadAll(),
    ]);
  }

  void _push(Widget w) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => w),
  ).then((_) {
    if (mounted) setState(() {});
  });

  void _edit() {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    final n = TextEditingController(text: user?.name ?? '');
    final e = TextEditingController(text: user?.email ?? '');
    final c = TextEditingController(text: user?.city ?? auth.selectedCity);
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
              controller: e,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: c,
              decoration: const InputDecoration(labelText: 'City'),
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              'Save',
              onTap: () async {
                final ok = await auth.updateProfile(
                  name: n.text.trim(),
                  email: e.text.trim(),
                  city: c.text.trim(),
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (mounted) {
                  toast(
                    context,
                    ok ? 'Profile updated' : (auth.error ?? 'Update failed'),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _language() {
    final auth = context.read<AuthProvider>();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final l in ['English', 'हिन्दी', 'اردو', 'العربية'])
            ListTile(
              title: Text(l),
              trailing: auth.language == l
                  ? const Icon(Icons.check, color: kGreen)
                  : null,
              onTap: () {
                auth.setLanguage(l);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final dp = context.watch<DonationProvider>();
    final mp = context.watch<MasjidProvider>();
    final hp = context.watch<HomeProvider>();
    final lp = context.watch<LearningProvider>();
    final user = auth.user;
    final name = user?.name ?? 'Guest User';
    final phone = user?.phone ?? '';
    final email = user?.email ?? 'Add email in Edit Profile';
    final following = auth.followingMasjids.isNotEmpty
        ? auth.followingMasjids.length
        : mp.masjids.where((m) => m.following).length;
    final auto = dp.autoPays.where((a) => a.active).length;
    final primaryMasjid =
        hp.primaryMasjid ??
        (mp.masjids.isNotEmpty
            ? mp.masjids.first
            : MasjidModel(
                id: '0',
                name: 'MasjidConnect',
                area: auth.selectedCity,
                city: auth.selectedCity,
                about: '',
              ));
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
            child: RefreshIndicator(
              onRefresh: _loadProfile,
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
                                    name,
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
                            if (phone.isNotEmpty)
                              Text(phone, style: const TextStyle(fontSize: 13)),
                            Text(email, style: const TextStyle(fontSize: 13)),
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
                      '${dp.myDonations.length}',
                      'My\nDonations',
                    ),
                    _stat(Icons.autorenew, '$auto', 'Monthly\nAutoPay'),
                    _stat(Icons.menu_book, '${lp.contents.length}', 'Learning\nCourses'),
                    _stat(Icons.bookmark_border, '${auth.savedPosts.length}', 'Saved\nPosts'),
                  ],
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle(Icons.bar_chart, 'My Activity'),
                      for (final d in dp.myDonations.take(3))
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
                      for (final a in dp.autoPays)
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
                            '${inr(a.amount)} / Month (${a.active ? 'Active' : 'Cancelled'})',
                          ),
                          trailing: Switch(
                            value: a.active,
                            activeColor: kGreen,
                            onChanged: (v) async {
                              if (!v) {
                                await dp.cancelAutoPay(a.id);
                              }
                            },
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
                          onTap: () => _push(DonatePage(masjid: primaryMasjid)),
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
                  'English, Hindi, Urdu, Arabic  •  ${auth.language}',
                  _language,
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
                _menu(Icons.logout, 'Logout', '', () async {
                  await auth.logout();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const AuthScreen()),
                    (r) => false,
                  );
                }, red: true),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }

  void _autopayList() {
    final dp = context.read<DonationProvider>();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Consumer<DonationProvider>(
        builder: (ctx, dp, _) => Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My AutoPay',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              if (dp.autoPays.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No active monthly support'),
                ),
              for (final a in dp.autoPays)
                ListTile(
                  title: Text(a.masjid),
                  subtitle: Text('${inr(a.amount)} / month'),
                  trailing: TextButton(
                    onPressed: () => dp.cancelAutoPay(a.id),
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
    final dp = context.read<DonationProvider>();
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
          for (final d in dp.myDonations)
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
