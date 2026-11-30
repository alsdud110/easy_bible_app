import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 꼭 눌러 주었으면 하는 버튼을 감싸는 효과.
/// 위아래로 천천히 떠다니고, 한 번 오를 때마다 빛줄기가 비스듬히 훑고 지나간다.
///
/// 앱의 버건디(주 색) 버튼 전체에 쓴다. 새 ElevatedButton·FilledButton도 이것으로 감싼다.
/// 감싼 버튼이 비활성이거나 배경이 주 색이 아니면 저절로 효과를 끈다.
/// [enabled]가 false이거나 시스템 '애니메이션 줄이기'가 켜져 있어도 감싼 버튼을 그대로 보인다.
class AttentionGlow extends StatefulWidget {
  final Widget child;

  /// 감싼 버튼의 모서리 둥글기. 빛줄기를 이 모양으로 잘라 낸다
  final double radius;

  /// 버튼 아래 퍼지는 그림자 색. 비우면 테마 주 색
  final Color? glowColor;

  final bool enabled;

  const AttentionGlow({
    super.key,
    required this.child,
    this.radius = 10,
    this.glowColor,
    this.enabled = true,
  });

  @override
  State<AttentionGlow> createState() => _AttentionGlowState();
}

class _AttentionGlowState extends State<AttentionGlow>
    with SingleTickerProviderStateMixin {
  static const _floatHeight = 5.0;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  bool get _animate =>
      widget.enabled &&
      _isActivePrimaryButton(widget.child) &&
      !MediaQuery.of(context).disableAnimations;

  /// 감싼 것이 Material 버튼이면, 눌 수 있고 배경이 테마 주 색(버건디)일 때만 효과를 준다.
  /// 비활성 버튼이나 흰 바탕·테두리 버튼은 그대로 둔다. 버튼이 아니면 항상 효과를 준다.
  bool _isActivePrimaryButton(Widget child) {
    if (child is! ButtonStyleButton) return true;
    if (!child.enabled) return false;
    final primary = Theme.of(context).colorScheme.primary;
    final explicit = child.style?.backgroundColor?.resolve(<WidgetState>{});
    if (explicit != null) return explicit.toARGB32() == primary.toARGB32();
    // 스타일에 배경색이 없으면 테마 기본값: ElevatedButton·FilledButton 모두 주 색
    return child is ElevatedButton || child is FilledButton;
  }

  void _sync() {
    if (_animate) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(AttentionGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 버튼이 활성↔비활성으로 바뀌었을 수도 있으니 매번 맞춘다
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_animate) return widget.child;

    final glow = widget.glowColor ?? Theme.of(context).colorScheme.primary;
    final radius = BorderRadius.circular(widget.radius);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        // 0 → 1 → 0 으로 오르내림
        final lift = (1 - math.cos(2 * math.pi * t)) / 2;
        // 빛줄기는 주기 앞쪽 40% 동안 왼쪽 밖 → 오른쪽 밖으로 지나간다
        final shine = (t / 0.4).clamp(0.0, 1.0);
        final shineX = -1.6 + 3.2 * Curves.easeInOut.transform(shine);

        return Transform.translate(
          offset: Offset(0, -_floatHeight * lift),
          child: DecoratedBox(
            // 높이 뜰수록 그림자가 넓고 옅게 퍼진다
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: glow.withValues(alpha: 0.35 - 0.12 * lift),
                  blurRadius: 10 + 10 * lift,
                  offset: Offset(0, 4 + 6 * lift),
                ),
              ],
            ),
            // passthrough: 바깥 크기 조건(가로 꽉 채우기 등)을 버튼에 그대로 넘긴다.
            // 기본값(loose)이면 버튼이 글자 크기만큼 줄어든다
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                child!,
                if (shine > 0 && shine < 1)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ClipRRect(
                        borderRadius: radius,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(shineX - 0.5, -1),
                              end: Alignment(shineX + 0.5, 1),
                              colors: [
                                Colors.white.withValues(alpha: 0),
                                Colors.white.withValues(alpha: 0.28),
                                Colors.white.withValues(alpha: 0),
                              ],
                              stops: const [0.3, 0.5, 0.7],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
