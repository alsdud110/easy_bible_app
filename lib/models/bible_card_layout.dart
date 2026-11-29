import 'package:flutter/material.dart';

/// 성경 카드 레이아웃 타입. 저장은 인덱스로 한다.
enum CardLayoutType {
  paper, // 종이
  ink, // 먹
  burgundy, // 가름끈
  sage, // 세이지
  dawn, // 새벽
  frame, // 액자
  editorial, // 매거진
  split, // 스플릿
  arch, // 아치
  night, // 밤하늘
}

/// 카드 레이아웃 정보
class BibleCardLayout {
  final CardLayoutType type;
  final String name;
  final String description;
  final IconData icon;

  const BibleCardLayout({
    required this.type,
    required this.name,
    required this.description,
    required this.icon,
  });

  static const List<BibleCardLayout> layouts = [
    BibleCardLayout(
      type: CardLayoutType.paper,
      name: '종이',
      description: '미색 종이에 담은 말씀',
      icon: Icons.description_outlined,
    ),
    BibleCardLayout(
      type: CardLayoutType.ink,
      name: '먹',
      description: '짙은 바탕과 금박',
      icon: Icons.dark_mode_outlined,
    ),
    BibleCardLayout(
      type: CardLayoutType.burgundy,
      name: '가름끈',
      description: '성경책 가름끈의 버건디',
      icon: Icons.bookmark_outline,
    ),
    BibleCardLayout(
      type: CardLayoutType.sage,
      name: '세이지',
      description: '차분한 옅은 초록',
      icon: Icons.spa_outlined,
    ),
    BibleCardLayout(
      type: CardLayoutType.dawn,
      name: '새벽',
      description: '번지는 새벽빛',
      icon: Icons.wb_twilight,
    ),
    BibleCardLayout(
      type: CardLayoutType.frame,
      name: '액자',
      description: '가는 테두리의 흰 카드',
      icon: Icons.crop_square,
    ),
    BibleCardLayout(
      type: CardLayoutType.editorial,
      name: '매거진',
      description: '출처를 크게, 잡지처럼',
      icon: Icons.article_outlined,
    ),
    BibleCardLayout(
      type: CardLayoutType.split,
      name: '스플릿',
      description: '위아래로 나눈 두 색',
      icon: Icons.splitscreen_outlined,
    ),
    BibleCardLayout(
      type: CardLayoutType.arch,
      name: '아치',
      description: '테라코타 아치 창',
      icon: Icons.door_front_door_outlined,
    ),
    BibleCardLayout(
      type: CardLayoutType.night,
      name: '밤하늘',
      description: '남색 밤과 한 줄기 빛',
      icon: Icons.nights_stay_outlined,
    ),
  ];
}
