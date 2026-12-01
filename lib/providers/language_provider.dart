import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/feature_flags.dart';
import '../models/subscription_plan.dart';

/// 성경 언어를 관리하는 Provider
class LanguageProvider extends ChangeNotifier {
  static const String _languageKey = 'bible_language';
  static const String _subLanguageKey = 'bible_sub_language';
  static const String _planLanguageKey = 'plan_bible_language';
  static const String _planSubLanguageKey = 'plan_bible_sub_language';

  BibleLanguage _currentLanguage = BibleLanguage.krv;
  // 'Eng/한' 토글로 오갈 때 마지막으로 쓰던 한글·영어 번역본으로 복귀
  BibleLanguage _lastKoreanLanguage = BibleLanguage.krv;
  BibleLanguage _lastEnglishLanguage = BibleLanguage.english;

  BibleLanguage get currentLanguage => _currentLanguage;

  // 본문 아래 흐리게 함께 보여줄 번역본. null이면 메인만 표시
  BibleLanguage? _subLanguage = BibleLanguage.okb;

  /// 메인과 같은 번역본이면 함께 보기를 하지 않음
  BibleLanguage? get subLanguage =>
      _subLanguage == _currentLanguage ? null : _subLanguage;

  // 성경읽기 플랜은 성경 읽기 화면과 따로 메인·함께 보기를 고른다
  BibleLanguage _planLanguage = BibleLanguage.krv;
  BibleLanguage? _planSubLanguage = BibleLanguage.okb;

  BibleLanguage get planLanguage => _planLanguage;
  BibleLanguage? get planSubLanguage =>
      _planSubLanguage == _planLanguage ? null : _planSubLanguage;

  bool get isKorean => !isEnglish;
  bool get isEnglish => _currentLanguage.isEnglish;

  LanguageProvider() {
    _loadLanguage();
  }

  /// SharedPreferences에서 저장된 언어 불러오기
  Future<void> _loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageString = prefs.getString(_languageKey);

      if (languageString != null) {
        _currentLanguage = BibleLanguage.values.firstWhere(
          (e) => e.toString() == languageString,
          orElse: () => BibleLanguage.krv,
        );
        if (hiddenBibleLanguages.contains(_currentLanguage)) {
          _currentLanguage = BibleLanguage.krv;
        }
        _rememberLast();
      }
      if (prefs.containsKey(_subLanguageKey)) {
        _subLanguage = _parse(prefs.getString(_subLanguageKey));
      }
      _planLanguage =
          _parse(prefs.getString(_planLanguageKey)) ?? _planLanguage;
      if (prefs.containsKey(_planSubLanguageKey)) {
        _planSubLanguage = _parse(prefs.getString(_planSubLanguageKey));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('언어 불러오기 실패: $e');
    }
  }

  /// 언어 변경 및 저장
  Future<void> setLanguage(BibleLanguage language) async {
    if (_currentLanguage == language) return;

    _currentLanguage = language;
    _rememberLast();
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, language.toString());
    } catch (e) {
      debugPrint('언어 저장 실패: $e');
    }
  }

  /// 저장된 문자열을 번역본으로. 없거나 숨긴 번역본이면 null
  static BibleLanguage? _parse(String? s) {
    final lang =
        BibleLanguage.values.where((e) => e.toString() == s).firstOrNull;
    return hiddenBibleLanguages.contains(lang) ? null : lang;
  }

  Future<void> _save(String key, BibleLanguage? language) async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, language.toString());
    } catch (e) {
      debugPrint('번역본 저장 실패: $e');
    }
  }

  /// 함께 보기 번역본 변경 및 저장 (null = 사용 안 함)
  Future<void> setSubLanguage(BibleLanguage? language) {
    _subLanguage = language;
    return _save(_subLanguageKey, language);
  }

  /// 플랜 메인 번역본 변경 및 저장
  Future<void> setPlanLanguage(BibleLanguage language) {
    _planLanguage = language;
    return _save(_planLanguageKey, language);
  }

  /// 플랜 함께 보기 번역본 변경 및 저장 (null = 사용 안 함)
  Future<void> setPlanSubLanguage(BibleLanguage? language) {
    _planSubLanguage = language;
    return _save(_planSubLanguageKey, language);
  }

  void _rememberLast() {
    if (isKorean) {
      _lastKoreanLanguage = _currentLanguage;
    } else {
      _lastEnglishLanguage = _currentLanguage;
    }
  }

  /// 언어 토글: 'Eng/한' 버튼이라 한글 번역본 ↔ 영어 번역본만 오감
  Future<void> toggleLanguage() => setLanguage(nextLanguage);

  /// toggleLanguage() 호출 시 전환될 언어를 미리 확인 (부수효과 없음).
  /// 프리미엄 잠금 체크 등 전환 전에 확인이 필요한 UI에서 사용합니다.
  BibleLanguage get nextLanguage =>
      isKorean ? _lastEnglishLanguage : _lastKoreanLanguage;
}

/// 잠시 숨긴 번역본. 선택 목록에 나오지 않고, 이걸 쓰던 사용자는 개역한글로 엽니다.
/// 다시 보이려면 비우면 됩니다.
const Set<BibleLanguage> hiddenBibleLanguages = {
  BibleLanguage.korean,
  BibleLanguage.snb,
};

/// 지원하는 성경 버전
enum BibleLanguage {
  korean, // 개역개정
  snb, // 표준새번역개정판
  krv, // 개역한글
  okb, // Open Korean Bible (개역한글 현대어 번역)
  english, // KJV
  web, // World English Bible
}

extension BibleLanguageExtension on BibleLanguage {
  String get displayName {
    switch (this) {
      case BibleLanguage.korean:
        return '개역개정';
      case BibleLanguage.snb:
        return '표준새번역';
      case BibleLanguage.krv:
        return '개역한글';
      case BibleLanguage.okb:
        return 'OKB 현대어';
      case BibleLanguage.english:
        return 'English';
      case BibleLanguage.web:
        return 'WEB';
    }
  }

  String get code {
    switch (this) {
      case BibleLanguage.korean:
        return 'ko';
      case BibleLanguage.snb:
        return 'snb';
      case BibleLanguage.krv:
        return 'krv';
      case BibleLanguage.okb:
        return 'okb';
      case BibleLanguage.english:
        return 'en';
      case BibleLanguage.web:
        return 'web';
    }
  }

  String get assetPath {
    switch (this) {
      case BibleLanguage.korean:
        return 'assets/bible.json';
      case BibleLanguage.snb:
        return 'assets/bible_snb.json';
      case BibleLanguage.krv:
        return 'assets/bible_krv.json';
      case BibleLanguage.okb:
        return 'assets/bible_okb.json';
      case BibleLanguage.english:
        return 'assets/bible_kjv.json';
      case BibleLanguage.web:
        return 'assets/bible_web.json';
    }
  }

  /// 영어 책 이름 키(Gen1:1)를 쓰는 번역본인지 여부
  bool get isEnglish =>
      this == BibleLanguage.english || this == BibleLanguage.web;

  /// 프리미엄(구독) 사용자에게만 제공하는 번역본인지 여부.
  /// 잠금 정책은 subscription_plan.dart의 premiumBibleLanguageCodes만 수정하면 됩니다.
  bool get isPremiumOnly =>
      kPremiumFeatureEnabled && premiumBibleLanguageCodes.contains(code);
}
