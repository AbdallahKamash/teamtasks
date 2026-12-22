import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/services/search_folding.dart';

void main() {
  group('foldForSearch', () {
    const cases = {
      '': '',
      '   ': '',
      '  Fix\t the \n Login ': 'fix the login',
      'أحمد إبراهيم آمال ٱلله': 'احمد ابراهيم امال الله',
      'مُهِمّة': 'مهمه',
      'هٰذا': 'هذا',
      'مـــهم': 'مهم',
      'مستشفى': 'مستشفي',
      'مسؤول': 'مسوول',
      'طوارئ': 'طواري',
      '٠١٢٣٤٥٦٧٨٩': '0123456789',
      '۰۱۲۳۴۵۶۷۸۹': '0123456789',
      'Café Ñandú Žižkov Øre': 'cafe nandu zizkov ore',
      'Straße Œuvre': 'strasse oeuvre',
      'İstanbul ılık': 'istanbul ilik',
      'ship 🚀 it': 'ship 🚀 it',
    };
    for (final MapEntry(key: input, value: folded) in cases.entries) {
      test('"$input" becomes "$folded"', () {
        expect(foldForSearch(input), folded);
        expect(foldForSearch(folded), folded, reason: 'folding twice');
      });
    }

    test('treats precomposed and decomposed letters alike', () {
      expect(foldForSearch('cafe\u0301'), foldForSearch('caf\u00E9'));
      expect(foldForSearch('\u0627\u0654'), foldForSearch('\u0623'));
    });

    test('a detached mark does not leave a double space', () {
      expect(foldForSearch('a \u064B b'), 'a b');
    });
  });

  group('matchesSearch', () {
    test('an empty or blank query matches everything', () {
      expect(matchesSearch('anything', ''), isTrue);
      expect(matchesSearch('', '  '), isTrue);
    });

    test('matches Arabic across spelling variants, both ways', () {
      expect(matchesSearch('احمد', 'أحمد'), isTrue);
      expect(matchesSearch('أحمد', 'احمد'), isTrue);
      expect(matchesSearch('مهمه', 'مُهِمّة'), isTrue);
      expect(matchesSearch('خطة 2026', '٢٠٢٦'), isTrue);
      expect(matchesSearch('خطة ٢٠٢٦', '2026'), isTrue);
    });

    test('needs every word, in any order, anywhere', () {
      expect(matchesSearch('Fix the login page', 'page log'), isTrue);
      expect(matchesSearch('Fix the login page', 'login screen'), isFalse);
    });
  });
}
