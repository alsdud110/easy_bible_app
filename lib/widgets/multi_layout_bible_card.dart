import 'package:flutter/material.dart';
import '../models/bible_card_layout.dart';
import 'bible_card_layouts/card_designs.dart';

/// 다양한 레이아웃을 지원하는 성경 카드
class MultiLayoutBibleCard extends StatelessWidget {
  final String verse;
  final String reference;
  final CardLayoutType layoutType;
  final String shareTitle;

  const MultiLayoutBibleCard({
    super.key,
    required this.verse,
    required this.reference,
    this.layoutType = CardLayoutType.paper,
    required this.shareTitle,
  });

  @override
  Widget build(BuildContext context) => BibleCardDesign(
        type: layoutType,
        verse: verse,
        reference: reference,
        shareTitle: shareTitle,
      );
}
