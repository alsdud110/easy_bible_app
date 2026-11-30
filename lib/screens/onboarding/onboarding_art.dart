import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/bible_card_layout.dart';
import '../../utils/keep_words.dart';
import '../../widgets/bible_card_layouts/card_designs.dart';

/// 온보딩 그림. 공유 카드와 같은 종이·세이지·밤 색과 그림자를 쓰되,
/// 페이지마다 구도를 달리한다: 펼친 성경책 / 진행 원 / 카드 부채 / 구절 위 메모지.
/// 실제 화면 캡처가 아니라 기능을 축약해 그린 것이다. 그림 영역은 260×260.

const _paper = Color(0xFFF7F4EE);
const _ink = Color(0xFF1F1B16);
const _accent = Color(0xFF822C28);
const _muted = Color(0xFF8A8075);
const _sage = Color(0xFFE4E8DD);
const _green = Color(0xFF2F3B2A);
const _light = Color(0xFFF5F1E8);
const _gold = Color(0xFFE9C77B);

const _nightGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF1B2A48), Color(0xFF0D1424)],
);

final _shadow = [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.18),
    blurRadius: 14,
    offset: const Offset(0, 6),
  ),
];

TextStyle _label(Color c) => TextStyle(
    fontFamily: 'Pretendard',
    fontSize: 6.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: c);

TextStyle _verse(Color c, [double size = 7.5]) => TextStyle(
    fontFamily: 'ChosunCentennial', fontSize: size, height: 1.55, color: c);

TextStyle _ui(Color c, [double size = 7]) =>
    TextStyle(fontFamily: 'Pretendard', fontSize: size, color: c);

/// 그림 공통 틀: 260×260, 기기 글자 크기와 무관
class _Art extends StatelessWidget {
  final List<Widget> children;
  const _Art(this.children);

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
        child: SizedBox(
          width: 260,
          height: 260,
          child: Stack(clipBehavior: Clip.none, children: children),
        ),
      );
}

/// 작은 알약 모양 칩
Widget _chip({required Widget child, Color? color, Gradient? gradient}) =>
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _shadow,
      ),
      child: child,
    );

/// 1. 전체 성경: 왼쪽 한글·오른쪽 영어로 펼친 성경책, 위에 빠른 찾기.
/// 오른쪽 장이 주기적으로 왼쪽으로 넘어간다. 넘어가는 장의 앞면은 오른쪽 장,
/// 뒷면은 왼쪽 장과 같아서 다 넘긴 모습이 처음과 같아 끊김 없이 반복된다.
class BibleArt extends StatefulWidget {
  const BibleArt({super.key});

  @override
  State<BibleArt> createState() => _BibleArtState();
}

class _BibleArtState extends State<BibleArt>
    with SingleTickerProviderStateMixin {
  // 한 주기: 멈춤 → 넘김 → 멈춤
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  // 손끝으로 천천히 들어 올렸다가, 가운데를 빠르게 지나, 사뿐히 내려앉는 속도
  late final Animation<double> _flip = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.3, 0.72, curve: Cubic(0.45, 0.05, 0.2, 1.0)),
  );

  /// 넘어가는 장을 세로 띠로 나눈 수. 띠마다 각도를 조금씩 달리해 종이가 휘게 한다
  static const _strips = 12;

  // 책 펼친 면의 위치 (_Art 260×260 기준)
  static const _bookLeft = 18.0;
  static const _bookTop = 76.0;
  static const _pageWidth = 112.0;
  static const _pageHeight = 150.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 시스템 '애니메이션 줄이기'가 켜져 있으면 멈춘 그림으로 둔다
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _page(bool left, Widget child) => Container(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.horizontal(
            left: Radius.circular(left ? 8 : 0),
            right: Radius.circular(left ? 0 : 8),
          ),
          // 가운데 제본 쪽으로 살짝 어두워진다
          gradient: LinearGradient(
            begin: left ? Alignment.centerRight : Alignment.centerLeft,
            end: left ? Alignment.centerLeft : Alignment.centerRight,
            colors: const [Color(0xFFE6DFD2), _paper, _paper],
            stops: const [0, 0.18, 1],
          ),
        ),
        child: child,
      );

  Widget _leftPage() => _page(
        true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('요한복음 3장', style: _label(_accent)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: _accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                keepWords('16 하나님이 세상을 이처럼 사랑하사 독생자를 주셨으니'),
                style: _verse(_ink, 7),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(keepWords('17 하나님이 그 아들을 세상에 보내신 것은'),
                  style: _verse(_ink, 7)),
            ),
          ],
        ),
      );

  Widget _rightPage() => _page(
        false,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('JOHN 3', style: _label(_accent)),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(3),
              child: Text(
                '16 For God so loved the world, that he gave his only '
                'begotten Son',
                style: _verse(_ink, 7),
              ),
            ),
          ],
        ),
      );

  /// 넘김 진행 t(0~1)에서 띠마다의 각도. 0 = 오른쪽에 펼침, π = 왼쪽에 펼침.
  /// 들어 올릴 때는 바깥 가장자리가 앞서고(손끝으로 집어 넘기듯),
  /// 내려앉을 때는 가장자리가 살짝 뒤처져(공기에 받치듯) 종이가 휜다.
  List<double> _stripAngles(double t) {
    final curl = 1.3 * math.sin(math.pi * t) * (1 - 1.5 * t);
    return [
      for (var i = 0; i < _strips; i++)
        (math.pi * t + curl * ((i + 0.5) / _strips - 0.5))
            .clamp(0.0, math.pi)
            .toDouble(),
    ];
  }

  /// 띠 하나: [content]에서 제본선으로부터 [from]만큼 떨어진 곳을 잘라 보인다
  Widget _slice(Widget content, double from, double width) => SizedBox(
        width: width,
        height: _pageHeight,
        child: ClipRect(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -from,
                top: 0,
                width: _pageWidth,
                height: _pageHeight,
                child: content,
              ),
            ],
          ),
        ),
      );

  /// 넘어가는 장. 띠들을 이어 붙여 휘어진 종이를 만든다.
  /// 띠가 90°를 넘으면 뒷면(왼쪽 장을 좌우 반전한 것)을 보인다.
  Widget _turningPage(double t) {
    final angles = _stripAngles(t);
    const w = _pageWidth / _strips;
    final front = _rightPage();
    final back = Transform(
      alignment: Alignment.center,
      transform: Matrix4.diagonal3Values(-1, 1, 1),
      child: _leftPage(),
    );

    final strips = <Widget>[];
    var x = 0.0, z = 0.0;
    for (var i = 0; i < _strips; i++) {
      final a = angles[i];
      final isBack = a > math.pi / 2;
      // 세워질수록 빛을 덜 받아 어두워진다
      final shade = 0.16 * math.sin(a);
      strips.add(
        Transform(
          alignment: Alignment.centerLeft,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0016) // 원근감
            ..translateByDouble(x, 0.0, z, 1.0)
            ..rotateY(a),
          child: Stack(
            children: [
              // 띠 사이 틈이 보이지 않게 살짝 겹친다
              _slice(isBack ? back : front, i * w, w + 0.8),
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: shade),
                ),
              ),
            ],
          ),
        ),
      );
      x += w * math.cos(a);
      z -= w * math.sin(a); // 음수 = 보는 사람 쪽으로 들림
    }

    return Stack(clipBehavior: Clip.none, children: strips);
  }

  /// 넘어가는 장이 아래 장에 드리우는 그림자. 들린 쪽 장의 제본선 가까이에 진다
  Widget _castShadow(double t) {
    final strength = 0.2 * math.sin(math.pi * t);
    // 장이 덮고 있는 폭만큼 그림자가 퍼진다
    final reach = (math.cos(math.pi * t).abs() * 0.9 + 0.1).clamp(0.1, 1.0);
    final onRight = t < 0.5;
    return Row(
      children: [
        for (final right in [false, true])
          Expanded(
            child: right == onRight
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: right
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        end: right
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        colors: [
                          Colors.black.withValues(alpha: strength),
                          Colors.black.withValues(alpha: 0),
                        ],
                        stops: [0, reach],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => _Art([
        // 책 표지(두께)
        Positioned(
          left: 14,
          right: 14,
          top: 82,
          height: 150,
          child: Container(
            decoration: BoxDecoration(
              color: _accent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: _shadow,
            ),
          ),
        ),
        Positioned(
          left: _bookLeft,
          top: _bookTop,
          width: _pageWidth * 2,
          height: _pageHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _leftPage()),
              Expanded(child: _rightPage()),
            ],
          ),
        ),
        // 아래 장에 지는 그림자
        Positioned(
          left: _bookLeft,
          top: _bookTop,
          width: _pageWidth * 2,
          height: _pageHeight,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _flip,
              builder: (context, _) => _flip.value == 0 || _flip.value == 1
                  ? const SizedBox.shrink()
                  : _castShadow(_flip.value),
            ),
          ),
        ),
        // 넘어가는 장
        Positioned(
          left: _bookLeft + _pageWidth,
          top: _bookTop,
          width: _pageWidth,
          height: _pageHeight,
          child: AnimatedBuilder(
            animation: _flip,
            builder: (context, _) => _flip.value == 0 || _flip.value == 1
                ? const SizedBox.shrink()
                : _turningPage(_flip.value),
          ),
        ),
        // 가름끈
        Positioned(
          left: 140,
          top: 218,
          child: CustomPaint(
            size: const Size(9, 30),
            painter: _RibbonPainter(_accent),
          ),
        ),
        // 빠른 찾기
        Positioned(
          left: 50,
          right: 50,
          top: 36,
          child: Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: _shadow,
            ),
            child: Row(
              children: [
                const Icon(Icons.search, size: 13, color: _accent),
                const SizedBox(width: 5),
                Text('요 3:16', style: _ui(_ink, 9)),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('이동', style: _ui(Colors.white, 7)),
                ),
              ],
            ),
          ),
        ),
      ]);
}

class _RibbonPainter extends CustomPainter {
  final Color color;
  _RibbonPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width / 2, size.height - size.width * 0.6)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_RibbonPainter old) => old.color != color;
}

/// 2. 성경 읽기 플랜: 차오르는 진행 원과 오늘 분량·연속 기록 칩
class PlanArt extends StatelessWidget {
  const PlanArt({super.key});

  Widget _done(String text, Color bg, Color fg) => _chip(
        color: bg,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_rounded, size: 10, color: fg),
            const SizedBox(width: 4),
            Text(text,
                style: _ui(fg, 7.5).copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => _Art([
        Positioned(
          left: 50,
          top: 40,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: _paper,
              shape: BoxShape.circle,
              boxShadow: _shadow,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 0.34),
              // 페이지가 넘어오는 동안(앞 30%)은 기다렸다가 채운다. 안 그러면 다 차오른 뒤에 보인다.
              duration: const Duration(milliseconds: 2000),
              curve: const Interval(0.3, 1, curve: Curves.easeOutCubic),
              builder: (context, v, _) => CustomPaint(
                painter: _RingPainter(v),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('120일 성경일독', style: _label(_muted)),
                      const SizedBox(height: 2),
                      const Text('41일째',
                          style: TextStyle(
                              fontFamily: 'ChosunCentennial',
                              fontSize: 24,
                              color: _ink)),
                      Text('${(v * 100).round()}%',
                          style: _ui(_accent, 8)
                              .copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 6,
          top: 30,
          child: Transform.rotate(
            angle: 0.08,
            child: _chip(
              gradient: _nightGradient,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_fire_department_rounded,
                      size: 11, color: _gold),
                  const SizedBox(width: 3),
                  Text('연속 7일',
                      style:
                          _ui(_light, 8).copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 4,
          bottom: 52,
          child: Transform.rotate(
            angle: -0.06,
            child: _done('창세기 31–33장', _sage, _green),
          ),
        ),
        Positioned(
          right: 12,
          bottom: 28,
          child: Transform.rotate(
            angle: 0.05,
            child: _done('마태복음 11장', _paper, _accent),
          ),
        ),
      ]);
}

class _RingPainter extends CustomPainter {
  final double value;
  _RingPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
        center: size.center(Offset.zero), radius: size.width / 2 - 14);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
        rect, 0, math.pi * 2, false, p..color = _accent.withValues(alpha: 0.1));
    canvas.drawArc(
        rect, -math.pi / 2, math.pi * 2 * value, false, p..color = _accent);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}

/// 3. 오늘의 말씀 카드: 실제 공유 카드 세 장을 부채꼴로.
/// 페이지가 보이면 왼쪽 → 오른쪽 → 가운데 순으로 한 장씩 튀어나온다.
class VerseCardArt extends StatefulWidget {
  const VerseCardArt({super.key});

  @override
  State<VerseCardArt> createState() => _VerseCardArtState();
}

class _VerseCardArtState extends State<VerseCardArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  );

  @override
  void initState() {
    super.initState();
    // 페이지 넘김이 끝날 즈음 시작
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // order번째 카드의 진행도 (0~1). 카드마다 시작을 늦춘다
    Animation<double> step(int order) => CurvedAnimation(
          parent: _controller,
          curve:
              Interval(order * 0.22, order * 0.22 + 0.56, curve: Curves.linear),
        );

    Widget card(CardLayoutType type, double angle, double dx, int order,
        String verse, String reference) {
      final t = step(order);
      return AnimatedBuilder(
        animation: t,
        builder: (context, child) {
          final v = t.value;
          // 가운데서 작게 튀어나와 살짝 커졌다가 제자리로
          final pop = Curves.easeOutBack.transform(v);
          final spread = Curves.easeOutCubic.transform(v);
          return Opacity(
            opacity: (v * 3).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(dx * spread, 18 * (1 - spread)),
              child: Transform.rotate(
                angle: angle * spread,
                child: Transform.scale(scale: 0.4 + 0.6 * pop, child: child),
              ),
            ),
          );
        },
        child: _cardBody(type, verse, reference),
      );
    }

    return MediaQuery.withNoTextScaling(
      child: Stack(
        alignment: Alignment.center,
        children: [
          card(CardLayoutType.sage, -0.2, -62, 0,
              '내게 능력 주시는 자 안에서 내가 모든 것을 할 수 있느니라', '빌립보서 4:13'),
          card(CardLayoutType.night, 0.2, 62, 1,
              '수고하고 무거운 짐 진 자들아 다 내게로 오라 내가 너희를 쉬게 하리라', '마태복음 11:28'),
          card(CardLayoutType.paper, 0, 0, 2, '여호와는 나의 목자시니 내게 부족함이 없으리로다',
              '시편 23:1'),
        ],
      ),
    );
  }

  Widget _cardBody(CardLayoutType type, String verse, String reference) =>
      Container(
        width: 128,
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: _shadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: FittedBox(
          child: BibleCardDesign(
            type: type,
            verse: verse,
            reference: reference,
            shareTitle: '오늘의 말씀',
          ),
        ),
      );
}

/// 4. 묵상과 기록: 형광펜 칠한 구절 위에 테이프로 붙인 메모지
class NoteArt extends StatelessWidget {
  const NoteArt({super.key});

  @override
  Widget build(BuildContext context) => _Art([
        // 구절
        Positioned(
          left: 14,
          top: 44,
          child: Transform.rotate(
            angle: -0.05,
            child: Container(
              width: 200,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              decoration: BoxDecoration(
                color: _paper,
                borderRadius: BorderRadius.circular(10),
                boxShadow: _shadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('시편 62:5', style: _label(_accent)),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: keepWords('나의 영혼아 ')),
                      TextSpan(
                        text: keepWords('잠잠히 하나님만 바라라'),
                        style: TextStyle(
                            backgroundColor: _gold.withValues(alpha: 0.6)),
                      ),
                      TextSpan(text: keepWords(' 무릇 나의 소망이 그로부터 나오는도다')),
                    ]),
                    style: _verse(_ink, 10),
                  ),
                ],
              ),
            ),
          ),
        ),
        // 북마크
        const Positioned(
          left: 186,
          top: 28,
          child: Icon(Icons.bookmark_rounded, size: 30, color: _accent),
        ),
        // 메모지
        Positioned(
          right: 18,
          bottom: 30,
          child: Transform.rotate(
            angle: 0.07,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 112,
                  height: 96,
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
                  decoration: BoxDecoration(
                    color: _sage,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: _shadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.edit_note_rounded,
                              size: 11, color: _green),
                          const SizedBox(width: 3),
                          Text('나의 묵상', style: _label(_green)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(keepWords('조급한 마음을 내려놓고 오늘 하루를 맡겨 드리기'),
                          style: _verse(_green, 8.5)),
                    ],
                  ),
                ),
                // 테이프
                Positioned(
                  top: -7,
                  left: 36,
                  child: Transform.rotate(
                    angle: -0.08,
                    child: Container(
                      width: 40,
                      height: 14,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ]);
}
