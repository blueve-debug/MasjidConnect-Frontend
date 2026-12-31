import 'package:flutter/widgets.dart';
import '../core/session_store.dart';

class AppStrings {
  AppStrings._();

  static const supportedLanguages = ['English', 'Hindi', 'Urdu', 'Arabic'];

  static bool isRtl(String lang) => lang == 'Urdu' || lang == 'Arabic';

  static String get currentLang => SessionStore.instance.language;

  static String tr(String key, [String? lang]) {
    final l = lang ?? currentLang;
    final table = _translations[l] ?? _translations['English']!;
    return table[key] ?? _translations['English']![key] ?? key;
  }

  static String of(BuildContext context, String key) {
    return tr(key, SessionStore.instance.language);
  }

  static const Map<String, Map<String, String>> _translations = {
    'English': {
      'home': 'Home',
      'masjids': 'Masjids',
      'donate': 'Donate',
      'community': 'Community',
      'profile': 'Profile',
      'prayer_timings': 'Prayer Timings',
      'learn_quran': 'Learn Quran',
      'courses': 'Courses',
      'settings': 'Settings',
      'notifications': 'Notifications',
      'language': 'Language',
      'select_language': 'Select App Language',
      'help_support': 'Help & Support',
      'raise_request': 'Raise a Request / Report',
      'describe_issue': 'Describe your issue or feedback...',
      'submit': 'Submit',
      'cancel': 'Cancel',
      'request_sent': 'Submitted! Admin team will review it shortly.',
      'adhan_alerts': '5-Time Namaz Adhan Alerts (Allahu Akbar)',
      'test_adhan': 'Test Allahu Akbar Notification',
      'explore_masjids': 'Explore Masjids',
      'start_learning': 'Start Learning',
      'join_community': 'Join Community',
      'azaan_schedule': 'Azaan & Salah schedule',
      'notif_prefs': 'Notifications, Language & Adhan',
      'faq_contact': 'FAQs and direct support',
    },
    'Hindi': {
      'home': 'होम',
      'masjids': 'मस्जिदें',
      'donate': 'दान / ज़कात',
      'community': 'समुदाय',
      'profile': 'प्रोफ़ाइल',
      'prayer_timings': 'नमाज़ का समय',
      'learn_quran': 'क़ुरआन सीखें',
      'courses': 'कोर्स',
      'settings': 'सेटिंग्स',
      'notifications': 'सूचनाएं',
      'language': 'भाषा',
      'select_language': 'ऐप की भाषा चुनें',
      'help_support': 'मदद और सहायता',
      'raise_request': 'सहायता / रिपोर्ट भेजें',
      'describe_issue': 'अपनी समस्या या सुझाव लिखें...',
      'submit': 'भेजें',
      'cancel': 'रद्द करें',
      'request_sent': 'अनुरोध भेजा गया! एडमिन टीम जल्द ही समीक्षा करेगी।',
      'adhan_alerts': '5 वक़्त नमाज़ अज़ान अलर्ट (अल्लाहु अकबर)',
      'test_adhan': 'अल्लाहु अकबर अलर्ट टेस्ट करें',
      'explore_masjids': 'मस्जिदें देखें',
      'start_learning': 'सीखना शुरू करें',
      'join_community': 'समुदाय से जुड़ें',
      'azaan_schedule': 'अज़ान और नमाज़ का समय',
      'notif_prefs': 'सूचनाएं, भाषा और अज़ान',
      'faq_contact': 'सवाल-जवाब और सीधी सहायता',
    },
    'Urdu': {
      'home': 'ہوم',
      'masjids': 'مساجد',
      'donate': 'عطیات / زکوٰۃ',
      'community': 'کمیونٹی',
      'profile': 'پروفائل',
      'prayer_timings': 'نماز کے اوقات',
      'learn_quran': 'قرآن سیکھیں',
      'courses': 'کورسز',
      'settings': 'ترتیبات',
      'notifications': 'اطلاعات',
      'language': 'زبان',
      'select_language': 'ایپ کی زبان منتخب کریں',
      'help_support': 'مدد اور سپورٹ',
      'raise_request': 'درخواست یا رپورٹ بھیجیں',
      'describe_issue': 'اپنا مسئلہ یا پیغام لکھیں...',
      'submit': 'بھیجیں',
      'cancel': 'منسوخ کریں',
      'request_sent': 'درخواست موصول ہو گئی! ایڈمن ٹیم جلد جائزہ لے گی۔',
      'adhan_alerts': 'پانچ وقت نماز اذان الرٹ (اللہ اکبر)',
      'test_adhan': 'اللہ اکبر الرٹ ٹیسٹ کریں',
      'explore_masjids': 'مساجد دیکھیں',
      'start_learning': 'سیکھنا شروع کریں',
      'join_community': 'کمیونٹی میں شامل ہوں',
      'azaan_schedule': 'اذان اور نماز کا شیڈول',
      'notif_prefs': 'اطلاعات، زبان اور اذان',
      'faq_contact': 'سوالات اور براہِ راست مدد',
    },
    'Arabic': {
      'home': 'الرئيسية',
      'masjids': 'المساجد',
      'donate': 'التبرع',
      'community': 'المجتمع',
      'profile': 'الملف الشخصي',
      'prayer_timings': 'أوقات الصلاة',
      'learn_quran': 'تعلم القرآن',
      'courses': 'الدورات',
      'settings': 'الإعدادات',
      'notifications': 'الإشعارات',
      'language': 'اللغة',
      'select_language': 'اختر لغة التطبيق',
      'help_support': 'المساعدة والدعم',
      'raise_request': 'إرسال طلب أو بلاغ',
      'describe_issue': 'اكتب مشكلتك أو ملاحظاتك...',
      'submit': 'إرسال',
      'cancel': 'إلغاء',
      'request_sent': 'تم الإرسال! سيقوم فريق الإدارة بالمراجعة قريباً.',
      'adhan_alerts': 'تنبيهات الأذان للصلوات الخمس (الله أكبر)',
      'test_adhan': 'تجربة تنبيه الله أكبر',
      'explore_masjids': 'استكشف المساجد',
      'start_learning': 'ابدأ التعلم',
      'join_community': 'انضم للمجتمع',
      'azaan_schedule': 'جدول الأذان والصلاة',
      'notif_prefs': 'الإشعارات واللغة والأذان',
      'faq_contact': 'الأسئلة الشائعة والدعم المباشر',
    },
  };
}
