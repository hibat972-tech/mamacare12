import 'package:flutter/foundation.dart';

/// Very small translation helper (Arabic / English) with no code generation.
/// The chosen language is kept in memory for the current run of the app.
class S {
  /// null = the user has not chosen a language yet (the language screen is shown first).
  static final ValueNotifier<String?> lang = ValueNotifier<String?>(null);

  static bool get isAr => lang.value != 'en';

  static String t(String key) {
    final v = _text[key];
    if (v == null) return key;
    return isAr ? v[0] : v[1];
  }

  /// Picks the Arabic or English label from a [ar, en] pair.
  static String pick(List<String> pair) => isAr ? pair[0] : pair[1];

  static const Map<String, List<String>> _text = {
    'chooseLanguage': ['اختاري اللغة', 'Choose your language'],
    'continue': ['متابعة', 'Continue'],
    'login': ['تسجيل الدخول', 'Sign in'],
    'register': ['إنشاء حساب', 'Create account'],
    'demoNote': ['نسخة تجريبية: استخدمي بيانات وهمية فقط.', 'Demo version: use fictional data only.'],
    'email': ['البريد الإلكتروني', 'Email'],
    'password': ['كلمة السر', 'Password'],
    'emailInvalid': ['أدخلي بريدًا صحيحًا', 'Enter a valid email'],
    'passwordShort': ['6 أحرف على الأقل', 'At least 6 characters'],
    'enter': ['دخول', 'Sign in'],
    'createBtn': ['إنشاء الحساب', 'Create account'],
    'haveAccount': ['لدي حساب: تسجيل الدخول', 'I have an account: sign in'],
    'noAccount': ['ليس لدي حساب: إنشاء حساب', 'No account yet: create one'],
    'accountCreated': [
      'تم إنشاء الحساب. إذا طُلب تأكيد البريد، أكّدي ثم سجّلي الدخول.',
      'Account created. If email confirmation is required, confirm and then sign in.'
    ],
    'failed': ['تعذّر الإكمال: ', 'Could not complete: '],
    'genericError': ['حدث خطأ. تأكدي من الاتصال بالإنترنت وحاولي مجددًا.', 'Something went wrong. Check your connection and try again.'],
    'configMissing': [
      'الإعدادات ناقصة: شغّلي التطبيق مع SUPABASE_URL و SUPABASE_KEY (انظري docs/Run_on_Chrome_Guide.pdf).',
      'Missing configuration: run the app with SUPABASE_URL and SUPABASE_KEY (see docs/Run_on_Chrome_Guide.pdf).'
    ],
    'profile': ['الملف الشخصي', 'Profile'],
    'editProfile': ['تعديل الملف الشخصي', 'Edit profile'],
    'profileIntro': [
      'أخبرينا قليلًا عنك لنقدّم لك اقتراحات أنسب. الحقول المعلّمة بـ * إلزامية.',
      'Tell us a little about yourself so we can suggest what suits you. Fields marked * are required.'
    ],
    'deliveryDate': ['تاريخ الولادة *', 'Delivery date *'],
    'year': ['السنة', 'Year'],
    'month': ['الشهر', 'Month'],
    'day': ['اليوم', 'Day'],
    'deliveryType': ['نوع الولادة', 'Type of delivery'],
    'firstChild': ['هل هذا طفلك الأول؟', 'Is this your first child?'],
    'yes': ['نعم', 'Yes'],
    'no': ['لا', 'No'],
    'feeding': ['نوع التغذية', 'Feeding type'],
    'supportLevel': ['هل يوجد من يساعدك؟ *', 'Do you have someone to help you? *'],
    'supportTopics': ['في أي المواضيع تحتاجين دعمًا؟ *', 'Which topics do you need support with? *'],
    'errDate': ['اختاري تاريخ ولادة صحيحًا (ليس في المستقبل).', 'Choose a valid delivery date (not in the future).'],
    'errSupportLevel': ['اختاري مدى توفر الدعم حولك.', 'Choose how much support you have.'],
    'errTopics': ['اختاري موضوعًا واحدًا على الأقل تحتاجين دعمًا فيه.', 'Choose at least one topic.'],
    'errConsent': ['يلزم الموافقة للمتابعة.', 'Consent is required to continue.'],
    'saveFailed': ['تعذّر الحفظ: ', 'Could not save: '],
    'save': ['حفظ', 'Save'],
    'saving': ['جارٍ الحفظ...', 'Saving...'],
    'consent': [
      'أوافق على استخدام بياناتي في هذه النسخة التجريبية فقط. البيانات المستخدمة وهمية ولا تُستخدم لأي غرض طبي.',
      'I agree to my data being used in this demo version only. The data is fictional and is not used for any medical purpose.'
    ],
    'welcome': ['أهلًا بكِ', 'Welcome'],
    'yourProfile': ['ملفك الشخصي', 'Your profile'],
    'babyAge': ['عمر الطفل: ', 'Baby age: '],
    'days': [' يومًا', ' days'],
    'support': ['الدعم حولك: ', 'Support around you: '],
    'topicsNeeded': ['مواضيع تحتاجين دعمًا فيها: ', 'Topics you need support with: '],
    'comingSoon': ['التقييم اليومي واقتراحات الدعم ستُضاف هنا قريبًا.', 'The daily check-in and support suggestions will be added here soon.'],
    'signOut': ['خروج', 'Sign out'],
    'loadFailed': ['تعذّر تحميل الملف الشخصي: ', 'Could not load the profile: '],
    'retry': ['إعادة المحاولة', 'Retry'],
    'welcomeBack': ['أهلًا بعودتك', 'Welcome back'],
    'continueAs': ['متابعة بحساب: ', 'Continue as: '],
    'useAnother': ['الدخول بحساب آخر', 'Sign in with another account'],
    'createNew': ['إنشاء حساب جديد', 'Create a new account'],
    'tagline': ['رفيقتك بعد الولادة', 'Your companion after birth'],
    'langSwitch': ['English', 'العربية'],
  };

  static const List<List<String>> months = [
    ['كانون الثاني', 'January'],
    ['شباط', 'February'],
    ['آذار', 'March'],
    ['نيسان', 'April'],
    ['أيار', 'May'],
    ['حزيران', 'June'],
    ['تموز', 'July'],
    ['آب', 'August'],
    ['أيلول', 'September'],
    ['تشرين الأول', 'October'],
    ['تشرين الثاني', 'November'],
    ['كانون الأول', 'December'],
  ];
}
