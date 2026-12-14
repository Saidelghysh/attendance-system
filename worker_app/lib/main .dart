import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart' as intl;
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_config.dart';

const kPrimary = Color(0xFF00796B);
const kDark = Color(0xFF004D40);
const kBg = Color(0xFFF2F5F7);

final ValueNotifier<String> langNotifier = ValueNotifier<String>('ar');
const _langNames = {'ar': 'العربية', 'en': 'English', 'hi': 'हिन्दी'};

const Map<String, Map<String, String>> _tr = {
  'ar': {
    'app_title': 'الحضور والانصراف',
    'login_sub': 'سجّل دخولك للمتابعة',
    'emp_code': 'كود الموظف',
    'password': 'الرقم السري',
    'login': 'دخول',
    'bio_login': 'الدخول بالبصمة',
    'bio_title': 'الدخول بالبصمة',
    'need_creds': 'اكتب كود الموظف والرقم السري',
    'bio_login_reason': 'سجّل دخولك بالبصمة',
    'unlock_reason': 'افتح التطبيق بالبصمة',
    'locked': 'التطبيق مقفل',
    'unlock': 'فتح بالبصمة',
    'logout': 'تسجيل خروج',
    'err_network': 'تعذر الاتصال، تأكد من الإنترنت',
    'err_many': 'محاولات كثيرة، حاول بعد قليل',
    'err_disabled': 'الحساب موقوف، راجع المكتب',
    'err_config': 'إعدادات التطبيق غير مكتملة، راجع المكتب',
    'err_creds': 'الكود أو الرقم السري غير صحيح',
    'err_login': 'تعذر تسجيل الدخول، حاول مرة أخرى',
    'fatal_none': 'حسابك غير مسجل. راجع المكتب.',
    'fatal_inactive': 'حسابك موقوف. راجع المكتب.',
    'fatal_device': 'حسابك مربوط بموبايل آخر. راجع المكتب لفك الربط.',
    'fatal_load': 'تعذر تحميل البيانات، تأكد من الإنترنت',
    'bio_ask': 'تحب تفعّل الدخول بالبصمة بدل كتابة الرقم السري كل مرة؟',
    'later': 'لاحقًا',
    'enable': 'تفعيل',
    'bio_unsupported': 'الجهاز لا يدعم البصمة',
    'bio_confirm_reason': 'تأكيد تفعيل الدخول بالبصمة',
    'not_enabled': 'لم يتم التفعيل',
    'bio_enabled': 'تم تفعيل الدخول بالبصمة ✅',
    'confirm_pw': 'تأكيد الرقم السري',
    'cancel': 'إلغاء',
    'continue': 'متابعة',
    'wrong_pw': 'الرقم السري غير صحيح',
    'bio_sub': 'فتح التطبيق وتسجيل الدخول بالبصمة',
    'bio_disabled': 'تم إيقاف الدخول بالبصمة',
    'loc_permission': 'لازم تسمح بالوصول للموقع',
    'gps_on': 'شغّل الـ GPS',
    'mock_loc': 'تم رفض التسجيل: موقع وهمي',
    'reason_in': 'تأكيد الحضور',
    'reason_out': 'تأكيد الانصراف',
    'bio_failed': 'فشل التحقق بالبصمة',
    'done_in': 'تم تسجيل الحضور ✅',
    'done_out': 'تم تسجيل الانصراف ✅',
    'generic_err': 'حدث خطأ، حاول مرة أخرى',
    'welcome': 'مرحبًا',
    'present_since': 'حاضر منذ',
    'not_in': 'لم تسجّل حضور بعد',
    'btn_out': 'تسجيل انصراف',
    'btn_in': 'تسجيل حضور',
    'in': 'حضور',
    'out': 'انصراف',
    'first_in': 'أول حضور',
    'last_out': 'آخر انصراف',
    'hours_today': 'ساعات اليوم',
    'history': 'السجل',
    'no_records': 'لا توجد سجلات بعد',
    'hrs': 'س',
    'mins': 'د',
    'update_title': 'تحديث جديد',
    'update_body': 'يوجد إصدار جديد من التطبيق. اضغط تحديث لتنزيله داخل التطبيق، ثم أكّد التثبيت.',
    'update_now': 'تحديث الآن',
    'about_title': 'حول التطبيق',
    'signature': 'تطوير: سعيد الغايش © 2026',
    'absent_days': 'أيام الغياب هذا الشهر',
    'absent_note': 'حتى أمس • الجمعة إجازة',
    'update_check': 'فحص التحديثات',
    'update_latest': 'أنت على آخر إصدار ✅',
    'update_check_failed': 'تعذر فحص التحديث، تأكد من الإنترنت',
    'downloading': 'جاري تنزيل التحديث...',
    'update_download_failed': 'تعذر تنزيل التحديث، سيتم فتحه عبر المتصفح',
    'allow_install':
        'اسمح للتطبيق بتثبيت التحديثات ثم ارجع واضغط تحديث مرة أخرى',
    'version': 'الإصدار',
  },
  'en': {
    'app_title': 'Attendance',
    'login_sub': 'Sign in to continue',
    'emp_code': 'Employee code',
    'password': 'Password',
    'login': 'Sign in',
    'bio_login': 'Sign in with fingerprint',
    'bio_title': 'Fingerprint sign-in',
    'need_creds': 'Enter your employee code and password',
    'bio_login_reason': 'Sign in with your fingerprint',
    'unlock_reason': 'Unlock the app with your fingerprint',
    'locked': 'App locked',
    'unlock': 'Unlock',
    'logout': 'Sign out',
    'err_network': 'Connection failed. Check your internet.',
    'err_many': 'Too many attempts. Try again shortly.',
    'err_disabled': 'Account suspended. Contact the office.',
    'err_config': 'App setup is incomplete. Contact the office.',
    'err_creds': 'Wrong employee code or password',
    'err_login': 'Could not sign in. Try again.',
    'fatal_none': 'Your account is not registered. Contact the office.',
    'fatal_inactive': 'Your account is suspended. Contact the office.',
    'fatal_device':
        'Your account is linked to another phone. Ask the office to unlink it.',
    'fatal_load': 'Could not load data. Check your internet.',
    'bio_ask':
        'Enable fingerprint sign-in instead of typing your password each time?',
    'later': 'Later',
    'enable': 'Enable',
    'bio_unsupported': 'This device does not support fingerprint',
    'bio_confirm_reason': 'Confirm enabling fingerprint sign-in',
    'not_enabled': 'Not enabled',
    'bio_enabled': 'Fingerprint sign-in enabled ✅',
    'confirm_pw': 'Confirm password',
    'cancel': 'Cancel',
    'continue': 'Continue',
    'wrong_pw': 'Wrong password',
    'bio_sub': 'Unlock the app and sign in with fingerprint',
    'bio_disabled': 'Fingerprint sign-in turned off',
    'loc_permission': 'Please allow location access',
    'gps_on': 'Turn on GPS',
    'mock_loc': 'Rejected: fake location detected',
    'reason_in': 'Confirm check-in',
    'reason_out': 'Confirm check-out',
    'bio_failed': 'Fingerprint verification failed',
    'done_in': 'Checked in ✅',
    'done_out': 'Checked out ✅',
    'generic_err': 'Something went wrong. Try again.',
    'welcome': 'Welcome',
    'present_since': 'Checked in since',
    'not_in': 'You have not checked in yet',
    'btn_out': 'Check out',
    'btn_in': 'Check in',
    'in': 'Check-in',
    'out': 'Check-out',
    'first_in': 'First check-in',
    'last_out': 'Last check-out',
    'hours_today': 'Hours today',
    'history': 'History',
    'no_records': 'No records yet',
    'hrs': 'h',
    'mins': 'm',
    'update_title': 'Update available',
    'update_body': 'A new version is available. Tap Update to download it inside the app, then confirm the installation.',
    'update_now': 'Update now',
    'about_title': 'About',
    'signature': 'Developed by Said Elghysh © 2026',
    'absent_days': 'Absent days this month',
    'absent_note': 'Up to yesterday • Friday is off',
    'update_check': 'Check for updates',
    'update_latest': 'You are on the latest version ✅',
    'update_check_failed': 'Could not check for updates. Check your internet.',
    'downloading': 'Downloading update...',
    'update_download_failed':
        'Could not download the update. Opening it in the browser.',
    'allow_install':
        'Allow the app to install updates, then come back and tap Update again',
    'version': 'Version',
  },
  'hi': {
    'app_title': 'उपस्थिति',
    'login_sub': 'जारी रखने के लिए साइन इन करें',
    'emp_code': 'कर्मचारी कोड',
    'password': 'पासवर्ड',
    'login': 'साइन इन',
    'bio_login': 'फ़िंगरप्रिंट से साइन इन',
    'bio_title': 'फ़िंगरप्रिंट साइन इन',
    'need_creds': 'कर्मचारी कोड और पासवर्ड दर्ज करें',
    'bio_login_reason': 'फ़िंगरप्रिंट से साइन इन करें',
    'unlock_reason': 'फ़िंगरप्रिंट से ऐप खोलें',
    'locked': 'ऐप लॉक है',
    'unlock': 'अनलॉक करें',
    'logout': 'साइन आउट',
    'err_network': 'कनेक्शन विफल। इंटरनेट जाँचें।',
    'err_many': 'बहुत अधिक प्रयास। थोड़ी देर बाद पुनः प्रयास करें।',
    'err_disabled': 'खाता निलंबित है। कार्यालय से संपर्क करें।',
    'err_config': 'ऐप सेटअप अधूरा है। कार्यालय से संपर्क करें।',
    'err_creds': 'कर्मचारी कोड या पासवर्ड गलत है',
    'err_login': 'साइन इन नहीं हो सका। पुनः प्रयास करें।',
    'fatal_none': 'आपका खाता पंजीकृत नहीं है। कार्यालय से संपर्क करें।',
    'fatal_inactive': 'आपका खाता निलंबित है। कार्यालय से संपर्क करें।',
    'fatal_device': 'आपका खाता किसी अन्य फ़ोन से जुड़ा है। अनलिंक करने के लिए कार्यालय से कहें।',
    'fatal_load': 'डेटा लोड नहीं हो सका। इंटरनेट जाँचें।',
    'bio_ask': 'हर बार पासवर्ड डालने के बजाय फ़िंगरप्रिंट साइन इन चालू करें?',
    'later': 'बाद में',
    'enable': 'चालू करें',
    'bio_unsupported': 'यह डिवाइस फ़िंगरप्रिंट का समर्थन नहीं करता',
    'bio_confirm_reason': 'फ़िंगरप्रिंट साइन इन चालू करने की पुष्टि करें',
    'not_enabled': 'चालू नहीं हुआ',
    'bio_enabled': 'फ़िंगरप्रिंट साइन इन चालू हो गया ✅',
    'confirm_pw': 'पासवर्ड की पुष्टि करें',
    'cancel': 'रद्द करें',
    'continue': 'जारी रखें',
    'wrong_pw': 'पासवर्ड गलत है',
    'bio_sub': 'फ़िंगरप्रिंट से ऐप खोलें और साइन इन करें',
    'bio_disabled': 'फ़िंगरप्रिंट साइन इन बंद कर दिया गया',
    'loc_permission': 'कृपया स्थान की अनुमति दें',
    'gps_on': 'GPS चालू करें',
    'mock_loc': 'अस्वीकृत: नकली लोकेशन मिली',
    'reason_in': 'चेक-इन की पुष्टि करें',
    'reason_out': 'चेक-आउट की पुष्टि करें',
    'bio_failed': 'फ़िंगरप्रिंट सत्यापन विफल',
    'done_in': 'चेक-इन हो गया ✅',
    'done_out': 'चेक-आउट हो गया ✅',
    'generic_err': 'कुछ गलत हुआ। पुनः प्रयास करें।',
    'welcome': 'स्वागत है',
    'present_since': 'चेक-इन समय',
    'not_in': 'आपने अभी चेक-इन नहीं किया',
    'btn_out': 'चेक-आउट',
    'btn_in': 'चेक-इन',
    'in': 'चेक-इन',
    'out': 'चेक-आउट',
    'first_in': 'पहला चेक-इन',
    'last_out': 'अंतिम चेक-आउट',
    'hours_today': 'आज के घंटे',
    'history': 'इतिहास',
    'no_records': 'अभी कोई रिकॉर्ड नहीं',
    'hrs': 'घं',
    'mins': 'मि',
    'update_title': 'नया अपडेट उपलब्ध',
    'update_body': 'नया संस्करण उपलब्ध है। ऐप के अंदर डाउनलोड करने के लिए अपडेट दबाएँ, फिर इंस्टॉलेशन की पुष्टि करें।',
    'update_now': 'अभी अपडेट करें',
    'about_title': 'ऐप के बारे में',
    'signature': 'Developed by Said Elghysh © 2026',
    'absent_days': 'इस महीने अनुपस्थिति के दिन',
    'absent_note': 'कल तक • शुक्रवार अवकाश',
    'update_check': 'अपडेट जाँचें',
    'update_latest': 'आप नवीनतम संस्करण पर हैं ✅',
    'update_check_failed': 'अपडेट जाँच नहीं हो सकी। इंटरनेट जाँचें।',
    'downloading': 'अपडेट डाउनलोड हो रहा है...',
    'update_download_failed':
        'अपडेट डाउनलोड नहीं हो सका। ब्राउज़र में खोला जा रहा है।',
    'allow_install':
        'ऐप को अपडेट इंस्टॉल करने की अनुमति दें, फिर लौटकर अपडेट फिर से दबाएँ',
    'version': 'संस्करण',
  },
};

const _dayNames = {
  'ar': [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ],
  'en': [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ],
  'hi': [
    'सोमवार',
    'मंगलवार',
    'बुधवार',
    'गुरुवार',
    'शुक्रवार',
    'शनिवार',
    'रविवार',
  ],
};

String t(String k) => _tr[langNotifier.value]?[k] ?? _tr['ar']![k] ?? k;
String dayName(int weekday) =>
    (_dayNames[langNotifier.value] ?? _dayNames['ar']!)[weekday - 1];

Future<void> setLang(String code) async {
  langNotifier.value = code;
  final p = await SharedPreferences.getInstance();
  await p.setString('lang', code);
}

class LangMenu extends StatelessWidget {
  const LangMenu({super.key});
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    icon: const Icon(Icons.language, color: Colors.white),
    onSelected: setLang,
    itemBuilder: (c) => [
      for (final e in _langNames.entries)
        PopupMenuItem<String>(
          value: e.key,
          child: Row(
            children: [
              Expanded(child: Text(e.value)),
              if (langNotifier.value == e.key)
                const Icon(Icons.check, size: 18),
            ],
          ),
        ),
    ],
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  final prefs = await SharedPreferences.getInstance();
  langNotifier.value = prefs.getString('lang') ?? 'ar';
  runApp(const App());
}

/// بيانات تسجيل الدخول المؤقتة لعرض تفعيل البصمة بعد أول دخول
List<String>? _pending;

final ButtonStyle bigStyle = FilledButton.styleFrom(
  minimumSize: const Size.fromHeight(54),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
);

InputDecoration deco(String label, IconData icon, {Widget? suffix}) =>
    InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF1F4F6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );

String authErr(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'network-request-failed':
        return t('err_network');
      case 'too-many-requests':
        return t('err_many');
      case 'user-disabled':
        return t('err_disabled');
      case 'operation-not-allowed':
      case 'invalid-api-key':
        return t('err_config');
      default:
        return t('err_creds');
    }
  }
  return t('err_login');
}

Future<void> signIn(String code, String pass) =>
    FirebaseAuth.instance.signInWithEmailAndPassword(
      email: '${code.trim().toLowerCase()}@$emailDomain',
      password: pass,
    );

/// الدخول والقفل بالبصمة
class Bio {
  static const _s = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static final _auth = LocalAuthentication();

  static Future<bool> supported() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  static Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }

  static Future<bool> enabled() async {
    try {
      return (await _s.read(key: 'bio')) == '1';
    } catch (_) {
      return false;
    }
  }

  static Future<void> save(String code, String pass) async {
    await _s.write(key: 'bio', value: '1');
    await _s.write(key: 'code', value: code);
    await _s.write(key: 'pass', value: pass);
  }

  static Future<List<String>?> creds() async {
    try {
      if (!await enabled()) return null;
      final c = await _s.read(key: 'code');
      final p = await _s.read(key: 'pass');
      if (c == null || p == null) return null;
      return [c, p];
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    try {
      await _s.deleteAll();
    } catch (_) {}
  }
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: langNotifier,
    builder: (context, lang, _) => MaterialApp(
      title: t('app_title'),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        scaffoldBackgroundColor: kBg,
      ),
      builder: (c, w) => Directionality(
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: w!,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (c, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return s.data == null ? LoginPage() : LockGate(child: HomePage());
        },
      ),
    ),
  );
}

/// رقم النسخة (يتحدد وقت البناء من GitHub) ورابط ملف النسخة الأحدث
const int kBuild = int.fromEnvironment('BUILD_NUMBER', defaultValue: 0);
const String kVersionUrl =
    'https://github.com/Saidelghysh/attendance-system/releases/download/latest/version.json';
const MethodChannel _updaterChannel = MethodChannel('app/updater');

Future<bool> openUrl(String url) async {
  try {
    return await _updaterChannel.invokeMethod<bool>('open', {'url': url}) ??
        false;
  } catch (_) {
    return false;
  }
}

/// تنزيل ملف التحديث داخل التطبيق مع نسبة التقدم
Future<String?> downloadApk(
  String url,
  void Function(double) onProgress,
) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final req = await client.getUrl(Uri.parse(url));
    final res = await req.close();
    if (res.statusCode != 200) return null;
    final total = res.contentLength;
    final file = File('${Directory.systemTemp.path}/attendance-update.apk');
    final sink = file.openWrite();
    var got = 0;
    await for (final chunk in res) {
      sink.add(chunk);
      got += chunk.length;
      if (total > 0) onProgress(got / total);
    }
    await sink.close();
    return file.path;
  } catch (_) {
    return null;
  } finally {
    client.close();
  }
}

/// فتح شاشة التثبيت الخاصة بالنظام للملف المنزَّل: ok / permission / error
Future<String> installApk(String path) async {
  try {
    return await _updaterChannel.invokeMethod<String>('install', {
          'path': path,
        }) ??
        'error';
  } catch (_) {
    return 'error';
  }
}

/// تحويل الإحداثيات لعنوان مقروء (OpenStreetMap) بدون أي مكتبة إضافية
Future<String> reverseGeocode(double lat, double lng) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  try {
    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse?format=jsonv2&zoom=18&accept-language=ar&lat=$lat&lon=$lng',
    );
    final req = await client.getUrl(uri);
    req.headers.set('User-Agent', 'AttendanceApp/1.0');
    final res = await req.close().timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return '';
    final body = await res.transform(utf8.decoder).join();
    final j = jsonDecode(body) as Map<String, dynamic>;
    final a = (j['address'] as Map?)?.cast<String, dynamic>() ?? {};
    final parts = <String>[];
    for (final k in [
      'road',
      'neighbourhood',
      'suburb',
      'city',
      'town',
      'village',
    ]) {
      final v = '${a[k] ?? ''}'.trim();
      if (v.isNotEmpty && !parts.contains(v)) parts.add(v);
      if (parts.length >= 3) break;
    }
    if (parts.isNotEmpty) return parts.join('، ');
    return '${j['display_name'] ?? ''}'.trim();
  } catch (_) {
    return '';
  } finally {
    client.close();
  }
}

/// ---------------- شاشة الدخول ----------------
bool _autoBioTried = false;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final code = TextEditingController();
  final pass = TextEditingController();
  bool busy = false;
  bool hide = true;
  String? err;
  List<String>? bioCreds;

  @override
  void initState() {
    super.initState();
    loadBio();
  }

  Future<void> loadBio() async {
    final c = await Bio.creds();
    if (!mounted) return;
    setState(() => bioCreds = c);
    if (c != null && !_autoBioTried) {
      _autoBioTried = true;
      bioLogin();
    }
  }

  Future<void> login() async {
    if (code.text.trim().isEmpty || pass.text.isEmpty) {
      setState(() => err = t('need_creds'));
      return;
    }
    setState(() {
      busy = true;
      err = null;
    });
    try {
      await signIn(code.text, pass.text);
      _pending = [code.text.trim().toLowerCase(), pass.text];
    } catch (e) {
      err = authErr(e);
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> bioLogin() async {
    final c = bioCreds;
    if (c == null) return;
    if (!await Bio.authenticate(t('bio_login_reason'))) return;
    setState(() {
      busy = true;
      err = null;
    });
    try {
      await signIn(c[0], c[1]);
    } catch (e) {
      err = authErr(e);
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                height: 300,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [kDark, kPrimary],
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(40),
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: const BoxDecoration(
                          color: Color(0x33FFFFFF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.fingerprint,
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        t('app_title'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t('login_sub'),
                        style: TextStyle(color: Color(0xCCFFFFFF)),
                      ),
                    ],
                  ),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -40),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: code,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        decoration: deco(t('emp_code'), Icons.badge_outlined),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: pass,
                        obscureText: hide,
                        onSubmitted: (_) => login(),
                        decoration: deco(
                          t('password'),
                          Icons.lock_outline,
                          suffix: IconButton(
                            icon: Icon(
                              hide
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(() => hide = !hide),
                          ),
                        ),
                      ),
                      if (err != null)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(top: 14),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            err!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFFB71C1C)),
                          ),
                        ),
                      const SizedBox(height: 20),
                      FilledButton(
                        style: bigStyle,
                        onPressed: busy ? null : login,
                        child: busy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(t('login')),
                      ),
                      if (bioCreds != null) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: busy ? null : bioLogin,
                          icon: const Icon(Icons.fingerprint),
                          label: Text(t('bio_login')),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -24),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    t('signature'),
                    style: const TextStyle(
                      color: Color(0xFF90A4AE),
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          top: 0,
          end: 4,
          child: SafeArea(child: LangMenu()),
        ),
      ],
    ),
  );
}

/// ---------------- قفل التطبيق بالبصمة ----------------
class LockGate extends StatefulWidget {
  final Widget child;
  const LockGate({super.key, required this.child});
  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  bool locked = false;
  bool ready = false;
  DateTime? pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> init() async {
    final on = await Bio.enabled();
    if (!mounted) return;
    setState(() {
      locked = on;
      ready = true;
    });
    if (on) unlock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    onState(state);
  }

  Future<void> onState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused) pausedAt = DateTime.now();
    if (state == AppLifecycleState.resumed && pausedAt != null) {
      final away = DateTime.now().difference(pausedAt!);
      pausedAt = null;
      if (away.inSeconds > 60 && await Bio.enabled() && mounted) {
        setState(() => locked = true);
        unlock();
      }
    }
  }

  Future<void> unlock() async {
    final ok = await Bio.authenticate(t('unlock_reason'));
    if (ok && mounted) setState(() => locked = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Stack(
      children: [
        widget.child,
        if (locked)
          Positioned.fill(
            child: Material(
              color: kDark,
              child: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 72,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        t('locked'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 28),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: kDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 16,
                          ),
                        ),
                        onPressed: unlock,
                        icon: const Icon(Icons.fingerprint),
                        label: Text(t('unlock')),
                      ),
                      TextButton(
                        onPressed: () => FirebaseAuth.instance.signOut(),
                        child: Text(
                          t('logout'),
                          style: TextStyle(color: Color(0xCCFFFFFF)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// ---------------- ساعة حيّة ----------------
class LiveClock extends StatefulWidget {
  const LiveClock({super.key});
  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  Timer? t;
  DateTime now = DateTime.now();

  @override
  void initState() {
    super.initState();
    t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => now = DateTime.now());
    });
  }

  @override
  void dispose() {
    t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(
    intl.DateFormat('HH:mm:ss').format(now),
    textDirection: TextDirection.ltr,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 44,
      fontWeight: FontWeight.w300,
      letterSpacing: 2,
    ),
  );
}

String dayLabel(DateTime d) =>
    '${dayName(d.weekday)}  ${intl.DateFormat('yyyy/MM/dd').format(d)}';
String hm(DateTime? d) =>
    d == null ? '--:--' : intl.DateFormat('HH:mm').format(d.toLocal());
String dur(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  return h.toString() + t('hrs') + ' ' + m.toString() + t('mins');
}

/// عدد أيام الغياب في الشهر الحالي حتى أمس، بدون الجمعة (الإجازة الأسبوعية)
/// اليوم الذي لم يسجّل فيه العامل حضور يُحسب غيابًا.
int absentDays({
  required Iterable<DateTime> inTimes,
  required DateTime now,
  DateTime? since,
}) {
  final monthStart = DateTime(now.year, now.month, 1);
  var day = monthStart;
  if (since != null) {
    final s0 = DateTime(since.year, since.month, since.day);
    if (s0.isAfter(monthStart)) day = s0;
  }
  final present = <String>{
    for (final t in inTimes) '${t.year}-${t.month}-${t.day}',
  };
  final today = DateTime(now.year, now.month, now.day);
  var n = 0;
  while (day.isBefore(today)) {
    if (day.weekday != DateTime.friday &&
        !present.contains('${day.year}-${day.month}-${day.day}')) {
      n++;
    }
    day = DateTime(day.year, day.month, day.day + 1);
  }
  return n;
}

/// ---------------- الشاشة الرئيسية ----------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final db = FirebaseFirestore.instance;
  final uid = FirebaseAuth.instance.currentUser!.uid;
  Map<String, dynamic>? emp;
  String deviceId = '';
  int absent = 0;
  String? fatal;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    init();
  }

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      deviceId =
          prefs.getString('deviceId') ??
          '${DateTime.now().microsecondsSinceEpoch}-$uid';
      await prefs.setString('deviceId', deviceId);

      final ref = db.collection('employees').doc(uid);
      var d = (await ref.get()).data();
      if (d == null) {
        fatal = t('fatal_none');
      } else if (d['active'] != true) {
        fatal = t('fatal_inactive');
      } else if ((d['deviceId'] ?? '') == '') {
        await ref.update({'deviceId': deviceId});
        d['deviceId'] = deviceId;
      } else if (d['deviceId'] != deviceId) {
        fatal = t('fatal_device');
      }
      emp = d;
    } catch (_) {
      fatal = t('fatal_load');
    }
    if (mounted) setState(() {});
    if (fatal == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => offerBio());
      checkUpdate();
    }
  }

  DateTime? lastUpdateCheck;

  Future<void> checkUpdate({bool manual = false}) async {
    if (kBuild == 0) {
      if (manual) msg(t('update_latest'));
      return;
    }
    lastUpdateCheck = DateTime.now();
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(
        Uri.parse('$kVersionUrl?t=${DateTime.now().millisecondsSinceEpoch}'),
      );
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        if (manual) msg(t('update_check_failed'));
        return;
      }
      final j = jsonDecode(
        await res.transform(utf8.decoder).join(),
      ) as Map<String, dynamic>;
      final remote = (j['build'] as num).toInt();
      final apk = '${j['apk'] ?? ''}';
      if (!mounted) return;
      if (remote <= kBuild || apk.isEmpty) {
        if (manual) msg(t('update_latest'));
        return;
      }
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(t('update_title')),
          content: Text(t('update_body')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(t('later')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(t('update_now')),
            ),
          ],
        ),
      );
      if (yes == true) await installUpdate(apk);
    } catch (_) {
      if (manual && mounted) msg(t('update_check_failed'));
    } finally {
      client.close();
    }
  }

  Future<void> installUpdate(String url) async {
    final progress = ValueNotifier<double>(0);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(t('downloading')),
          content: ValueListenableBuilder<double>(
            valueListenable: progress,
            builder: (c, v, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: v > 0 ? v : null),
                const SizedBox(height: 12),
                Text('${(v * 100).round()}%'),
              ],
            ),
          ),
        ),
      ),
    );
    final path = await downloadApk(url, (v) => progress.value = v);
    if (mounted) Navigator.of(context, rootNavigator: true).pop();
    if (path == null) {
      msg(t('update_download_failed'));
      await openUrl(url);
      return;
    }
    final r = await installApk(path);
    if (r == 'permission') {
      msg(t('allow_install'));
    } else if (r != 'ok') {
      await openUrl(url);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && fatal == null && emp != null) {
      final last = lastUpdateCheck;
      if (last == null || DateTime.now().difference(last).inMinutes >= 30) {
        checkUpdate();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void msg(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> offerBio() async {
    final p = _pending;
    _pending = null;
    if (p == null || !mounted) return;
    if (!await Bio.supported() || await Bio.enabled()) return;
    if (!mounted) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t('bio_title')),
        content: Text(t('bio_ask')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(t('later')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(t('enable')),
          ),
        ],
      ),
    );
    if (yes == true) await enableBio(p[0], p[1]);
  }

  Future<void> enableBio(String code, String pass) async {
    if (!await Bio.supported()) {
      msg(t('bio_unsupported'));
      return;
    }
    if (!await Bio.authenticate(t('bio_confirm_reason'))) {
      msg(t('not_enabled'));
      return;
    }
    await Bio.save(code, pass);
    msg(t('bio_enabled'));
  }

  Future<void> askPassAndEnable() async {
    final c = TextEditingController();
    final pw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('confirm_pw')),
        content: TextField(
          controller: c,
          obscureText: true,
          decoration: InputDecoration(labelText: t('password')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text),
            child: Text(t('continue')),
          ),
        ],
      ),
    );
    if (pw == null || pw.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser!;
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: pw),
      );
    } on FirebaseAuthException {
      msg(t('wrong_pw'));
      return;
    }
    await enableBio('${emp?['code'] ?? ''}', pw);
  }

  void settings() {
    showModalBottomSheet(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FutureBuilder<bool>(
                future: Bio.enabled(),
                builder: (c, s) => SwitchListTile(
                  secondary: const Icon(Icons.fingerprint),
                  title: Text(t('bio_title')),
                  subtitle: Text(t('bio_sub')),
                  value: s.data ?? false,
                  onChanged: (v) async {
                    if (v) {
                      Navigator.pop(c);
                      await askPassAndEnable();
                    } else {
                      await Bio.clear();
                      set(() {});
                      msg(t('bio_disabled'));
                    }
                  },
                ),
              ),
              ListTile(
                leading: const Icon(Icons.system_update),
                title: Text(t('update_check')),
                onTap: () {
                  Navigator.pop(c);
                  checkUpdate(manual: true);
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                isThreeLine: true,
                title: Text(t('about_title')),
                subtitle: Text(
                  '${t('version')} 1.0 (${kBuild == 0 ? 'dev' : kBuild})\n${t('signature')}',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: Text(t('logout')),
                onTap: () {
                  Navigator.pop(c);
                  FirebaseAuth.instance.signOut();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> record(String type) async {
    setState(() => busy = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return msg(t('loc_permission'));
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        return msg(t('gps_on'));
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (pos.isMocked) return msg(t('mock_loc'));

      final auth = LocalAuthentication();
      bool verified = false;
      if (await auth.isDeviceSupported()) {
        verified = await auth.authenticate(
          localizedReason:
              '${type == 'in' ? t('reason_in') : t('reason_out')}\n${t('absent_days')}: $absent',
        );
        if (!verified) return msg(t('bio_failed'));
      }

      // العنوان بالاسم (شارع / منطقة / مدينة) من الإحداثيات
      String address = await reverseGeocode(pos.latitude, pos.longitude);

      // تحديد المكان تلقائيًا: أقرب موقع معروف، وإلا يتسجل موقع جديد
      final siteSnap = await db.collection('sites').get();
      QueryDocumentSnapshot<Map<String, dynamic>>? best;
      double bestDist = double.infinity;
      for (final s in siteSnap.docs) {
        final sd = s.data();
        if (sd['lat'] == null || sd['lng'] == null) continue;
        final dist = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          sd['lat'] * 1.0,
          sd['lng'] * 1.0,
        );
        if (dist < bestDist) {
          bestDist = dist;
          best = s;
        }
      }
      String siteId;
      String siteName;
      if (best != null && bestDist <= ((best.data()['radius'] ?? 150) * 1.0)) {
        siteId = best.id;
        siteName = '${best.data()['name'] ?? ''}';
      } else {
        siteName = address.isNotEmpty
            ? (address.length > 80 ? address.substring(0, 80) : address)
            : 'موقع جديد ${siteSnap.docs.length + 1}';
        final ref = await db.collection('sites').add({
          'name': siteName,
          'lat': pos.latitude,
          'lng': pos.longitude,
          'radius': 150,
          'auto': true,
          'createdBy': uid,
        });
        siteId = ref.id;
        bestDist = 0;
      }

      await db.collection('attendance').add({
        'employeeId': uid,
        'employeeName': emp!['name'],
        'deviceId': deviceId,
        'type': type,
        'serverTime': FieldValue.serverTimestamp(),
        'siteId': siteId,
        'siteName': siteName,
        'address': address,
        'lat': pos.latitude,
        'lng': pos.longitude,
        'distance': bestDist.round(),
        'verified': verified,
        'source': 'app',
      });
      msg(
        '${type == 'in' ? t('done_in') : t('done_out')}  •  ${t('absent_days')}: $absent',
      );
    } catch (e) {
      msg(t('generic_err'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget header({required bool isIn, String? since, String? site}) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [kDark, kPrimary],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('welcome'),
                        style: TextStyle(color: Color(0xCCFFFFFF)),
                      ),
                      Text(
                        '${emp!['name'] ?? ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                LangMenu(),
                IconButton(
                  onPressed: settings,
                  icon: const Icon(
                    Icons.settings_outlined,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const LiveClock(),
            const SizedBox(height: 4),
            Text(
              dayLabel(DateTime.now()),
              style: const TextStyle(color: Color(0xCCFFFFFF)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0x26FFFFFF),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.circle,
                    size: 12,
                    color: isIn ? const Color(0xFF69F0AE) : Colors.orangeAccent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isIn
                        ? '${t('present_since')} $since${(site ?? '').isEmpty ? '' : ' • $site'}'
                        : t('not_in'),
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget actionButton(bool isIn) {
    final color = isIn ? const Color(0xFFE65100) : const Color(0xFF2E7D32);
    return Material(
      color: color,
      shape: const CircleBorder(),
      elevation: 10,
      shadowColor: color,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: busy ? null : () => record(isIn ? 'out' : 'in'),
        child: SizedBox(
          width: 190,
          height: 190,
          child: Center(
            child: busy
                ? const CircularProgressIndicator(color: Colors.white)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isIn ? Icons.logout : Icons.fingerprint,
                        size: 66,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isIn ? t('btn_out') : t('btn_in'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget absenceCard() {
    final bad = absent > 0;
    final color = bad ? const Color(0xFFC62828) : const Color(0xFF2E7D32);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bad ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.event_busy, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('absent_days'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  t('absent_note'),
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          Text(
            '$absent',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget stat(IconData icon, String label, String value) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: kPrimary, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (fatal != null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.info_outline, size: 64, color: kPrimary),
                  const SizedBox(height: 16),
                  Text(
                    fatal!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () => FirebaseAuth.instance.signOut(),
                    child: Text(t('logout')),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (emp == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection('attendance')
            .where('employeeId', isEqualTo: uid)
            .snapshots(),
        builder: (c, s) {
          final docs = [...(s.data?.docs ?? [])];
          DateTime tOf(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              (d['serverTime'] as Timestamp?)?.toDate().toLocal() ??
              DateTime.now();
          docs.sort((a, b) => tOf(b).compareTo(tOf(a)));
          absent = absentDays(
            inTimes: docs.where((d) => d['type'] == 'in').map((d) => tOf(d)),
            now: DateTime.now(),
            since: (emp?['createdAt'] as Timestamp?)?.toDate().toLocal(),
          );
          if (docs.length > 60) docs.removeRange(60, docs.length);

          final isIn = docs.isNotEmpty && docs.first['type'] == 'in';
          final lastSite = docs.isEmpty
              ? ''
              : '${docs.first['siteName'] ?? ''}';

          // ملخص اليوم
          final now = DateTime.now();
          final start = DateTime(now.year, now.month, now.day);
          final today = docs.where((d) => tOf(d).isAfter(start)).toList()
            ..sort((a, b) => tOf(a).compareTo(tOf(b)));
          DateTime? firstIn;
          DateTime? lastOut;
          DateTime? openIn;
          var worked = Duration.zero;
          for (final d in today) {
            final tm = tOf(d);
            if (d['type'] == 'in') {
              firstIn ??= tm;
              openIn ??= tm;
            } else {
              lastOut = tm;
              if (openIn != null) {
                worked += tm.difference(openIn);
                openIn = null;
              }
            }
          }
          if (openIn != null) worked += now.difference(openIn);

          // السجل مجمّع بالأيام
          final items = <Widget>[];
          String? lastDay;
          for (final d in docs) {
            final tm = tOf(d);
            final dayKey = intl.DateFormat('yyyy-MM-dd').format(tm);
            if (dayKey != lastDay) {
              lastDay = dayKey;
              items.add(
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
                  child: Text(
                    dayLabel(tm),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                ),
              );
            }
            final inn = d['type'] == 'in';
            items.add(
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: inn
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFF3E0),
                    child: Icon(
                      inn ? Icons.login : Icons.logout,
                      color: inn
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFFE65100),
                    ),
                  ),
                  title: Text(
                    inn ? t('in') : t('out'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${d['siteName'] ?? ''}'),
                  trailing: Text(
                    hm(tm),
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          }

          return Column(
            children: [
              header(
                isIn: isIn,
                since: isIn ? hm(tOf(docs.first)) : null,
                site: lastSite,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
                  children: [
                    Center(child: actionButton(isIn)),
                    const SizedBox(height: 22),
                    absenceCard(),
                    Row(
                      children: [
                        stat(Icons.login, t('first_in'), hm(firstIn)),
                        const SizedBox(width: 10),
                        stat(Icons.logout, t('last_out'), hm(lastOut)),
                        const SizedBox(width: 10),
                        stat(
                          Icons.timer_outlined,
                          t('hours_today'),
                          dur(worked),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      t('history'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (items.isEmpty)
                      Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text(t('no_records'))),
                      ),
                    ...items,
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
