/// Structure and scoring of the EPDS questionnaire.
///
/// The official question and answer texts are NOT included yet. They must come from an approved Arabic
/// version of the scale, with the permission of the copyright holder (Cox, Holden and Sagovsky, 1987).
/// Until then every text below is a placeholder and the screen shows a visible "draft" notice.
/// When the approved texts are available, replace [epdsQuestions] and set [epdsTextIsPlaceholder] to false.
const bool epdsTextIsPlaceholder = true;

/// Items (counted from 1) that are reverse scored on the official scoring sheet.
const Set<int> epdsReversedItems = {3, 5, 6, 7, 8, 9, 10};

class EpdsQuestion {
  const EpdsQuestion({
    required this.number,
    required this.textAr,
    required this.textEn,
    required this.optionsAr,
    required this.optionsEn,
  });

  final int number;
  final String textAr;
  final String textEn;

  /// Answer options in the order printed on the official sheet (first option at the top).
  final List<String> optionsAr;
  final List<String> optionsEn;
}

final List<EpdsQuestion> epdsQuestions = List.generate(
  10,
  (i) => EpdsQuestion(
    number: i + 1,
    textAr: 'نص السؤال ${i + 1} (النص الرسمي قيد الاعتماد)',
    textEn: 'Question ${i + 1} (official text pending)',
    optionsAr: [for (var o = 1; o <= 4; o++) 'الخيار $o'],
    optionsEn: [for (var o = 1; o <= 4; o++) 'Option $o'],
  ),
);

/// Score of the option at [index] (0 = the first option on the sheet) for question [number].
/// Reverse scored items give 3, 2, 1, 0 from the first option to the last.
int epdsOptionScore(int number, int index) {
  if (index < 0 || index > 3) throw ArgumentError('An EPDS question has four options');
  return epdsReversedItems.contains(number) ? 3 - index : index;
}

/// Converts the chosen option of each of the 10 questions into scores (0-3).
/// The backend expects these scores, with reverse scoring already applied.
List<int> epdsScores(List<int?> choices) {
  if (choices.length != 10 || choices.any((c) => c == null)) {
    throw ArgumentError('All 10 questions must be answered');
  }
  return [for (var i = 0; i < 10; i++) epdsOptionScore(i + 1, choices[i]!)];
}
