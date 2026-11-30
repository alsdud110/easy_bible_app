import 'package:easy_bible_app/utils/keep_words.dart';
import '../../widgets/themed_lottie.dart';
import 'dart:math';

import '../../widgets/attention_glow.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'; // ← RenderRepaintBoundary 타입
import 'package:shared_preferences/shared_preferences.dart';
import 'package:screenshot/screenshot.dart';

import '../../models/today_verse_model.dart';
import '../../services/interstitial_ad_manager.dart';
import '../../services/verse_history_service.dart';
import '../../theme/colors.dart';
import 'package:provider/provider.dart';
import '../../providers/subscription_provider.dart';
import '../../utils/responsive_utils.dart';
import '../bible_card_preview_screen.dart';

class TodayVerseCard extends StatefulWidget {
  const TodayVerseCard({super.key});

  @override
  State<TodayVerseCard> createState() => _TodayVerseCardState();
}

class _TodayVerseCardState extends State<TodayVerseCard>
    with TickerProviderStateMixin {
  String? verse;
  String? ref;
  int? pendingIdx;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  late AnimationController _sizeCtrl;

  final ScreenshotController _screenshotController = ScreenshotController();
  final InterstitialAdManager _interstitialAdManager = InterstitialAdManager();

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 270),
    )..value = 1.0;
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeInOut);
    _sizeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      value: 1.0,
    );
    _loadTodayVerse();
    // 프리미엄(구독) 사용자에게는 전면 광고를 아예 로드하지 않음
    if (!context.read<SubscriptionProvider>().isPremium) {
      _interstitialAdManager.loadAd();
    }
  }

  String _verseAdKey(String verse, String ref) {
    return 'adViewed_${ref.hashCode}_${verse.hashCode}';
  }

  Future<bool> _hasViewedAdForVerse(String verse, String ref) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_verseAdKey(verse, ref)) ?? false;
  }

  Future<void> _markAdViewedForVerse(String verse, String ref) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_verseAdKey(verse, ref), true);
  }

  Future<void> _loadTodayVerse() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final lastPickDate = prefs.getString('lastVerseDate');
    final verseIdx = prefs.getInt('todayVerseIdx');

    debugPrint(
        '📖 _loadTodayVerse - lastPickDate: $lastPickDate, verseIdx: $verseIdx');

    // 구절 목록이 바뀌면 저장된 번호가 범위를 넘을 수 있다
    if (lastPickDate == '${today.year}-${today.month}-${today.day}' &&
        verseIdx != null &&
        verseIdx < todayVerses.length) {
      setState(() {
        verse = todayVerses[verseIdx].text;
        ref = todayVerses[verseIdx].ref;
      });
    } else {
      setState(() {
        verse = null;
        ref = null;
      });
    }
  }

  Future<void> _pickVerse() async {
    final idx = Random().nextInt(todayVerses.length);
    setState(() {
      pendingIdx = idx;
    });

    if (!mounted) return;
    showGeneralDialog(
      context: context,
      barrierLabel: "오늘의 구절",
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.22),
      transitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (context, a1, a2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        final curved =
            CurvedAnimation(parent: anim1, curve: Curves.easeOutBack);
        return Opacity(
          opacity: anim1.value,
          child: Transform.scale(
            scale: 0.97 + curved.value * 0.03,
            child: Material(
              color: Colors.transparent,
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 340),
                  padding: const EdgeInsets.fromLTRB(22, 30, 22, 20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.13),
                        blurRadius: 36,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ThemedLottie.asset(
                        'assets/lottie/pray.json',
                        width: 70,
                        height: 70,
                        fit: BoxFit.contain,
                        repeat: true,
                      ),
                      const SizedBox(height: 10),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          "오늘의 구절",
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize:
                                    ResponsiveUtils.titleFontSize(context),
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.93),
                              ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 13),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            todayVerses[idx].ref,
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize:
                                      ResponsiveUtils.bodyFontSize(context),
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'ChosunCentennial',
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        keepWords(todayVerses[idx].text),
                        textAlign: TextAlign.center,
                        softWrap: true,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: ResponsiveUtils.bodyFontSize(context),
                              height: 1.7,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'ChosunCentennial',
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.98),
                            ),
                      ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.center,
                        child: AttentionGlow(
                            child: ElevatedButton(
                          onPressed: () async {
                            Navigator.of(context).pop();
                            await _fadeCtrl.reverse();
                            final prefs = await SharedPreferences.getInstance();
                            final today = DateTime.now();
                            await prefs.setString('lastVerseDate',
                                '${today.year}-${today.month}-${today.day}');
                            await prefs.setInt('todayVerseIdx', idx);

                            // Save to history
                            debugPrint(
                                '💾 새 말씀 히스토리에 저장: ${todayVerses[idx].ref}');
                            final historyService = VerseHistoryService();
                            await historyService.saveVerse(VerseHistoryItem(
                              reference: todayVerses[idx].ref,
                              text: todayVerses[idx].text,
                              date: today,
                            ));

                            final savedHistory =
                                await historyService.getHistory();
                            debugPrint(
                                '✅ 저장 후 히스토리 개수: ${savedHistory.length}');

                            setState(() {
                              verse = todayVerses[idx].text;
                              ref = todayVerses[idx].ref;
                              pendingIdx = null;
                            });
                            await _fadeCtrl.forward();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            foregroundColor:
                                Theme.of(context).colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(
                                vertical: 11, horizontal: 36),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('확인',
                                style: TextStyle(
                                    fontSize:
                                        ResponsiveUtils.bodyFontSize(context))),
                          ),
                        )),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _resetVerse() async {
    await _fadeCtrl.reverse();
    final prefs = await SharedPreferences.getInstance();

    if (verse != null && ref != null) {
      await prefs.remove(_verseAdKey(verse!, ref!));
    }

    await prefs.remove('todayVerseIdx');
    await prefs.remove('lastVerseDate');

    setState(() {
      verse = null;
      ref = null;
    });

    await _fadeCtrl.forward();
  }

  Future<void> _showHistory() async {
    final historyService = VerseHistoryService();
    final history = await historyService.getHistory();

    debugPrint('🔍 히스토리 다이얼로그 열기 - 히스토리 개수: ${history.length}');
    for (var i = 0; i < history.length; i++) {
      debugPrint('  [$i] ${history[i].reference} - ${history[i].date}');
    }

    if (!mounted) return;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "오늘의 말씀 히스토리",
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        final curvedAnimation = CurvedAnimation(
          parent: anim1,
          curve: Curves.easeOutCubic,
        );

        return FadeTransition(
          opacity: curvedAnimation,
          child: ScaleTransition(
            scale:
                Tween<double>(begin: 0.92, end: 1.0).animate(curvedAnimation),
            child: Dialog(
              backgroundColor: Colors.transparent,
              shape: const RoundedRectangleBorder(), // 테마 테두리 제거 (투명 다이얼로그)
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: Container(
                constraints:
                    const BoxConstraints(maxWidth: 420, maxHeight: 600),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 헤더
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Icon(
                            Icons.history_rounded,
                            color: Theme.of(context).colorScheme.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '오늘의 말씀 히스토리',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    fontSize:
                                        ResponsiveUtils.buttonFontSize(context),
                                  ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(context).pop(),
                            splashRadius: 20,
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    // 히스토리 리스트
                    if (history.isEmpty)
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.inbox_rounded,
                                  size: 64,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.3),
                                ),
                                const SizedBox(height: 16),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '아직 히스토리가 없습니다',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                          fontSize:
                                              ResponsiveUtils.bodyFontSize(
                                                  context),
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.6),
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: history.length,
                          itemBuilder: (context, index) {
                            final item = history[index];
                            final date = item.date;
                            final dateStr =
                                '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
                            final timeStr =
                                '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

                            return Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: 0.1),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            item.reference,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                  fontWeight: FontWeight.w600,
                                                  fontFamily:
                                                      'ChosunCentennial',
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                dateStr,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurface
                                                          .withValues(
                                                              alpha: 0.5),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                              Text(
                                                timeStr,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurface
                                                          .withValues(
                                                              alpha: 0.4),
                                                      fontSize: 11,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Spacer(),
                                        // 공유 버튼
                                        IconButton(
                                          icon: Icon(
                                            Icons.share_rounded,
                                            size: 20,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                          onPressed: () async {
                                            // 히스토리 다이얼로그는 닫지 않고 공유 다이얼로그 열기
                                            await _handleShareButton(
                                              customVerse: item.text,
                                              customRef: item.reference,
                                            );
                                          },
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          splashRadius: 18,
                                          tooltip: '공유하기',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      keepWords(item.text),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            height: 1.5,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: 'ChosunCentennial',
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleShareButton({
    String? customVerse,
    String? customRef,
  }) async {
    final v = customVerse ?? verse ?? '';
    final r = customRef ?? ref ?? '';

    if (v.isEmpty || r.isEmpty) return;

    // 🔍 이 말씀에 대해 이미 광고를 봤는지 확인
    final hasViewedAd = await _hasViewedAdForVerse(v, r);

    final isPremium = context.read<SubscriptionProvider>().isPremium;
    if (!hasViewedAd && !isPremium) {
      // 👉 아직 광고 안 봤고, 프리미엄이 아니면 광고 1회 노출
      await _interstitialAdManager.showAd();
      await _markAdViewedForVerse(v, r);
    } else if (!hasViewedAd) {
      // 프리미엄 사용자는 광고 없이 시청 처리만 남겨둠
      await _markAdViewedForVerse(v, r);
    } else {
      debugPrint('🚫 이미 광고 본 말씀 - 광고 스킵');
    }

    if (!mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BibleCardPreviewScreen(
          verse: v,
          reference: r,
          skipAds: true, // 공유 화면에서는 항상 광고 없음
          shareTitle: '오늘의 말씀',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _sizeCtrl.dispose();
    _interstitialAdManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return FadeTransition(
      opacity: _fadeAnim,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: Stack(
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 0,
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              color: cs.surface,
              child: Stack(
                children: [
                  Screenshot(
                    controller: _screenshotController,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: verse == null
                          ? _TodayVerseEmptyCard(onTap: _pickVerse)
                          : _TodayVerseShowCard(ref: ref, verse: verse),
                    ),
                  ),
                  if (verse != null)
                    Positioned(
                      left: 8,
                      top: 8,
                      child: IconButton(
                        icon: Icon(Icons.history_rounded,
                            color: _verseInk(context)),
                        tooltip: '오늘의 말씀 히스토리',
                        onPressed: _showHistory,
                        splashRadius: 22,
                      ),
                    ),
                  if (verse != null)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: IconButton(
                        icon: Icon(Icons.refresh_rounded,
                            color: _verseInk(context)),
                        tooltip: '오늘의 구절 다시 뽑기',
                        onPressed: _resetVerse,
                        splashRadius: 22,
                      ),
                    ),
                  if (verse != null)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: IconButton(
                        icon: Icon(Icons.share_rounded,
                            color: _verseInk(context)),
                        tooltip: '성경 카드 공유하기',
                        onPressed: _handleShareButton,
                        splashRadius: 22,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 오늘의 말씀 카드 위 글자·아이콘 색 (금박 톤)
Color _verseInk(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? CommonColors.gold
        : CommonColors.goldDeep;

// 오늘의 구절 뽑기 카드
class _TodayVerseEmptyCard extends StatelessWidget {
  final VoidCallback onTap;
  const _TodayVerseEmptyCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        key: const ValueKey("pick"),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 20),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: cs.outlineVariant),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            // 종이 한 장이 놓인 정도의 무채색 그림자
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 34,
              height: 34,
              child: OverflowBox(
                minWidth: 0,
                minHeight: 0,
                maxWidth: double.infinity,
                maxHeight: double.infinity,
                child: Transform.scale(
                  scale: 3.0,
                  child: ThemedLottie.asset(
                    'assets/lottie/loading.json',
                    width: 34,
                    height: 34,
                    fit: BoxFit.contain,
                    repeat: true,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '오늘의 구절 뽑기',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: ResponsiveUtils.buttonFontSize(context),
                    color: cs.primary),
              ),
            ),
            const SizedBox(height: 7),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '하루에 한 번, 하나님이 주시는 말씀을 받아보세요!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: ResponsiveUtils.bodyFontSize(context),
                    color: cs.onSurface.withValues(alpha: 0.75)),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 오늘의 구절 보여주는 카드
class _TodayVerseShowCard extends StatelessWidget {
  final String? ref;
  final String? verse;
  const _TodayVerseShowCard({this.ref, this.verse});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey("verse"),
      width: double.infinity,
      decoration: BoxDecoration(
        color: CommonColors.gold.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 18),
        // 구절 출처 → 본문 → 안내 문구 순으로 한 번만 천천히 떠오른다
        child: _StaggerReveal(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 11),
              decoration: BoxDecoration(
                color: CommonColors.gold.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(
                ref ?? "",
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: _verseInk(context),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'ChosunCentennial',
                    ),
              ),
            ),
            const SizedBox(height: 13),
            Text(
              keepWords(verse ?? ""),
              textAlign: TextAlign.center,
              softWrap: true,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontFamily: 'ChosunCentennial',
                    fontWeight: FontWeight.w600,
                    fontSize: ResponsiveUtils.buttonFontSize(context),
                    height: 1.7,
                  ),
            ),
            const SizedBox(height: 13),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '내일이 되면 새롭게 받을 수 있어요!',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.72),
                      fontSize: ResponsiveUtils.captionFontSize(context),
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 자식들을 위에서부터 차례로, 한 번만 은은하게 드러낸다.
/// 투명도 0→1과 6px 아래에서 제자리로 오는 움직임뿐이며 반복하지 않는다.
/// 시스템에서 애니메이션 줄이기를 켜 두면 바로 완성된 상태로 보여 준다.
class _StaggerReveal extends StatefulWidget {
  final List<Widget> children;
  const _StaggerReveal({required this.children});

  @override
  State<_StaggerReveal> createState() => _StaggerRevealState();
}

class _StaggerRevealState extends State<_StaggerReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ctrl.status == AnimationStatus.dismissed) {
      if (MediaQuery.of(context).disableAnimations) {
        _ctrl.value = 1;
      } else {
        _ctrl.forward();
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 간격용 SizedBox는 순서에서 빼고, 내용 위젯에만 차례를 매긴다
    var order = 0;
    final items = widget.children.map((child) {
      if (child is SizedBox) return child;
      final start = (order++ * 0.2).clamp(0.0, 0.45);
      final curve = Interval(start, start + 0.55, curve: Curves.easeOutCubic);
      return AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          final t = curve.transform(_ctrl.value);
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 6 * (1 - t)),
              child: child,
            ),
          );
        },
        child: child,
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: items,
    );
  }
}
