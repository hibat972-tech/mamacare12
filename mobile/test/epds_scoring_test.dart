import 'package:flutter_test/flutter_test.dart';
import 'package:rafiqa/features/screening/epds_content.dart';

void main() {
  test('items 3 and 5 to 10 are reverse scored, items 1, 2 and 4 are not', () {
    for (final n in [1, 2, 4]) {
      expect([for (var i = 0; i < 4; i++) epdsOptionScore(n, i)], [0, 1, 2, 3]);
    }
    for (final n in [3, 5, 6, 7, 8, 9, 10]) {
      expect([for (var i = 0; i < 4; i++) epdsOptionScore(n, i)], [3, 2, 1, 0]);
    }
  });

  test('first option everywhere gives 21 and last option everywhere gives 9', () {
    expect(epdsScores(List<int?>.filled(10, 0)).reduce((a, b) => a + b), 21);
    expect(epdsScores(List<int?>.filled(10, 3)).reduce((a, b) => a + b), 9);
  });

  test('item 10 first option scores 3 and last option scores 0', () {
    expect(epdsScores(List<int?>.filled(10, 0))[9], 3);
    expect(epdsScores(List<int?>.filled(10, 3))[9], 0);
  });

  test('all ten questions must be answered', () {
    expect(() => epdsScores(List<int?>.filled(10, null)), throwsArgumentError);
    expect(() => epdsScores(List<int?>.filled(9, 0)), throwsArgumentError);
  });

  test('there are ten questions with four options each', () {
    expect(epdsQuestions.length, 10);
    expect(epdsQuestions.every((q) => q.optionsAr.length == 4 && q.optionsEn.length == 4), true);
  });
}
