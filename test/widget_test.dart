import 'package:flutter_test/flutter_test.dart';
import 'package:masjidconnect/services/links.dart';

void main() {
  test('shared links sahi page par jaate hain', () {
    for (final raw in [
      '/masjid/1',
      '/#/masjid/1',
      linkFor('/masjid/1'),
      'masjidconnect://open/masjid/1',
    ]) {
      final l = parseLink(raw);
      expect(l.page, 'masjid', reason: raw);
      expect(l.id, '1', reason: raw);
    }
    expect(parseLink('/').page, '');
    expect(parseLink('/a/b/c').page, '404');
  });
}
