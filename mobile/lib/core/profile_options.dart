// PROVISIONAL value lists for the mother profile.
// The team has not approved the final enumerations yet (see docs/data_dictionary.md).
// Keys are stored in the database; each value is an [Arabic, English] label pair.

const deliveryTypes = {
  'vaginal': ['طبيعية', 'Vaginal'],
  'cesarean': ['قيصرية', 'Cesarean'],
  'other': ['أخرى', 'Other'],
};

const feedingTypes = {
  'breast': ['رضاعة طبيعية', 'Breastfeeding'],
  'formula': ['حليب صناعي', 'Formula'],
  'mixed': ['مختلطة', 'Mixed'],
};

// How often the mother has someone to help her (matches the database check constraint).
const supportLevels = {
  'always': ['دائمًا', 'Always'],
  'sometimes': ['أحيانًا', 'Sometimes'],
  'rarely': ['نادرًا', 'Rarely'],
};

const supportTopics = {
  'sleep': ['النوم', 'Sleep'],
  'stress': ['التوتر', 'Stress'],
  'loneliness': ['الشعور بالوحدة', 'Loneliness'],
  'physical_recovery': ['التعافي الجسدي', 'Physical recovery'],
  'baby_care': ['العناية بالطفل', 'Baby care'],
  'feeding': ['الرضاعة', 'Feeding'],
};

// Draft consent: the approved text and version must come from the ethics approval.
const consentVersion = 'dev-0';
