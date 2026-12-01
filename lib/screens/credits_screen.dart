import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// 성경 본문·글꼴·디자인 출처와 오픈소스 라이선스
class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  static const _okbRepo =
      'https://github.com/open-korean-bible/open-korean-bible';

  // (제목, 설명, [(링크 이름, 주소)])
  static const _bibles = <(String, String, List<(String, String)>)>[
    (
      '개역한글',
      '대한성서공회, 1961\n본문 데이터: Open Korean Bible 데이터셋',
      [('원본', _okbRepo)],
    ),
    (
      'Open Korean Bible (OKB) — 현대어 성경',
      '저작자: 기완\n'
          '저작권: Copyright © 2026 기완\n'
          '라이선스: Creative Commons Attribution 4.0 International (CC BY 4.0)\n\n'
          '본 성경 번역본은 CC BY 4.0 라이선스에 따라 제공됩니다.\n'
          '원본 데이터의 형식 변환, 표기 변경 또는 본문 수정이 이루어진 경우 '
          '해당 변경 사항을 별도로 명시합니다.\n\n'
          '이 앱에서의 변경 사항\n'
          '· 형식 변환: 원본 JSON을 앱의 절 단위 데이터로 변환\n'
          '· 표기 변경: 고유명사 표시({{ }})와 짝이 맞지 않는 괄호 제거\n'
          '· 표기 변경: 시편 1절 앞의 표제 제거\n'
          '· 본문 보충: 번역이 비어 있는 절은 개역한글 원문으로 채움',
      [
        ('원본', _okbRepo),
        ('라이선스 전문', 'https://creativecommons.org/licenses/by/4.0/'),
      ],
    ),
    ('KJV (King James Version)', '1769, Public Domain', []),
    (
      'WEB (World English Bible)',
      'Public Domain, eBible.org\n"World English Bible"은 eBible.org의 상표입니다.',
      [('원본', 'https://ebible.org/web/')],
    ),
    ('소제목', '개역개정판 소제목, 대한성서공회', []),
  ];

  static const _others = <(String, String, List<(String, String)>)>[
    (
      'Pretendard',
      '글꼴 · SIL Open Font License 1.1',
      [('원본', 'https://github.com/orioncactus/pretendard')],
    ),
    ('조선100년체', '글꼴 · 조선일보', []),
    ('unslop', '색상 팔레트 참고 · Damir Sokolovsky, CC BY 4.0', []),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    Widget header(String label) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),
        );

    Widget item((String, String, List<(String, String)>) e) {
      final (title, desc, links) = e;
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(desc, style: TextStyle(color: cs.onSurfaceVariant)),
            ),
            if (links.isNotEmpty)
              Wrap(
                spacing: 4,
                children: [
                  for (final (label, url) in links)
                    TextButton.icon(
                      onPressed: () => launchUrl(Uri.parse(url),
                          mode: LaunchMode.externalApplication),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: Text(label),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                ],
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('오픈소스 라이선스 및 성경 출처',
            style: theme.appBarTheme.titleTextStyle),
      ),
      body: ListView(
        padding: EdgeInsets.only(
            bottom: 24 + MediaQuery.of(context).viewPadding.bottom),
        children: [
          header('성경 본문'),
          ..._bibles.map(item),
          header('글꼴 · 디자인'),
          ..._others.map(item),
          header('오픈소스 라이선스'),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            title: const Text('앱에 쓰인 오픈소스 라이브러리',
                style: TextStyle(fontWeight: FontWeight.w600)),
            trailing: Icon(Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant),
            onTap: () async {
              final info = await PackageInfo.fromPlatform();
              if (!context.mounted) return;
              showLicensePage(
                context: context,
                applicationName: 'All in Bible',
                applicationVersion: info.version,
              );
            },
          ),
        ],
      ),
    );
  }
}
