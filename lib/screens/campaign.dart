import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/donation_provider.dart';
import '../providers/feed_provider.dart';
import '../services/share.dart';
import '../widgets.dart';
import 'donate.dart';

const _g = Color(0xFF0E6B3A);
const _gd = Color(0xFF084B28);
const _mint = Color(0xFFE7F3EC);
const _ink = Color(0xFF1A221E);

class CampaignDetailPage extends StatefulWidget {
  final String masjidName, city, title, body, bannerUrl, avatarUrl;
  final int requiredAmt, collectedAmt;
  final String? masjidId, campaignId;
  const CampaignDetailPage({
    super.key,
    required this.masjidName,
    required this.city,
    required this.title,
    required this.body,
    required this.bannerUrl,
    required this.avatarUrl,
    this.requiredAmt = 100000,
    this.collectedAmt = 42000,
    this.masjidId,
    this.campaignId,
  });

  @override
  State<CampaignDetailPage> createState() => _CampaignDetailPageState();
}

class _CampaignDetailPageState extends State<CampaignDetailPage> {
  int _choice = 0;
  int _quick = 500;
  bool _following = false, _liked = false;
  final _custom = TextEditingController();
  final _votes = [2760, 1062, 428];
  static const _pollOptions = [
    'Donate Money',
    'Sponsor a Carpet',
    'Support Construction',
  ];
  static const _icons = [
    Icons.volunteer_activism,
    Icons.layers,
    Icons.view_in_ar,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.masjidId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<FeedProvider>().loadPolls(masjidId: widget.masjidId);
      });
    }
  }

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  int get _total => _votes.fold(0, (a, b) => a + b);

  void _vote(int i) => setState(() {
    _votes[_choice]--;
    _choice = i;
    _votes[i]++;
  });

  Future<void> _support() async {
    final amt = _custom.text.trim().isNotEmpty
        ? int.tryParse(_custom.text.trim()) ?? 0
        : _quick;
    if (amt <= 0) return;

    if (widget.masjidId != null && widget.campaignId != null) {
      final dp = context.read<DonationProvider>();
      final res = await dp.donate(
        masjidId: widget.masjidId!,
        amount: amt,
        category: 'CAMPAIGN',
        campaignId: widget.campaignId,
        purpose: widget.title,
      );
      if (!mounted) return;
      if (res == null) {
        toast(context, dp.error ?? 'Could not process donation');
        return;
      }
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ThankYouPage(amount: amt, monthly: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pct = (widget.collectedAmt / widget.requiredAmt).clamp(0.0, 1.0);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      body: Column(
        children: [
          Container(
            color: _g,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 10, 10),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Expanded(
                      child: Text(
                        'Campaign',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          shareByTitle(context, widget.title, widget.body),
                      icon: const Icon(Icons.share, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 21,
                      backgroundImage: NetworkImage(widget.avatarUrl),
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
                                  widget.masjidName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: _ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.verified, color: _g, size: 16),
                            ],
                          ),
                          Text(
                            widget.city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF606E66),
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _g,
                        side: const BorderSide(color: _g),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => setState(() => _following = !_following),
                      child: Text(_following ? 'Following' : 'Follow'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      Image.network(
                        widget.bannerUrl,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 200,
                          color: _mint,
                          child: const Icon(Icons.mosque, color: _g, size: 60),
                        ),
                      ),
                      Positioned(
                        left: 10,
                        top: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _g,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Fundraising Campaign',
                            style: TextStyle(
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
                const SizedBox(height: 12),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.body,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _mint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _amt('Required Amount', widget.requiredAmt),
                          ),
                          Expanded(
                            child: _amt(
                              'Amount Collected',
                              widget.collectedAmt,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ProgressLine(pct, color: _g, height: 9),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${(pct * 100).round()}% Completed',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _g,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Poll: How would you like to support?',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (int i = 0; i < _pollOptions.length; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _vote(i),
                          child: Container(
                            margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _choice == i ? _mint : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _choice == i
                                    ? _g
                                    : const Color(0xFFDDE7E1),
                                width: _choice == i ? 1.6 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(_icons[i], color: _g, size: 26),
                                const SizedBox(height: 4),
                                Text(
                                  _pollOptions[i],
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Icon(
                                  _choice == i
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  color: _g,
                                  size: 17,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final a in [100, 500, 1000])
                      ChoiceChip(
                        label: Text('₹$a'),
                        selected: _quick == a && _custom.text.isEmpty,
                        selectedColor: _mint,
                        onSelected: (_) => setState(() {
                          _quick = a;
                          _custom.clear();
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _custom,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixText: '₹ ',
                    hintText: 'Custom Amount',
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Poll Results',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE0EAE4)),
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < _pollOptions.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Icon(_icons[i], color: _g, size: 22),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _pollOptions[i],
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    ProgressLine(
                                      _votes[i] / _total,
                                      color: _g,
                                      height: 7,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${(_votes[i] * 100 / _total).round()}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        'Total Votes: $_total',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _mint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.trending_up, color: _g, size: 20),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text(
                              'Campaign Progress',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Text(
                            '${(pct * 100).round()}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              color: _g,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${inr(widget.collectedAmt)} / ${inr(widget.requiredAmt)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      ProgressLine(pct, color: _g, height: 8),
                      const SizedBox(height: 8),
                      const Row(
                        children: [
                          Icon(Icons.event, size: 16, color: _g),
                          SizedBox(width: 6),
                          Text('Ends in: 30 Days'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _g,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: _support,
                    icon: const Icon(Icons.favorite_border),
                    label: const Text(
                      'Support Now',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _g,
                      side: const BorderSide(color: _g),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    onPressed: () =>
                          shareByTitle(context, widget.title, widget.body),
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text(
                      'Share Campaign',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      onPressed: () =>
                          shareByTitle(context, widget.title, widget.body),
                      icon: const Icon(Icons.share, size: 18),
                      label: const Text('Share'),
                    ),
                    TextButton.icon(
                      onPressed: () => toast(context, 'Comments'),
                      icon: const Icon(Icons.chat_bubble_outline, size: 18),
                      label: const Text('Comment (24)'),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _liked = !_liked),
                      icon: Icon(
                        _liked ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: _liked ? Colors.red : null,
                      ),
                      label: Text('Like (${_liked ? 183 : 182})'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _amt(String label, int v) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 12, color: Color(0xFF4B5A52)),
      ),
      Text(
        inr(v),
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: _gd,
        ),
      ),
    ],
  );
}
