import 'package:flutter/material.dart';
import '../core/session_store.dart';
import '../widgets.dart';
import 'auth.dart';

const _kBrandGreen = Color(0xFF0E6B3A);
const _kBrandDark = Color(0xFF084B28);
const _kAccentGold = Color(0xFFD4AF37);
const _kSkyTop = Color(0xFF283A7A);
const _kSunsetMid = Color(0xFFE38E63);
const _kSplashHeroImg =
    'https://images.unsplash.com/photo-1584551246679-0daf3d275d0f?auto=format&fit=crop&w=1100&q=80';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _pc = PageController();
  int _page = 0;

  static const _pages = [
    (
      'Your Masjid,\nYour Community,\nOne Platform',
      'Stay connected with nearby Masjids, support your community and be part of positive change.',
    ),
    (
      'Find & Follow\nNearby Masjids',
      'Get prayer timings, announcements and updates from your masjid.',
    ),
    (
      'Donate with\nTrust & Ease',
      'Chanda, Zakat, Sadaqah or monthly AutoPay support via UPI.',
    ),
    (
      'Learn Quran\nOnline',
      'Para by Para, Tajweed and live classes with qualified Ustaz.',
    ),
  ];

  Future<void> _go() async {
    await SessionStore.instance.setOnboardingDone(true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_kSkyTop, _kSunsetMid, Color(0xFFF3F7F5)],
            stops: [0.0, 0.48, 0.92],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: _kAccentGold.withValues(alpha: 0.55),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Column(
                  children: [
                    Logo(size: 28, stacked: true),
                    SizedBox(height: 2),
                    Text(
                      'Masjids • Community • Ummah',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _kBrandDark.withValues(alpha: 0.26),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(26),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  _kSplashHeroImg,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const SizedBox.shrink(),
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        _kSkyTop.withValues(alpha: 0.28),
                                        _kBrandDark.withValues(alpha: 0.90),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    PageView.builder(
                      controller: _pc,
                      itemCount: _pages.length,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.fromLTRB(34, 0, 34, 28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _kAccentGold.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                '0${i + 1} / 0${_pages.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                            Text(
                              _pages[i].$1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 31,
                                fontWeight: FontWeight.w900,
                                height: 1.12,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _pages[i].$2,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Feat(
                      Icons.mosque,
                      'Find\nMasjids',
                      active: _page == 1,
                      onTap: () => _pc.animateToPage(
                        1,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      ),
                    ),
                    _Feat(
                      Icons.volunteer_activism,
                      'Donate\n& Support',
                      active: _page == 2,
                      onTap: () => _pc.animateToPage(
                        2,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      ),
                    ),
                    _Feat(
                      Icons.event,
                      'Events &\nPrograms',
                      active: _page == 0,
                      onTap: () => _pc.animateToPage(
                        0,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      ),
                    ),
                    _Feat(
                      Icons.groups,
                      'Community\nHelp',
                      active: _page == 3,
                      onTap: () => _pc.animateToPage(
                        3,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3.5),
                      width: i == _page ? 24 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _page ? _kBrandGreen : Colors.black26,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 2),
                child: Container(
                  height: 54,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_kBrandGreen, _kBrandDark],
                    ),
                    borderRadius: BorderRadius.circular(27),
                    boxShadow: [
                      BoxShadow(
                        color: _kBrandDark.withValues(alpha: 0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(27),
                      ),
                    ),
                    onPressed: () {
                      if (_page == _pages.length - 1) {
                        _go();
                      } else {
                        _pc.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                    child: Text(
                      _page == _pages.length - 1 ? 'Get Started  →' : 'Next  →',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: _go,
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: Color(0xFF1A221E),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Skyline(height: 46, color: Color(0x33084B28)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Feat extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Feat(
    this.icon,
    this.label, {
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFEAF5EF), Color(0xFFD6ECE0)],
                )
              : null,
          color: active ? null : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: active ? _kBrandGreen : const Color(0xFFE0EAE4),
            width: active ? 1.6 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: active
                  ? _kBrandGreen.withValues(alpha: 0.16)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: _kBrandGreen, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A221E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
