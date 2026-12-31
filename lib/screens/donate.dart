import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/masjid_model.dart';
import '../providers/donation_provider.dart';
import '../services/share.dart';
import '../theme.dart';
import '../widgets.dart';

const _donationPurposes = [
  'General Support (Maintenance)',
  'Electricity Bill',
  'Expansion & Construction',
  'Islamic Education (Madrasa)',
  'Welfare Activities',
  'Water & Cleanliness',
  'Programs & Events',
  'Other Purpose',
];

const _kBrandGreen = Color(0xFF0E6B3A);
const _kBrandDark = Color(0xFF084B28);
const _kSoftMint = Color(0xFFE7F3EC);
const _kSoftPurple = Color(0xFFF1EAFB);

const _kImgMasjidAvatar =
    'https://images.unsplash.com/photo-1584551246679-0daf3d275d0f?auto=format&fit=crop&w=300&q=80';
const _kImgMasjidBanner =
    'https://images.unsplash.com/photo-1564769625905-50e93615e769?auto=format&fit=crop&w=900&q=80';

const _purposeIcons = [
  Icons.build_outlined,
  Icons.bolt_outlined,
  Icons.foundation_outlined,
  Icons.school_outlined,
  Icons.volunteer_activism_outlined,
  Icons.water_drop_outlined,
  Icons.event_outlined,
  Icons.more_horiz,
];

const _purposeShort = [
  'General Support\n(Maintenance)',
  'Electricity\nBill',
  'Expansion &\nConstruction',
  'Islamic Education\n(Madrasa)',
  'Welfare\nActivities',
  'Water &\nCleanliness',
  'Programs\n& Events',
  'Other\nPurpose',
];

class DonateTab extends StatefulWidget {
  final MasjidModel masjid;
  const DonateTab({super.key, required this.masjid});

  @override
  State<DonateTab> createState() => _DonateTabState();
}

class _DonateTabState extends State<DonateTab> {
  int _p = 0;

  @override
  Widget build(BuildContext context) {
    final m = widget.masjid;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      body: Column(
        children: [
          Container(
            color: _kBrandGreen,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Row(
                  children: [
                    const Icon(Icons.mosque, color: Colors.white, size: 36),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Donate',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Support Your Masjid',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          toast(context, 'Donation history synced'),
                      icon: const Icon(
                        Icons.history,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          _kImgMasjidAvatar,
                          width: 62,
                          height: 62,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 62,
                            height: 62,
                            color: _kSoftMint,
                            child: const Icon(
                              Icons.mosque,
                              color: _kBrandGreen,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    '${m.name}, ${m.area}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15.5,
                                      color: Color(0xFF1A221E),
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
                            const SizedBox(height: 2),
                            Text(
                              m.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF606E66),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _kSoftMint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.volunteer_activism,
                        color: _kBrandGreen,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Support Our Masjid',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A221E),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Contribute for masjid maintenance, electricity, cleanliness, educational and community services.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF5D6A63),
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFDDE7E1)),
                  ),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 8,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 0.88,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemBuilder: (_, i) {
                      final sel = _p == i;
                      return GestureDetector(
                        onTap: () => setState(() => _p = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: sel ? _kSoftMint : const Color(0xFFF8FAF9),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: sel
                                  ? _kBrandGreen
                                  : const Color(0xFFE3EAE5),
                              width: sel ? 1.6 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _purposeIcons[i],
                                color: sel
                                    ? _kBrandGreen
                                    : const Color(0xFF3E4A44),
                                size: 24,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _purposeShort[i],
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  height: 1.15,
                                  fontWeight: sel
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: sel
                                      ? _kBrandGreen
                                      : const Color(0xFF28312C),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DonatePage(masjid: m, monthly: true, purpose: _p),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _kSoftPurple,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.deepPurple.shade100),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.event_repeat,
                          color: Colors.deepPurple,
                          size: 32,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Set Up Monthly Support',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Support your masjid regularly with a fixed monthly contribution.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF4A4458),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: Colors.deepPurple),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.network(
                          _kImgMasjidBanner,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _kBrandDark.withValues(alpha: 0.94),
                              _kBrandGreen.withValues(alpha: 0.86),
                            ],
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.nights_stay, color: kGold, size: 42),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Give Sadaqah for Your Masjid',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'A small contribution can help run the house of Allah.',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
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
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kBrandGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DonatePage(masjid: m, purpose: _p),
                      ),
                    ),
                    icon: const Icon(Icons.favorite_border),
                    label: const Text(
                      'Donate Now',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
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

class DonatePage extends StatefulWidget {
  final MasjidModel masjid;
  final bool monthly;
  final int purpose;
  const DonatePage({
    super.key,
    required this.masjid,
    this.monthly = false,
    this.purpose = 0,
  });

  @override
  State<DonatePage> createState() => _DonatePageState();
}

class _DonatePageState extends State<DonatePage> {
  late bool _monthly = widget.monthly;
  late int _purpose = widget.purpose;
  int _amt = 500;
  bool _custom = false;
  bool _autopay = false;
  int _mAmt = 500;
  int _pay = 0;
  final _amtCtl = TextEditingController();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _msg = TextEditingController();

  static const _amounts = [100, 500, 1000, 2500, 5000, 10000];
  static const _mAmounts = [100, 300, 500, 1000];

  @override
  void initState() {
    super.initState();
    if (widget.monthly) _autopay = true;
  }

  @override
  void dispose() {
    _amtCtl.dispose();
    _name.dispose();
    _mobile.dispose();
    _msg.dispose();
    super.dispose();
  }

  int get _total {
    if (_monthly || _autopay) {
      final v = int.tryParse(_amtCtl.text);
      return _custom && v != null ? v : _mAmt;
    }
    if (_custom) return int.tryParse(_amtCtl.text) ?? 0;
    return _amt;
  }

  void _donate() {
    final t = _total;
    if (t < 1) {
      toast(context, 'Please enter a valid amount');
      return;
    }
    if (_mobile.text.isNotEmpty &&
        !RegExp(r'^\d{10}$').hasMatch(_mobile.text)) {
      toast(context, 'Enter valid 10-digit mobile number');
      return;
    }
    final isMonthly = _monthly || _autopay;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Donation'),
        content: Text(
          '${inr(t)}${isMonthly ? ' / month' : ''}\n${_donationPurposes[_purpose]}\nvia ${['UPI', 'Bank Transfer', 'Scan QR'][_pay]}',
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
            onPressed: () async {
              Navigator.pop(ctx);
              final m = widget.masjid;
              final dp = context.read<DonationProvider>();
              final purposeStr = _donationPurposes[_purpose];
              final cat = purposeStr.toLowerCase().contains('madrasa')
                  ? 'MADRASA'
                  : 'GENERAL';

              if (isMonthly) {
                final ok = await dp.startMonthlyAutoPay(
                  masjidId: m.id,
                  amount: t,
                  category: cat,
                );
                if (!mounted) return;
                if (!ok) {
                  toast(context, dp.error ?? 'Could not start AutoPay');
                  return;
                }
              } else {
                final res = await dp.donate(
                  masjidId: m.id,
                  amount: t,
                  category: cat,
                  purpose: purposeStr,
                );
                if (!mounted) return;
                if (res == null) {
                  toast(context, dp.error ?? 'Could not start donation');
                  return;
                }
              }
              m.supporters++;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ThankYouPage(amount: t, monthly: isMonthly),
                ),
              );
            },
            child: const Text('Pay'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.masjid;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: const GreenHeader(title: 'Donate to Masjid', back: true),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDDE7E1)),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    _kImgMasjidAvatar,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 56,
                      height: 56,
                      color: _kSoftMint,
                      child: const Icon(Icons.mosque, color: _kBrandGreen),
                    ),
                  ),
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
                              '${m.name}, ${m.area}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified,
                            color: _kBrandGreen,
                            size: 16,
                          ),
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
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _toggle(
                  'Donate Once',
                  '(One-Time)',
                  Icons.favorite_border,
                  !_monthly,
                  () => setState(() {
                    _monthly = false;
                    _custom = false;
                  }),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _toggle(
                  'Monthly Support',
                  '(AutoPay)',
                  Icons.event_repeat,
                  _monthly,
                  () => setState(() {
                    _monthly = true;
                    _autopay = true;
                    _custom = false;
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _monthly ? 'Monthly Amount' : 'Donation Amount (One-Time)',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in (_monthly ? _mAmounts : _amounts))
                ChoiceChip(
                  label: Text(inr(a)),
                  selected: !_custom && (_monthly ? _mAmt == a : _amt == a),
                  selectedColor: _kBrandGreen,
                  labelStyle: TextStyle(
                    color: !_custom && (_monthly ? _mAmt == a : _amt == a)
                        ? Colors.white
                        : Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() {
                    _custom = false;
                    _amtCtl.clear();
                    if (_monthly) {
                      _mAmt = a;
                    } else {
                      _amt = a;
                    }
                  }),
                ),
              ChoiceChip(
                label: const Text('Other Amount'),
                selected: _custom,
                selectedColor: _kBrandGreen,
                labelStyle: TextStyle(
                  color: _custom ? Colors.white : _kBrandGreen,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => setState(() => _custom = true),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _amtCtl,
            keyboardType: TextInputType.number,
            onTap: () => setState(() => _custom = true),
            onChanged: (_) => setState(() => _custom = true),
            decoration: InputDecoration(
              prefixText: '₹ ',
              filled: true,
              fillColor: Colors.white,
              hintText: _monthly
                  ? 'Enter monthly amount (e.g. 500)'
                  : 'Enter amount (e.g. 750)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Donation For',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: _purpose,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: [
              for (int i = 0; i < _donationPurposes.length; i++)
                DropdownMenuItem(value: i, child: Text(_donationPurposes[i])),
            ],
            onChanged: (v) => setState(() => _purpose = v!),
          ),
          if (!_monthly) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _kSoftPurple,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.deepPurple.shade100),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_repeat, color: Colors.deepPurple),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Set Up Monthly Support (UPI AutoPay)',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Automatically donate a fixed amount every month.',
                          style: TextStyle(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _autopay,
                    activeThumbColor: _kBrandGreen,
                    activeTrackColor: _kSoftMint,
                    onChanged: (v) => setState(() => _autopay = v),
                  ),
                ],
              ),
            ),
            if (_autopay) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final a in _mAmounts)
                    ChoiceChip(
                      label: Text(inr(a)),
                      selected: _mAmt == a,
                      selectedColor: _kSoftMint,
                      onSelected: (_) => setState(() {
                        _mAmt = a;
                        _custom = false;
                      }),
                    ),
                ],
              ),
            ],
          ],
          const SizedBox(height: 14),
          const Text(
            'Your Details (Optional)',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _name,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Your name',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _mobile,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Mobile',
                    counterText: '',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _msg,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: 'Add a message (e.g. For masjid maintenance)',
              prefixIcon: const Icon(Icons.chat_bubble_outline),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _kSoftMint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.lock, color: _kBrandGreen, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Pay Using',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (int i = 0; i < 3; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _pay = i),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _pay == i
                                    ? _kBrandGreen
                                    : Colors.grey.shade300,
                                width: _pay == i ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  [
                                    Icons.account_balance_wallet,
                                    Icons.account_balance,
                                    Icons.qr_code_2,
                                  ][i],
                                  color: _kBrandGreen,
                                ),
                                Text(
                                  ['UPI', 'Bank Transfer', 'Scan QR'][i],
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _kBrandGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              onPressed: _donate,
              icon: const Icon(Icons.verified_user),
              label: Text(
                'Donate ${inr(_total)} Now',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              '🔒 100% Secure & Trusted Donation',
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _toggle(
    String t,
    String s,
    IconData i,
    bool sel,
    VoidCallback onTap,
  ) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: sel ? _kBrandGreen : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: sel ? _kBrandGreen : Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(i, color: sel ? Colors.white : _kBrandGreen, size: 22),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t,
                style: TextStyle(
                  color: sel ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              Text(
                s,
                style: TextStyle(
                  color: sel ? Colors.white70 : Colors.black54,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class ThankYouPage extends StatelessWidget {
  final int amount;
  final bool monthly;
  const ThankYouPage({super.key, required this.amount, this.monthly = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kSoftMint,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 48,
                backgroundColor: _kBrandGreen,
                child: Icon(Icons.check, color: Colors.white, size: 56),
              ),
              const SizedBox(height: 20),
              const Text(
                'Thank You!',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: kDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${inr(amount)}${monthly ? ' / month' : ''}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: _kBrandGreen,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your support will help our Masjid\ncomplete this important project.\nJazakAllah Khair 🤲',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              PrimaryButton(
                'Share',
                icon: Icons.share,
                outlined: true,
                onTap: () => shareOnWhatsApp(
                  context,
                  'Masjid ko support karein.',
                  '/connect',
                ),
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                'Back to Home',
                onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
