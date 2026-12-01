import 'package:easy_bible_app/providers/language_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("'Eng/한' 토글은 마지막으로 쓴 한글·영어 번역본으로 돌아감", () async {
    SharedPreferences.setMockInitialValues({});
    final p = LanguageProvider();
    await p.setLanguage(BibleLanguage.krv);
    await p.setLanguage(BibleLanguage.web);
    expect(p.isEnglish, isTrue);
    await p.toggleLanguage();
    expect(p.currentLanguage, BibleLanguage.krv);
    await p.toggleLanguage();
    expect(p.currentLanguage, BibleLanguage.web);
  });

  test('숨긴 번역본을 쓰던 사용자는 개역한글로 열림', () async {
    SharedPreferences.setMockInitialValues(
        {'bible_language': BibleLanguage.snb.toString()});
    final p = LanguageProvider();
    await Future<void>.delayed(Duration.zero);
    expect(p.currentLanguage, BibleLanguage.krv);
  });

  test('플랜 번역본은 성경 읽기 설정과 따로 저장됨', () async {
    SharedPreferences.setMockInitialValues({});
    final p = LanguageProvider();
    await p.setPlanLanguage(BibleLanguage.web);
    await p.setPlanSubLanguage(null);
    expect(p.currentLanguage, BibleLanguage.krv);
    expect(p.subLanguage, BibleLanguage.okb);

    final reloaded = LanguageProvider();
    await Future<void>.delayed(Duration.zero);
    expect(reloaded.planLanguage, BibleLanguage.web);
    expect(reloaded.planSubLanguage, isNull);
  });
}
