import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/masjid_model.dart';
import '../models/post_model.dart';
import '../theme.dart';
import '../widgets.dart';
import 'links.dart';

/// Har share message ke end mein page ka link hamesha judta hai.
String withLink(String message, String path) =>
    '${message.trim()}\n\nOpen in MasjidConnect:\n${linkFor(path)}';

Future<void> _launchShareUri(
  BuildContext context,
  Uri uri,
  String fallbackText,
  String appName,
) async {
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (opened) return;
  await Clipboard.setData(ClipboardData(text: fallbackText));
  if (context.mounted) {
    toast(context, '$appName nahi khula. Message copy ho gaya.');
  }
}

/// Functional Share Bottom Sheet: WhatsApp, Telegram, SMS, Email, Copy Message & Copy Link.
Future<void> showShareSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String path,
}) async {
  final fullText = withLink(message, path);
  final url = linkFor(path);

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.share, color: kGreen, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Share via',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6F4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFDFE9E3)),
              ),
              child: Text(
                fullText,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, height: 1.35),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ShareTarget(
                  icon: Icons.chat,
                  label: 'WhatsApp',
                  color: const Color(0xFF25D366),
                  onTap: () {
                    Navigator.pop(ctx);
                    _launchShareUri(
                      context,
                      Uri.parse(
                        'https://wa.me/?text=${Uri.encodeComponent(fullText)}',
                      ),
                      fullText,
                      'WhatsApp',
                    );
                  },
                ),
                _ShareTarget(
                  icon: Icons.send,
                  label: 'Telegram',
                  color: const Color(0xFF0088CC),
                  onTap: () {
                    Navigator.pop(ctx);
                    _launchShareUri(
                      context,
                      Uri.parse(
                        'https://t.me/share/url?url=${Uri.encodeComponent(url)}&text=${Uri.encodeComponent(message)}',
                      ),
                      fullText,
                      'Telegram',
                    );
                  },
                ),
                _ShareTarget(
                  icon: Icons.sms_outlined,
                  label: 'SMS',
                  color: const Color(0xFF1E88E5),
                  onTap: () {
                    Navigator.pop(ctx);
                    _launchShareUri(
                      context,
                      Uri.parse('sms:?body=${Uri.encodeComponent(fullText)}'),
                      fullText,
                      'SMS',
                    );
                  },
                ),
                _ShareTarget(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  color: const Color(0xFFE07A22),
                  onTap: () {
                    Navigator.pop(ctx);
                    _launchShareUri(
                      context,
                      Uri.parse(
                        'mailto:?subject=${Uri.encodeComponent(title)}&body=${Uri.encodeComponent(fullText)}',
                      ),
                      fullText,
                      'Email',
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    await SharePlus.instance.share(
                      ShareParams(text: fullText, subject: title),
                    );
                  } catch (_) {
                    await Clipboard.setData(ClipboardData(text: fullText));
                    if (context.mounted) {
                      toast(context, 'Message copied to clipboard');
                    }
                  }
                },
                icon: const Icon(Icons.ios_share, size: 18),
                label: const Text(
                  'Share with Other Apps',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: fullText));
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        toast(context, 'Message copied to clipboard');
                      }
                    },
                    icon: const Icon(Icons.copy_all, size: 17),
                    label: const Text('Copy Message'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: url));
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) toast(context, 'Link copied');
                    },
                    icon: const Icon(Icons.link, size: 17),
                    label: const Text('Copy Link'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _ShareTarget extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShareTarget({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> shareOnWhatsApp(
  BuildContext context,
  String message,
  String path,
) =>
    showShareSheet(
      context,
      title: 'MasjidConnect',
      message: message,
      path: path,
    );

Future<void> copyLink(BuildContext context, String path) async {
  await Clipboard.setData(ClipboardData(text: linkFor(path)));
  if (context.mounted) toast(context, 'Link copied');
}

/// Opens Google Maps directions for coordinates or address; copies address if launcher is unavailable.
Future<void> openMapDirections(
  BuildContext context, {
  required double lat,
  required double lng,
  required String label,
  required String address,
}) async {
  final uri = Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
  );
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (opened) return;
  await Clipboard.setData(ClipboardData(text: address));
  if (context.mounted) {
    toast(context, 'Maps nahi khula. $label ka address copy ho gaya.');
  }
}

void shareMasjid(BuildContext c, MasjidModel m) => showShareSheet(
  c,
  title: m.name,
  message: '*${m.name}*\n${m.location}\nPrayer timings, updates aur donation.',
  path: '/masjid/${m.id}',
);

void shareDonation(BuildContext c, MasjidModel m) => showShareSheet(
  c,
  title: 'Donate to ${m.name}',
  message: '*Donate to ${m.name}*\n${m.location}\nChanda, Zakat, Sadaqah.',
  path: '/donate/${m.id}',
);

void shareAnnouncement(BuildContext c, AnnouncementModel a) => showShareSheet(
  c,
  title: a.title,
  message: '*${a.title}*\n${a.body}\n${a.date}',
  path: '/announcement/${a.id}',
);

void shareJumma(BuildContext c, JummaUpdateModel j) => showShareSheet(
  c,
  title: 'Jumma Update: ${j.masjidName ?? ''}',
  message:
      '*Jumma Update: ${j.masjidName ?? ''}*\n'
      'Khutbah: ${j.khutbah}\nJamaat: ${j.jamaat}\n'
      'Bayan: ${j.topic}\nBy: ${j.speaker}',
  path: '/jumma/${j.id}',
);

void sharePost(BuildContext c, PostModel p) => showShareSheet(
  c,
  title: p.title,
  message: p.campaign
      ? '*Fundraising: ${p.title}*\n${p.masjid}\n${p.body}\n'
            'Required: ${inr(p.required)} | Collected: ${inr(p.collected)}'
      : '*${p.title}*\n${p.masjid}\n${p.body}',
  path: p.campaign ? '/campaign/${p.id}' : '/post/${p.id}',
);

void shareByTitle(BuildContext c, String title, String body, {String? postId}) {
  showShareSheet(
    c,
    title: title,
    message: '*$title*\n$body',
    path: postId != null ? '/campaign/$postId' : '/connect',
  );
}
