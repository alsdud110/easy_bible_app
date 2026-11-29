import 'package:flutter/material.dart';

import '../models/plan_progress.dart';

/// 플랜 아이콘: 책꽂이의 책 4권 중 진한 권수로 하루 읽는 양을 보여 준다 (60일 4권 … 365일 1권).
/// 높이를 고르지 않게 해서 신호 세기 막대처럼 보이지 않게 한다.
class PlanPaceIcon extends StatelessWidget {
  final PlanType planType;
  final Color color;
  final double size;

  const PlanPaceIcon({
    super.key,
    required this.planType,
    required this.color,
    this.size = 22,
  });

  int get _filled => switch (planType) {
        PlanType.day60 => 4,
        PlanType.day120 => 3,
        PlanType.day180 => 2,
        PlanType.day365 => 1,
      };

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _BarsPainter(_filled, color),
      );
}

class _BarsPainter extends CustomPainter {
  final int filled;
  final Color color;
  _BarsPainter(this.filled, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    const heights = [0.72, 0.84, 0.66, 0.78];
    final barW = s * 0.15, gap = s * 0.07;
    var x = (s - barW * 4 - gap * 3) / 2;
    for (var i = 0; i < 4; i++) {
      final h = s * heights[i];
      final bottom = s * 0.9;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, bottom - h, barW, h),
          Radius.circular(barW * 0.3),
        ),
        Paint()..color = i < filled ? color : color.withValues(alpha: 0.22),
      );
      x += barW + gap;
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.filled != filled || old.color != color;
}
