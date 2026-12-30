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
    'comingSoon': ['اقتراحات الدعم ستُضاف هنا قريبًا.', 'Support suggestions will be added here soon.'],
    'babyAgeLabel': ['عمر الطفل', 'Baby age'],
    'supportLabel': ['الدعم حولك', 'Support around you'],
    'topicsLabel': ['مواضيع تحتاجين دعمًا فيها', 'Topics you need support with'],
    'checkinSub': ['كيف حالك اليوم؟ دقيقة وحدة تكفي.', 'How are you today? One minute is enough.'],
    'cardBirth': ['عن الولادة', 'About the birth'],
    'cardBaby': ['عنكِ وعن طفلك', 'About you and your baby'],
    'cardSupport': ['الدعم', 'Support'],
    'todaySuggestions': ['اقتراحات اليوم', "Today's suggestions"],
    'suggestionsSub': ['اقتراحات بسيطة مبنية على تقييماتك الأخيرة.', 'Simple ideas based on your recent check-ins.'],
    'suggestionsDraft': [
      'اقتراحات تجريبية قيد مراجعة مختصة، وليست نصيحة طبية.',
      'Experimental suggestions pending specialist review. They are not medical advice.'
    ],
    'arabicOnlyNote': ['', 'The suggestion texts are currently available in Arabic only.'],
    'whyLabel': ['', 'Why (Arabic text):'],
    'whyPrefix': ['السبب: ', 'Why: '],
    'noCheckinYet': ['لا توجد تقييمات بعد. أجيبي عن التقييم اليومي لتظهر اقتراحاتك.', 'No check-ins yet. Do your daily check-in so your suggestions can appear.'],
    'noSuggestionsNow': [
      'لا توجد اقتراحات مناسبة من القائمة حاليًا. يمكنك متابعة التقييم اليومي.',
      'No matching suggestions are available right now. You can continue your daily check-ins.'
    ],
    'errApiNetwork': [
      'تعذّر الوصول إلى الخادم. تأكدي أن خادم FastAPI يعمل (انظري docs/supabase_transition.md) ثم أعيدي المحاولة.',
      'Could not reach the server. Make sure the FastAPI server is running (see docs/supabase_transition.md) and try again.'
    ],
    'errApiAuth': ['انتهت الجلسة. سجّلي الدخول من جديد.', 'Your session has expired. Please sign in again.'],
    'errApiServer': ['حدث خطأ في الخادم. حاولي لاحقًا.', 'The server returned an error. Please try again later.'],
    'suggestionsCardSub': ['من تقييماتك الأخيرة', 'From your recent check-ins'],
    'progress': ['تقدّمك', 'Your progress'],
    'progressSub': ['آخر 7 تقييمات مسجّلة.', 'Your last 7 recorded check-ins.'],
    'progressCardSub': ['رسومات آخر 7 أيام', 'Charts of the last 7 days'],
    'noProgress': [
      'لا توجد تقييمات بعد. أجيبي عن التقييم اليومي لتظهر رسوماتك.',
      'No check-ins yet. Do your daily check-in to see your charts.'
    ],
    'errProgress': ['تعذّر تحميل البيانات: ', 'Could not load the data: '],
    'metricMood': ['المزاج (1-5)', 'Mood (1-5)'],
    'metricEnergy': ['الطاقة (1-5)', 'Energy (1-5)'],
    'metricStress': ['التوتر (1-5)', 'Stress (1-5)'],
    'metricLonely': ['الوحدة (1-5)', 'Loneliness (1-5)'],
    'metricSleep': ['النوم (ساعات)', 'Sleep (hours)'],
    'avgPrefix': ['المتوسط: ', 'Average: '],
    'daysRecorded': ['أيام مسجّلة', 'Days recorded'],
    'feedbackQuestion': ['هل كان الاقتراح مفيدًا؟', 'Was this suggestion helpful?'],
    'triedIt': ['جرّبته', 'I tried it'],
    'readIt': ['قرأتها', 'I read it'],
    'informationFeedbackQuestion': ['هل كانت المعلومة مفيدة؟', 'Was this information helpful?'],
    'feedbackThanks': ['شكرًا، تم حفظ رأيك.', 'Thanks, your feedback is saved.'],
    'feedbackError': ['تعذّر حفظ رأيك. حاولي مجددًا.', 'Could not save your feedback. Please try again.'],
    'dailyCheckin': ['التقييم اليومي', 'Daily check-in'],
    'checkinIntro': [
      'كيف كان يومك؟ خذي لحظة للإجابة. لا توجد إجابات صحيحة أو خاطئة.',
      'How was your day? Take a moment to answer. There are no right or wrong answers.'
    ],
    'qMood': ['كيف مزاجك اليوم؟', 'How is your mood today?'],
    'mood1': ['سيئ جدًا', 'very low'],
    'mood5': ['ممتاز', 'very good'],
    'qEnergy': ['كيف مستوى طاقتك؟', 'How is your energy?'],
    'energy1': ['منخفضة جدًا', 'very low'],
    'energy5': ['عالية', 'high'],
    'qStress': ['كم تشعرين بالتوتر؟', 'How stressed do you feel?'],
    'stress1': ['هادئة', 'calm'],
    'stress5': ['متوترة جدًا', 'very stressed'],
    'qLonely': ['هل تشعرين بالوحدة؟', 'Do you feel lonely?'],
    'lonely1': ['أبدًا', 'not at all'],
    'lonely5': ['كثيرًا', 'very much'],
    'qSleep': ['ساعات النوم الليلة الماضية', 'Hours of sleep last night'],
    'hoursUnit': [' ساعة', ' h'],
    'qPain': ['مستوى الألم (0 = لا ألم)', 'Pain level (0 = none)'],
    'errCheckin': ['أجيبي عن الأسئلة الأربعة الأولى.', 'Please answer the first four questions.'],
    'checkinSaved': ['تم حفظ التقييم', 'Check-in saved'],
    'checkinDisclaimer': [
      'هذه الأداة لا تغني عن الرعاية الطبية. إذا كنتِ تشعرين أنك لست بأمان أو تحتاجين مساعدة عاجلة، تواصلي مع الطوارئ أو مختص/ة فورًا.',
      'This tool does not replace medical care. If you feel unsafe or need urgent help, contact emergency services or a professional right away.'
    ],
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
