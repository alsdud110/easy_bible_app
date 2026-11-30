import '../../widgets/attention_glow.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/bible_data.dart';
import '../../models/book_intro.dart';
import '../../utils/bible_loader.dart';
import '../../utils/keep_words.dart';

/// 성경 각 권 소개: 기본 정보, 핵심 주제, 핵심 구절, 구성. 구절·구성을 누르면 그곳으로 간다.
class BookIntroScreen extends StatelessWidget {
  final BibleData book;
  final BookIntro intro;
  final void Function(int chapter) onOpenChapter;
  final void Function(int chapter, int verse) onOpenVerse;

  /// KJV(영어) 모드: 영어 소개·라벨과 KJV 본문
  final bool english;

  const BookIntroScreen({
    super.key,
    required this.book,
    required this.intro,
    required this.onOpenChapter,
    required this.onOpenVerse,
    this.english = false,
  });

  String _t(String ko, String en) => english ? en : ko;

  /// 시편은 장 대신 편으로 센다.
  String get _unit => book.name == '시' ? '편' : '장';

  String get _title => english ? book.eng : book.fullName;

  /// 구성 범위 표기: 1–11장 / 12:1–25:18 / (한 장짜리 책) 1–14절
  String _range(
    ({
      int from,
      int? fromVerse,
      int to,
      int? toVerse,
      String title,
      String body
    }) o,
  ) {
    if (o.fromVerse == null) {
      final r = o.from == o.to ? '${o.from}' : '${o.from}–${o.to}';
      if (english) return '${book.name == '시' ? 'Ps.' : 'Ch.'} $r';
      return '$r$_unit';
    }
    if (book.chapters == 1) {
      return _t(
          '${o.fromVerse}–${o.toVerse}절', 'vv. ${o.fromVerse}–${o.toVerse}');
    }
    return '${o.from}:${o.fromVerse}–${o.to}:${o.toVerse}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = cs.onSurface.withValues(alpha: 0.6);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_t('${book.fullName} 소개', 'About ${book.eng}')),
        centerTitle: true,
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  intro.category,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                english
                    ? '${book.isOldTestament ? 'Old' : 'New'} Testament · ${book.chapters} ${book.name == '시' ? 'psalms' : book.chapters == 1 ? 'chapter' : 'chapters'}'
                    : '${book.isOldTestament ? '구약' : '신약'} · ${book.chapters}$_unit',
                style: TextStyle(fontSize: 13, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _title,
            style: TextStyle(
              fontFamily: 'ChosunCentennial',
              fontSize: 34,
              height: 1.2,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _t(book.eng, book.fullName),
            style: TextStyle(fontSize: 14, letterSpacing: 1, color: muted),
          ),
          const SizedBox(height: 18),
          Text(
            keepWords(intro.summary),
            style: TextStyle(fontSize: 16, height: 1.7, color: cs.onSurface),
          ),
          _Section(
            title: _t('기본 정보', 'At a Glance'),
            child: _Panel(
              child: Column(
                children: [
                  for (final (i, (label, value)) in [
                    (_t('저자', 'Author'), intro.author),
                    (_t('기록 시기', 'Date'), intro.date),
                    (_t('기록 장소', 'Place'), intro.place),
                    (_t('대상 독자', 'Audience'), intro.audience),
                  ].indexed) ...[
                    if (i > 0)
                      Divider(
                          height: 1, color: cs.outline.withValues(alpha: 0.5)),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 76,
                            child: Text(
                              label,
                              style: TextStyle(fontSize: 14, color: muted),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              keepWords(value),
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                fontWeight: FontWeight.w500,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          _Section(
            title: _t('핵심 주제', 'Key Themes'),
            child: Column(
              children: [
                for (final (i, t) in intro.themes.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: cs.onPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                keepWords(t.body),
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.55,
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          _Section(
            title: _t('핵심 구절', 'Key Verses'),
            child: FutureBuilder<Map<String, String>>(
              future: english
                  ? BibleLoader.loadEnglishBible()
                  : BibleLoader.loadKoreanBible(),
              builder: (context, snap) => Column(
                children: [
                  for (final (i, v) in intro.keyVerses.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Stack(
                        children: [
                          _Panel(
                            onTap: () {
                              _VerseTapHint.markSeen();
                              onOpenVerse(v.chapter, v.verse);
                            },
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Container(width: 3, color: cs.primary),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          keepWords([
                                            for (var n = v.verse;
                                                n <= (v.toVerse ?? v.verse);
                                                n++)
                                              snap.data?[
                                                      '${book.getLocalizedName(!english)}${v.chapter}:$n'] ??
                                                  '',
                                          ].join(' ')),
                                          style: TextStyle(
                                            fontFamily: 'ChosunCentennial',
                                            fontSize: 16,
                                            height: 1.7,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '$_title ${v.chapter}:${v.verse}'
                                          '${v.toVerse == null ? '' : '–${v.toVerse}'}',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: cs.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // 처음 온 사용자에게 첫 구절을 눌러 보라고 손가락으로 알려 준다
                          if (i == 0)
                            Positioned(
                              right: 10,
                              bottom: 0,
                              child: _VerseTapHint(
                                label: _t('눌러서 본문 보기', 'Tap to read'),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          _Section(
            title: _t('구성', 'Outline'),
            child: _Panel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, o) in intro.outline.indexed) ...[
                    if (i > 0)
                      Divider(
                          height: 1, color: cs.outline.withValues(alpha: 0.5)),
                    InkWell(
                      onTap: () => o.fromVerse == null
                          ? onOpenChapter(o.from)
                          : onOpenVerse(o.from, o.fromVerse!),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 96,
                              child: Text(
                                _range(o),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: cs.primary,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    o.title,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    o.body,
                                    style:
                                        TextStyle(fontSize: 13, color: muted),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: muted),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: AttentionGlow(
            child: FilledButton(
          onPressed: () => onOpenChapter(1),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            textStyle: const TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 16,
                fontWeight: FontWeight.w600),
          ),
          child: Text(_t('1장부터 읽기', 'Start at Chapter 1')),
        )),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );
}

class _Panel extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  const _Panel({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: cs.outline.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: onTap == null ? padding : const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}

/// 책 소개를 처음 연 사용자에게 핵심 구절을 누를 수 있다고 알려 주는 손가락 안내.
/// 첫 번째 핵심 구절 카드 위에 얹으며, 터치는 막지 않아 카드를 그대로 누를 수 있다.
/// 핵심 구절을 한 번 누르면([markSeen]) 다음부터는 나오지 않는다.
class _VerseTapHint extends StatefulWidget {
  final String label;
  const _VerseTapHint({required this.label});

  static const _key = 'book_intro_verse_tap_hint_shown';

  static Future<void> markSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, true);
    } catch (_) {}
  }

  @override
  State<_VerseTapHint> createState() => _VerseTapHintState();
}

class _VerseTapHintState extends State<_VerseTapHint>
    with SingleTickerProviderStateMixin {
  bool _show = false;

  // 한 주기: 오른쪽 아래에서 다가와 톡 누르고, 잠깐 머물렀다가 천천히 물러난다.
  // 끝 위치 = 시작 위치라 반복해도 튀지 않는다
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  static const _iconSize = 34.0;

  /// 아이콘 안에서 검지 끝의 위치(비율). 물결이 여기서 퍼진다
  static const _tip = Offset(0.42, 0.1);

  /// 0~1 구간 [a, b]에서의 진행도
  static double _seg(double t, double a, double b) =>
      ((t - a) / (b - a)).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_VerseTapHint._key) ?? false) return;
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() => _show = true);
    if (!MediaQuery.of(context).disableAnimations) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          // 0~0.28 다가오기 → 0.28~0.36 누르기 → 0.36~0.48 떼기
          // → 0.48~0.72 머물기 → 0.72~1 천천히 물러나기
          final approach = Curves.easeOutCubic.transform(_seg(t, 0, 0.28)) *
              (1 - Curves.easeInOutSine.transform(_seg(t, 0.72, 1)));
          final press = t < 0.36
              ? Curves.easeInQuad.transform(_seg(t, 0.28, 0.36))
              : 1 - Curves.easeOutCubic.transform(_seg(t, 0.36, 0.48));
          // 누른 순간 손끝에서 물결이 퍼지며 옅어진다
          final ripple = Curves.easeOutCubic.transform(_seg(t, 0.3, 0.75));
          final showRipple = t > 0.3 && t < 0.75;

          // 멀리 있을 때는 오른쪽 아래에 비스듬히, 닿으면 똑바로
          final away = 1 - approach;
          final dx = 7 * away;
          final dy = 9 * away + 1.5 * press;
          final tilt = 0.18 * away;
          // 화면에 가까울수록 그림자가 짧고 진해진다
          final shadowLift = 1 - press;

          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 46,
                height: 50,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 손끝 자리에서 퍼지는 물결 (손가락보다 아래에 그린다)
                    if (showRipple)
                      Positioned(
                        left: 4 + _iconSize * _tip.dx - (6 + 16 * ripple),
                        top: 6 + _iconSize * _tip.dy - (6 + 16 * ripple),
                        child: Container(
                          width: 2 * (6 + 16 * ripple),
                          height: 2 * (6 + 16 * ripple),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.primary
                                .withValues(alpha: 0.28 * (1 - ripple)),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 4,
                      top: 6,
                      child: Transform.translate(
                        offset: Offset(dx, dy),
                        child: Transform.rotate(
                          angle: tilt,
                          // 손목 쪽을 축으로 기울고, 누를 때 손끝 쪽이 살짝 눌린다
                          alignment: Alignment.bottomCenter,
                          child: Transform.scale(
                            scale: 1 - 0.07 * press,
                            alignment:
                                Alignment(_tip.dx * 2 - 1, _tip.dy * 2 - 1),
                            child: Icon(
                              Icons.pan_tool_alt_rounded,
                              size: _iconSize,
                              color: cs.onSurface.withValues(alpha: 0.88),
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(
                                      alpha: 0.12 + 0.1 * (1 - shadowLift)),
                                  blurRadius: 2 + 5 * shadowLift,
                                  offset: Offset(1, 1 + 3 * shadowLift),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
