import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/subscription_provider.dart';
import '../theme/colors.dart';
import '../utils/premium_gate.dart';

/// 메인·함께 보기 번역본을 고르는 시트. 성경 읽기와 플랜 화면이 각자 설정을 넘긴다
void showBibleVersionSheet(
  BuildContext context, {
  required BibleLanguage main,
  required BibleLanguage? sub,
  required Future<void> Function(BibleLanguage) onMain,
  required Future<void> Function(BibleLanguage?) onSub,
}) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final isPremium = context.read<SubscriptionProvider>().isPremium;

  final versions = [
    (BibleLanguage.korean, '개역개정', '대한성서공회, 1998'),
    (BibleLanguage.snb, '표준새번역개정판', '대한성서공회, 2001'),
    (BibleLanguage.krv, '개역한글', '대한성서공회, 1961'),
    (BibleLanguage.okb, 'OKB 현대어', 'Open Korean Bible, 2026 · CC BY 4.0'),
    (BibleLanguage.english, 'KJV', 'King James Version, 1769'),
    (BibleLanguage.web, 'WEB', 'World English Bible · Public Domain'),
  ].where((v) => !hiddenBibleLanguages.contains(v.$1)).toList();

  // 메인·함께 보기 목록이 같은 줄 모양을 쓴다
  Widget row(String name, String desc, bool isSelected, bool isLocked,
      VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? cs.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? cs.primary
                      : cs.onSurface.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Icon(Icons.check, size: 14, color: cs.onPrimary)
                  : null,
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? cs.primary : cs.onSurface,
                  ),
                ),
                if (desc.isNotEmpty)
                  Text(
                    desc,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
            if (isLocked) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.workspace_premium_rounded,
                size: 18,
                color: QuizColors.star,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget header(String label) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: cs.onSurface.withValues(alpha: 0.6),
          ),
        ),
      );

  showModalBottomSheet(
    context: context,
    backgroundColor: cs.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: cs.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              header('메인 번역본'),
              for (final (lang, name, desc) in versions)
                row(name, desc, main == lang, lang.isPremiumOnly && !isPremium,
                    () async {
                  Navigator.pop(ctx);
                  final allowed =
                      await ensureBibleLanguageUnlocked(context, lang);
                  if (!allowed) return;
                  await onMain(lang);
                }),
              header('함께 보기 (본문 아래 흐리게)'),
              row('사용 안 함', '', sub == null, false, () {
                Navigator.pop(ctx);
                onSub(null);
              }),
              for (final (lang, name, desc) in versions)
                if (lang != main)
                  row(name, desc, sub == lang, lang.isPremiumOnly && !isPremium,
                      () async {
                    Navigator.pop(ctx);
                    final allowed =
                        await ensureBibleLanguageUnlocked(context, lang);
                    if (!allowed) return;
                    await onSub(lang);
                  }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}
