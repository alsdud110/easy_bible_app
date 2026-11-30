import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/bible_data.dart';
import '../../models/book_intro.dart';
import '../../services/reading_progress_service.dart';
import 'book_intro_screen.dart';
import '../../providers/language_provider.dart';
import '../../utils/responsive_utils.dart';
import '../../widgets/breadcrumb_bar.dart';
import '../../widgets/banner_ad_widget.dart';
import '../../utils/premium_gate.dart';

class ChapterSelector extends StatefulWidget {
  final BibleData book;
  final void Function(int chapterIdx) onSelect;
  final VoidCallback onBack;
  final void Function(int bookIdx, int chapter, int verse)? onDirectNavigate;
  final Widget? bannerAdWidget;

  const ChapterSelector({
    required this.book,
    required this.onSelect,
    required this.onBack,
    this.onDirectNavigate,
    this.bannerAdWidget,
    super.key,
  });

  @override
  State<ChapterSelector> createState() => _ChapterSelectorState();
}

class _ChapterSelectorState extends State<ChapterSelector>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    _animationController.forward();
    ReadingProgress.readChapters(bibleBooks.indexOf(widget.book)).then((read) {
      if (mounted) setState(() => _read = read);
    });
  }

  /// 끝까지 읽은 장 번호
  Set<int> _read = {};

  final _intros = <bool, Future<BookIntro?>>{};
  Future<BookIntro?> _intro(bool english) => _intros.putIfAbsent(
      english, () => BookIntro.of(widget.book.fullName, english: english));

  void _openIntro(BookIntro intro, bool english) {
    final bookIdx = bibleBooks.indexOf(widget.book);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (route) => BookIntroScreen(
          book: widget.book,
          intro: intro,
          english: english,
          // 장 번호를 누를 때(절 선택 화면)와 달리 소개에서는 본문을 바로 연다.
          onOpenChapter: (chapter) {
            Navigator.of(route).pop();
            final open = widget.onDirectNavigate;
            open == null
                ? widget.onSelect(chapter - 1)
                : open(bookIdx, chapter, 1);
          },
          onOpenVerse: (chapter, verse) {
            Navigator.of(route).pop();
            widget.onDirectNavigate?.call(bookIdx, chapter, verse);
          },
        ),
      ),
    );
  }

  /// 직전 언어. 언어가 실제로 바뀔 때만 등장 애니메이션을 다시 돌린다.
  /// (부모가 다시 그려질 때마다 돌리면 장 소개에서 돌아올 때도 재생된다)
  bool? _wasKorean;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isKorean = context.watch<LanguageProvider>().isKorean;
    if (_wasKorean != null && _wasKorean != isKorean) {
      _animationController.forward(from: 0);
    }
    _wasKorean = isKorean;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final languageProvider = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          languageProvider.isKorean
              ? '${widget.book.getLocalizedFullName(true)} (장 선택)'
              : '${widget.book.getLocalizedFullName(false)} (Select Chapter)',
          style: theme.appBarTheme.titleTextStyle,
        ),
        leading: BackButton(
          onPressed: widget.onBack,
          color: theme.appBarTheme.iconTheme?.color,
        ),
        actions: [
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return RotationTransition(
                  turns: animation,
                  child: FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                );
              },
              child: Text(
                languageProvider.isKorean ? 'Eng' : '한',
                key: ValueKey(languageProvider.isKorean),
                style: TextStyle(
                  fontSize: ResponsiveUtils.buttonFontSize(context),
                  fontWeight: FontWeight.w600,
                  color: theme.appBarTheme.iconTheme?.color ?? cs.onSurface,
                ),
              ),
            ),
            tooltip: languageProvider.isKorean ? 'English' : '한글',
            onPressed: () async {
              final next = languageProvider.nextLanguage;
              final allowed = await ensureBibleLanguageUnlocked(context, next);
              if (!allowed) return;
              await languageProvider.toggleLanguage();
            },
          ),
        ],
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: theme.appBarTheme.elevation ?? 0,
        scrolledUnderElevation: theme.appBarTheme.scrolledUnderElevation ?? 0,
        centerTitle: theme.appBarTheme.centerTitle ?? true,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Column(
            children: [
              BreadcrumbBar(
                items: [
                  BreadcrumbItem(
                    label: languageProvider.isKorean ? '홈' : 'Home',
                    onTap: widget.onBack,
                  ),
                  BreadcrumbItem(
                    label: widget.book
                        .getLocalizedFullName(languageProvider.isKorean),
                    onTap: () {},
                    isActive: true,
                  ),
                ],
              ),
              FutureBuilder<BookIntro?>(
                future: _intro(languageProvider.isEnglish),
                builder: (context, snap) => snap.data == null
                    ? const SizedBox.shrink()
                    : _IntroEntry(
                        title: languageProvider.isEnglish
                            ? 'About ${widget.book.eng}'
                            : '${widget.book.fullName} 소개',
                        intro: snap.data!,
                        onTap: () =>
                            _openIntro(snap.data!, languageProvider.isEnglish),
                      ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.37,
                  ),
                  itemCount: widget.book.chapters,
                  itemBuilder: (context, i) {
                    return TweenAnimationBuilder<double>(
                      duration: Duration(milliseconds: 900 + (i * 60)),
                      tween: Tween(begin: 0.0, end: 1.0),
                      curve: Curves.easeOutBack,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: 0.7 + (value * 0.3),
                          child: Opacity(
                            opacity: value.clamp(0.0, 1.0),
                            child: child,
                          ),
                        );
                      },
                      child: GestureDetector(
                        onTap: () => widget.onSelect(i),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _read.contains(i + 1)
                                ? Color.alphaBlend(
                                    cs.primary.withValues(alpha: 0.14),
                                    cs.surface)
                                : cs.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: cs.secondary.withOpacity(0.33)),
                            boxShadow: [
                              BoxShadow(
                                color: cs.secondary.withOpacity(0.09),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Stack(
                            fit: StackFit.expand,
                            alignment: Alignment.center,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${i + 1}',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize:
                                        ResponsiveUtils.bodyFontSize(context),
                                    color: cs.primary,
                                  ),
                                ),
                              ),
                              if (_read.contains(i + 1))
                                Positioned(
                                  top: 2,
                                  right: 3,
                                  child: Icon(Icons.check_rounded,
                                      size: 11, color: cs.primary),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // 부모에서 전달받은 배너 위젯 사용 (없으면 새로 생성)
              widget.bannerAdWidget ?? const BannerAdWidget(),
            ],
          ),
        ),
      ),
    );
  }
}

/// 장 목록 위의 책 소개 바로가기
class _IntroEntry extends StatelessWidget {
  final String title;
  final BookIntro intro;
  final VoidCallback onTap;
  const _IntroEntry({
    required this.title,
    required this.intro,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Material(
        color: cs.primary.withValues(alpha: 0.07),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: cs.primary.withValues(alpha: 0.18)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
            child: Row(
              children: [
                Icon(Icons.menu_book_outlined, color: cs.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        intro.summary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: cs.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
