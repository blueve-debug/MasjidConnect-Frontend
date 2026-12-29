/// Saare shareable links yahin bante hain (pure Dart, Flutter import nahi).
///
/// Apna domain build ke time dein:
/// flutter build web --dart-define=WEB_BASE_URL=https://yourdomain.com
const String kWebBaseUrl = String.fromEnvironment(
  'WEB_BASE_URL',
  defaultValue: 'https://masjidconnect.app',
);

/// Hash URL kisi bhi static hosting par bina server rewrite ke chalta hai.
String linkFor(String path) =>
    '${kWebBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/#$path';

class AppLink {
  final String page;
  final String? id;
  const AppLink(this.page, [this.id]);

  String get path => id == null ? '/$page' : '/$page/${Uri.encodeComponent(id!)}';
}

/// "/masjid/1", "/#/masjid/1" ya poora URL, teeno samajhta hai.
AppLink parseLink(String raw) {
  var uri = Uri.tryParse(raw) ?? Uri(path: '/');
  if (uri.fragment.startsWith('/')) {
    uri = Uri.tryParse(uri.fragment) ?? Uri(path: '/');
  }
  final s = uri.pathSegments.where((e) => e.isNotEmpty).toList();
  if (s.isEmpty) return const AppLink('');
  if (s.length > 2) return const AppLink('404');
  return AppLink(s[0], s.length == 2 ? s[1] : null);
}
