import 'package:flutter/material.dart';

class Masjid {
  final String id, name, area, city, about;
  final bool verified;
  final int committee, established, capacity;
  final String? imageUrl;
  int supporters, followers;
  bool following;

  Masjid({
    required this.id,
    required this.name,
    required this.area,
    required this.city,
    required this.about,
    this.verified = true,
    this.supporters = 0,
    this.followers = 0,
    this.committee = 0,
    this.established = 2000,
    this.capacity = 1000,
    this.following = false,
    this.imageUrl,
  });

  String get location => '$area, $city';
}

class Person {
  final String name, role;
  final String? avatarUrl;
  const Person(this.name, this.role, {this.avatarUrl});
}

class Prayer {
  final String name;
  int h, m;
  final IconData icon;

  Prayer(this.name, this.h, this.m, this.icon);

  String get time {
    final hh = h % 12 == 0 ? 12 : h % 12;
    return '${hh.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} ${h >= 12 ? 'PM' : 'AM'}';
  }
}

final List<Prayer> prayers = [
  Prayer('Fajr', 5, 23, Icons.nights_stay_outlined),
  Prayer('Dhuhr', 12, 15, Icons.wb_sunny_outlined),
  Prayer('Asr', 15, 34, Icons.wb_twilight),
  Prayer('Maghrib', 17, 27, Icons.mosque_outlined),
  Prayer('Isha', 19, 0, Icons.dark_mode_outlined),
];

int nextPrayerIndex() {
  final now = TimeOfDay.now();
  final n = now.hour * 60 + now.minute;
  for (int i = 0; i < prayers.length; i++) {
    if (prayers[i].h * 60 + prayers[i].m > n) return i;
  }
  return 0;
}

const String kMasjidImg1 =
    'https://images.unsplash.com/photo-1584551246679-0daf3d275d0f?auto=format&fit=crop&w=900&q=80';
const String kMasjidImg2 =
    'https://images.unsplash.com/photo-1564769625905-50e93615e769?auto=format&fit=crop&w=900&q=80';
const String kMasjidImg3 =
    'https://images.unsplash.com/photo-1591604129939-f1efa4d9f7fa?auto=format&fit=crop&w=900&q=80';
const String kMasjidImg4 =
    'https://images.unsplash.com/photo-1519817650390-64a93db51149?auto=format&fit=crop&w=900&q=80';

final List<Masjid> masjids = [
  Masjid(
    id: '1',
    name: 'Jama Masjid',
    area: 'Santoshi Vihar',
    city: 'Ghaziabad, Uttar Pradesh',
    about:
        'A community masjid serving the people of Santoshi Vihar with daily prayers, Jumma, Islamic education and welfare activities for the local community.',
    supporters: 2845,
    followers: 5420,
    committee: 18,
    established: 2008,
    capacity: 1200,
    following: true,
    imageUrl: kMasjidImg1,
  ),
  Masjid(
    id: '2',
    name: 'Noor Masjid',
    area: 'Indrapuram',
    city: 'Ghaziabad, Uttar Pradesh',
    about:
        'A welcoming masjid with a madrasa for children and weekly Islamic lectures.',
    supporters: 1320,
    followers: 2890,
    committee: 9,
    established: 2012,
    capacity: 800,
    imageUrl: kMasjidImg2,
  ),
  Masjid(
    id: '3',
    name: 'Madni Masjid',
    area: 'Raj Nagar',
    city: 'Ghaziabad, Uttar Pradesh',
    about:
        'Serving Raj Nagar with five daily prayers and community welfare programs.',
    supporters: 980,
    followers: 2100,
    committee: 7,
    established: 1998,
    capacity: 600,
    imageUrl: kMasjidImg3,
  ),
  Masjid(
    id: '4',
    name: 'Masjid Noorani',
    area: 'Vaishali',
    city: 'Ghaziabad, Uttar Pradesh',
    about: 'Active masjid with ongoing renovation and fundraising campaigns.',
    supporters: 640,
    followers: 1500,
    committee: 6,
    established: 2015,
    capacity: 500,
    imageUrl: kMasjidImg4,
  ),
];

const committee = [
  Person('Mohd. Arif Khan', 'President'),
  Person('Nadeem Ansari', 'Secretary'),
  Person('Faizan Ahmed', 'Treasurer'),
];

const staff = [
  Person('Maulana Rashid Sahab', 'Imam (Khateeb)'),
  Person('Qari Imran Ali', 'Moazzin (Azaan)'),
  Person('Hafiz Saad', 'Madrasa Teacher'),
];

class Announcement {
  String title, body, date;
  bool important;
  Announcement(this.title, this.body, this.date, {this.important = false});
}

final List<Announcement> announcements = [
  Announcement(
    'Namaz Timing Change',
    'From 25 Nov, Isha Namaz at 7:15 PM (Winter Timing)',
    '24 Nov, 10:30 AM',
    important: true,
  ),
  Announcement(
    'Jumma Bayan',
    'This Friday: Special Bayan by Maulana Rashid Sahab',
    '23 Nov, 06:00 PM',
  ),
  Announcement(
    'Masjid Maintenance Fund',
    'Support for flooring and electrical work.',
    '20 Nov, 11:20 AM',
  ),
];

const donationPurposes = [
  'General Support (Maintenance)',
  'Electricity Bill',
  'Expansion & Construction',
  'Islamic Education (Madrasa)',
  'Welfare Activities',
  'Water & Cleanliness',
  'Programs & Events',
  'Other Purpose',
];

class DonationRecord {
  final String name, type, when;
  final int amount;
  const DonationRecord(this.name, this.type, this.amount, this.when);
}

final List<DonationRecord> recentDonations = [
  DonationRecord('Azeem Khan', 'Monthly Support', 1000, 'Today, 10:24 AM'),
  DonationRecord('Salman Ansari', 'Chanda', 5000, 'Today, 09:10 AM'),
  DonationRecord('Rehan Ali', 'Zakat', 11000, 'Yesterday, 08:45 PM'),
  DonationRecord('Nadeem Sheikh', 'Sadaqah', 2100, 'Yesterday, 05:30 PM'),
  DonationRecord('Faizan Ahmed', 'Monthly Support', 500, 'Yesterday, 02:18 PM'),
];

class Post {
  final String id, masjid, city, time, title, body;
  final String? imageUrl, avatarUrl;
  final bool campaign;
  final int required;
  int collected, likes, comments, shares;
  bool liked;
  int? pollChoice;
  List<int> pollVotes;

  Post({
    required this.id,
    required this.masjid,
    required this.city,
    required this.time,
    required this.title,
    required this.body,
    this.imageUrl,
    this.avatarUrl,
    this.campaign = false,
    this.required = 0,
    this.collected = 0,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.liked = false,
    this.pollChoice,
    List<int>? pollVotes,
  }) : pollVotes = pollVotes ?? [2760, 1062, 428];
}

final List<Post> posts = [
  Post(
    id: 'p1',
    masjid: 'Masjid Noorani',
    city: 'Ghaziabad, UP',
    time: '2h ago',
    title: 'New Carpets for Our Masjid',
    body:
        'Our Masjid needs new carpets for the prayer hall. Let\'s come together and support this noble cause.',
    imageUrl: kMasjidImg3,
    avatarUrl: kMasjidImg1,
    campaign: true,
    required: 100000,
    collected: 68500,
    likes: 256,
    comments: 48,
    shares: 20,
  ),
  Post(
    id: 'p2',
    masjid: 'Masjid Noorani',
    city: 'Ghaziabad',
    time: '2 hours ago',
    title: 'Jumma Mubarak',
    body: 'Jumma Mubarak to all! May Allah accept our prayers.',
    imageUrl: kMasjidImg2,
    avatarUrl: kMasjidImg1,
    likes: 245,
    comments: 32,
    shares: 18,
  ),
  Post(
    id: 'p3',
    masjid: 'Rizwan Khan',
    city: 'Ghaziabad',
    time: '5 hours ago',
    title: 'Renovation update',
    body:
        'Alhamdulillah, our masjid renovation work is progressing well. Thanks to all supporters!',
    imageUrl: kMasjidImg4,
    avatarUrl: kMasjidImg3,
    likes: 176,
    comments: 20,
    shares: 12,
  ),
];

const pollOptions = [
  'Donate Money',
  'Sponsor a Carpet',
  'Support Construction',
];

class Group {
  final String name, members;
  final IconData icon;
  final String? imageUrl;
  bool joined;
  Group(
    this.name,
    this.members,
    this.icon, {
    this.joined = false,
    this.imageUrl,
  });
}

final List<Group> groups = [
  Group('Quran Learning', '12.5K', Icons.menu_book, imageUrl: kMasjidImg2),
  Group('Masjid Supporters', '8.3K', Icons.mosque, imageUrl: kMasjidImg1),
  Group('Islamic Knowledge', '15K', Icons.nights_stay, imageUrl: kMasjidImg4),
];

class EventItem {
  final String title, date, place;
  final String? imageUrl;
  bool joined;
  EventItem(
    this.title,
    this.date,
    this.place, {
    this.joined = false,
    this.imageUrl,
  });
}

final List<EventItem> events = [
  EventItem(
    'Eid Milad-un-Nabi',
    'Sun, 15 Sep • 6:00 PM',
    'Masjid Noorani',
    imageUrl: kMasjidImg1,
  ),
  EventItem(
    'Jumma Special Bayan',
    'Fri, 22 Nov • 1:00 PM',
    'Jama Masjid',
    imageUrl: kMasjidImg2,
  ),
  EventItem(
    'Quran Competition (Kids)',
    'Sat, 30 Nov • 4:00 PM',
    'Noor Masjid',
    imageUrl: kMasjidImg3,
  ),
];

final List<DonationRecord> myDonations = [
  DonationRecord(
    'Jama Masjid, Santoshi Vihar',
    'One-time',
    1000,
    '12 Nov 2026',
  ),
];

class AutoPay {
  final String masjid;
  final int amount;
  bool active;
  AutoPay(this.masjid, this.amount, {this.active = true});
}

final List<AutoPay> autoPays = [AutoPay('Noor Masjid', 500)];

class Subscriber {
  final String name, since;
  final int amount;
  const Subscriber(this.name, this.amount, this.since);
}

const subscribers = [
  Subscriber('Azeem Khan', 1000, 'Jan 2026'),
  Subscriber('Faizan Ahmed', 500, 'Feb 2026'),
  Subscriber('Imran Ansari', 300, 'Mar 2026'),
  Subscriber('Ayesha Begum', 1000, 'Mar 2026'),
  Subscriber('Zeeshan Ali', 500, 'Apr 2026'),
  Subscriber('Rizwan Khan', 2100, 'May 2026'),
  Subscriber('Sana Fatima', 100, 'Jun 2026'),
  Subscriber('Arif Khan', 1000, 'Jul 2026'),
];

final List<DonationRecord> allDonations = [
  ...recentDonations,
  const DonationRecord('Ayesha Begum', 'Zakat', 7500, '15 Nov, 11:00 AM'),
  const DonationRecord('Imran Ansari', 'Chanda', 3000, '14 Nov, 07:40 PM'),
  const DonationRecord('Zeeshan Ali', 'Sadaqah', 501, '13 Nov, 01:15 PM'),
  const DonationRecord(
    'Sana Fatima',
    'Monthly Support',
    100,
    '12 Nov, 09:05 AM',
  ),
];

class Dua {
  final String title, arabic, translit, meaning;
  const Dua(this.title, this.arabic, this.translit, this.meaning);
}

const duas = [
  Dua(
    'Morning Duas',
    'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ',
    'Asbahna wa asbahal-mulku lillah, walhamdu lillah',
    'We have reached the morning and the dominion belongs to Allah; all praise is for Allah.',
  ),
  Dua(
    'Evening Duas',
    'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ',
    'Amsayna wa amsal-mulku lillah, walhamdu lillah',
    'We have reached the evening and the dominion belongs to Allah; all praise is for Allah.',
  ),
  Dua(
    'Before Eating',
    'بِسْمِ اللهِ وَعَلَى بَرَكَةِ اللهِ',
    "Bismillahi wa 'ala barakatillah",
    'In the name of Allah and with the blessings of Allah.',
  ),
  Dua(
    'Travel Dua',
    'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنقَلِبُونَ',
    "Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin, wa inna ila rabbina lamunqalibun",
    'Glory to Him who has subjected this to us, and we could not have done it ourselves; to our Lord we shall return.',
  ),
  Dua(
    'Before Sleeping',
    'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    'Bismika Allahumma amutu wa ahya',
    'In Your name, O Allah, I die and I live.',
  ),
];
