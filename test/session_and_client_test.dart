import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:masjidconnect/core/api_client.dart';
import 'package:masjidconnect/core/session_store.dart';
import 'package:masjidconnect/models/donation_model.dart';
import 'package:masjidconnect/models/masjid_model.dart';
import 'package:masjidconnect/models/post_model.dart';
import 'package:masjidconnect/models/user_model.dart';

String _fakeJwt(int expEpochSeconds) {
  final header = base64Url.encode(utf8.encode('{"alg":"HS256","typ":"JWT"}'));
  final payload = base64Url.encode(utf8.encode('{"sub":1,"exp":$expEpochSeconds}'));
  return '$header.$payload.sig';
}

void main() {
  test('ApiClient uses live server baseUrl', () {
    expect(
      ApiClient.baseUrl,
      'http://ycm6pmbfsc7pwr1msq8gpzwr.187.124.97.12.sslip.io',
    );
    expect(
      ApiClient.apiBaseUrl,
      'http://ycm6pmbfsc7pwr1msq8gpzwr.187.124.97.12.sslip.io/api/v1',
    );
    expect(
      ApiClient.resolveUrl('/uploads/test.jpg'),
      'http://ycm6pmbfsc7pwr1msq8gpzwr.187.124.97.12.sslip.io/uploads/test.jpg',
    );
  });

  test('SessionStore detects expired vs valid JWT tokens', () {
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final expiredToken = _fakeJwt(nowSec - 60);
    final validToken = _fakeJwt(nowSec + 3600);

    expect(SessionStore.instance.isTokenExpired(expiredToken), isTrue);
    expect(SessionStore.instance.isTokenExpired(validToken), isFalse);
  });

  test('Models parse backend JSON payloads cleanly', () {
    final user = UserModel.fromJson({
      'id': 42,
      'name': 'Azeem Khan',
      'phone': '9876543210',
      'city': 'Delhi',
      'avatarUrl': '/uploads/a.png',
    });
    expect(user.id, 42);
    expect(user.avatarUrl, startsWith(ApiClient.baseUrl));

    final masjid = MasjidModel.fromJson({
      'id': '10',
      'name': 'Jama Masjid',
      'area': 'Old Delhi',
      'city': 'Delhi',
      'about': 'Historic masjid',
      'verified': true,
      'followers': 120,
    });
    expect(masjid.id, '10');
    expect(masjid.followers, 120);

    final post = PostModel.fromJson({
      'id': 'p1',
      'title': 'Carpet Drive',
      'body': 'Support masjid',
      'type': 'FUNDRAISING',
      'required': 50000,
      'collected': 15000,
      'likes': 12,
    });
    expect(post.campaign, isTrue);
    expect(post.required, 50000);

    final donation = DonationRecordModel.fromJson({
      'id': 'd1',
      'amount': 1000,
      'category': 'ZAKAT',
      'donorName': 'Azeem Khan',
      'status': 'SUCCESS',
    });
    expect(donation.amount, 1000);
    expect(donation.type, 'ZAKAT');
  });
}
