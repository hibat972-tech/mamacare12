// PROVISIONAL value lists for the mother profile.
// The team has not approved the final enumerations yet (see docs/data_dictionary.md).
// Keys are stored in the database, values are the Arabic labels shown in the app.

const deliveryTypes = {
  'vaginal': 'طبيعية',
  'cesarean': 'قيصرية',
  'other': 'أخرى',
};

const feedingTypes = {
  'breast': 'رضاعة طبيعية',
  'formula': 'حليب صناعي',
  'mixed': 'مختلطة',
};

// How often the mother has someone to help her (matches the database check constraint).
const supportLevels = {
  'always': 'دائمًا',
  'sometimes': 'أحيانًا',
  'rarely': 'نادرًا',
};

const supportTopics = {
  'sleep': 'النوم',
  'stress': 'التوتر',
  'loneliness': 'الشعور بالوحدة',
  'physical_recovery': 'التعافي الجسدي',
  'baby_care': 'العناية بالطفل',
  'feeding': 'الرضاعة',
};

// Draft consent: the approved text and version must come from the ethics approval.
const consentVersion = 'dev-0';
const consentText =
    'أوافق على استخدام بياناتي في هذه النسخة التجريبية فقط. '
    'البيانات المستخدمة وهمية ولا تُستخدم لأي غرض طبي.';
