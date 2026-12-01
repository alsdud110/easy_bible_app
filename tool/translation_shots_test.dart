// 번역본 본문 캡처: flutter test tool/translation_shots_test.dart --update-goldens
// 결과는 tool/shots/translations/ 에 생긴다.
import 'dart:async';
import 'dart:typed_data';

import 'package:easy_bible_app/models/bible_data.dart';
import 'package:easy_bible_app/providers/font_size_provider.dart';
import 'package:easy_bible_app/providers/favorite_provider.dart';
import 'package:easy_bible_app/providers/highlight_provider.dart';
import 'package:easy_bible_app/providers/language_provider.dart';
import 'package:easy_bible_app/providers/subscription_provider.dart';
import 'package:easy_bible_app/screens/bible/verse_list_view.dart';
import 'package:easy_bible_app/screens/credits_screen.dart';
import 'package:easy_bible_app/widgets/custom_drawer.dart';
import 'package:easy_bible_app/screens/biblePlan/plan_verse_list_view.dart';
import 'package:easy_bible_app/services/bible_subtitle_service.dart';
import 'package:easy_bible_app/theme/app_theme.dart';
import 'package:easy_bible_app/utils/bible_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'card_shots_test.dart' show loadFonts;

void main() {
  setUpAll(loadFonts);

  Future<void> shoot(WidgetTester tester, BibleLanguage lang, String bookName,
      int chapter, String file,
      {bool openSheet = false, BibleLanguage? sub}) async {
    SharedPreferences.setMockInitialValues({
      'bible_language': lang.toString(),
      'bible_sub_language': sub.toString(),
    });
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    addTearDown(tester.view.reset);
    // 기존 화면의 ListTile 배경색 디버그 경고는 캡처와 무관해 무시
    final onError = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.toString().contains('ListTile background color')) onError?.call(d);
    };
    addTearDown(() => FlutterError.onError = onError);
    // 번역본 시트가 구독 상태를 읽을 때 결제 스토어 연결을 시도하므로 응답 없이 대기시킴
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'dev.flutter.pigeon.in_app_purchase_android.InAppPurchaseApi.startConnection',
        (_) => Completer<ByteData?>().future);
    final book = bibleBooks.firstWhere((b) => b.fullName == bookName);
    final verses = (await tester.runAsync(() async {
      await BibleSubtitleService().loadSubtitles();
      if (sub != null) await BibleLoader.loadBible(sub);
      return BibleVerseExtractor.extractVerses(lang, book.name, chapter);
    }))!;
    final language = LanguageProvider();
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => HighlightProvider()),
        ChangeNotifierProvider.value(value: language),
        ChangeNotifierProvider(create: (_) => BibleFontSizeProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: VerseListView(
          book: book,
          chapter: chapter,
          verses: verses,
          selectedVerse: 1,
          onBack: () {},
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    if (openSheet) {
      await tester.tap(find.text(lang.displayName).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('shots/translations/$file.png'));
  }

  testWidgets('개역한글 시편 23', (t) => shoot(t, BibleLanguage.krv, '시편', 23, 'krv_psalm23'));
  testWidgets('개역한글 창세기 1', (t) => shoot(t, BibleLanguage.krv, '창세기', 1, 'krv_gen1'));
  testWidgets('OKB 창세기 1', (t) => shoot(t, BibleLanguage.okb, '창세기', 1, 'okb_gen1'));
  testWidgets('OKB 요한복음 3', (t) => shoot(t, BibleLanguage.okb, '요한복음', 3, 'okb_john3'));
  testWidgets('WEB 시편 23', (t) => shoot(t, BibleLanguage.web, '시편', 23, 'web_psalm23'));
  testWidgets('WEB 로마서 16', (t) => shoot(t, BibleLanguage.web, '로마서', 16, 'web_rom16'));
  testWidgets('개역한글+OKB 창세기 1', (t) => shoot(
      t, BibleLanguage.krv, '창세기', 1, 'parallel_gen1',
      sub: BibleLanguage.okb));
  testWidgets('개역한글+OKB 출애굽기 1', (t) => shoot(
      t, BibleLanguage.krv, '출애굽기', 1, 'parallel_exo1',
      sub: BibleLanguage.okb));
  testWidgets('개역한글+OKB 시편 23', (t) => shoot(
      t, BibleLanguage.krv, '시편', 23, 'parallel_psalm23',
      sub: BibleLanguage.okb));
  testWidgets('번역본 선택', (t) => shoot(
      t, BibleLanguage.krv, '창세기', 1, 'version_sheet',
      openSheet: true, sub: BibleLanguage.okb));

  Future<void> shootPlan(WidgetTester tester, BibleLanguage main,
      BibleLanguage? sub, String file,
      {bool openSheet = false}) async {
    SharedPreferences.setMockInitialValues({
      'plan_bible_language': main.toString(),
      'plan_bible_sub_language': sub.toString(),
    });
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    addTearDown(tester.view.reset);
    final krv = (await tester.runAsync(() async {
      for (final l in [main, sub]) {
        if (l != null) await BibleLoader.loadBible(l);
      }
      return BibleLoader.loadBible(BibleLanguage.krv);
    }))!;
    final verses = {
      for (final k in krv.keys.where((k) => k.startsWith('창1:')).take(8))
        k: krv[k]!,
    };
    final language = LanguageProvider();
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => HighlightProvider()),
        ChangeNotifierProvider.value(value: language),
        ChangeNotifierProvider(create: (_) => PlanFontSizeProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: PlanVerseListView(
          title: 'Day 1  창세기 1장',
          verses: verses,
          onBack: () {},
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    if (openSheet) {
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
          'dev.flutter.pigeon.in_app_purchase_android.InAppPurchaseApi.startConnection',
          (_) => Completer<ByteData?>().future);
      await tester.tap(find.text(main.displayName).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('shots/translations/$file.png'));
  }

  testWidgets('플랜 개역한글+OKB',
      (t) => shootPlan(t, BibleLanguage.krv, BibleLanguage.okb, 'plan_parallel'));
  testWidgets('플랜 WEB+개역한글',
      (t) => shootPlan(t, BibleLanguage.web, BibleLanguage.krv, 'plan_web_krv'));
  testWidgets('플랜 번역본 선택', (t) => shootPlan(
      t, BibleLanguage.web, BibleLanguage.krv, 'plan_version_sheet',
      openSheet: true));

  testWidgets('출처 화면', (tester) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: const CreditsScreen(),
    ));
    await tester.pump();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('shots/translations/credits.png'));
  });

  testWidgets('드로어 메뉴', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'dev.flutter.pigeon.in_app_purchase_android.InAppPurchaseApi.startConnection',
        (_) => Completer<ByteData?>().future);
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => SubscriptionProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const Scaffold(body: CustomDrawer()),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('shots/translations/drawer.png'));
  });
}
