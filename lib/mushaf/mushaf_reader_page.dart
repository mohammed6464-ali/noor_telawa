import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tilawa_pages/tafsier.dart';
import 'mushaf_models.dart';
import 'mushaf_repository.dart';
import 'reading_progress.dart';
import 'widgets/mushaf_ornaments.dart';
import 'widgets/mushaf_page.dart';

/// Full Madani Mushaf reader (KFGQPC QCF V2, 604 pages).
///
/// Pages are rendered from original line/word glyph data — never from
/// screen-dependent text wrapping. Navigation opens any Madani page so a
/// surah that starts mid-page keeps the preceding verses on that page.
class MushafReaderPage extends StatefulWidget {
  const MushafReaderPage({
    super.key,
    this.initialPage = 1,
    this.highlightVerse,
  });

  /// Madani page number in `1..604`.
  final int initialPage;
  final VerseKey? highlightVerse;

  @override
  State<MushafReaderPage> createState() => _MushafReaderPageState();
}

class _MushafReaderPageState extends State<MushafReaderPage> {
  final _repo = MushafRepository.instance;
  final _progress = ReadingProgress.instance;

  late final PageController _controller;
  MushafIndex? _index;
  MushafGeometry? _geometry;
  Object? _error;

  late int _page;
  bool _chromeVisible = true;
  VerseKey? _highlighted;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage.clamp(1, MushafIndex.pageCount);
    _highlighted = widget.highlightVerse;
    _controller = PageController(initialPage: _page - 1);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      await _progress.load();
      final index = await _repo.index();
      await _repo.ensureSuraNamesFont();
      await _repo.preparePage(_page);
      _repo.prefetch(_page);
      if (!mounted) return;
      setState(() {
        _index = index;
        _geometry = MushafGeometry(index.fullWidth);
        _error = null;
      });
      await _progress.setLastPage(_page);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    final page = index + 1;
    setState(() {
      _page = page;
      _highlighted = null;
    });
    _repo.prefetch(page);
    _progress.setLastPage(page);
  }

  void _toggleChrome() {
    setState(() => _chromeVisible = !_chromeVisible);
  }

  Future<void> _goToPage(int page) async {
    final target = page.clamp(1, MushafIndex.pageCount);
    if (!_controller.hasClients) return;
    await _controller.animateToPage(
      target - 1,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _showJumpSheet() async {
    final index = _index;
    if (index == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _JumpSheet(
        index: index,
        currentPage: _page,
        onJump: (page) {
          Navigator.pop(ctx);
          _goToPage(page);
        },
      ),
    );
  }

  Future<void> _onVerseLongPress(VerseKey verse) async {
    setState(() => _highlighted = verse);
    final index = _index!;
    final surah = index.surah(verse.surah);
    final text = await _repo.verseText(verse);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final bookmarked = _progress.isVerseBookmarked(verse);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'سورة ${surah.nameAr} · آية ${toArabicDigits(verse.ayah)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (text != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: 20,
                      height: 1.8,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      avatar: Icon(
                        bookmarked ? Icons.bookmark : Icons.bookmark_border,
                        size: 18,
                      ),
                      label: Text(bookmarked ? 'إزالة العلامة' : 'علامة مرجعية'),
                      onPressed: () async {
                        await _progress.toggleVerseBookmark(verse, _page);
                        if (ctx.mounted) Navigator.pop(ctx);
                        setState(() {});
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text('التفسير'),
                      onPressed: () {
                        Navigator.pop(ctx);
                        openTafsirBottomSheet(
                          context: context,
                          surahNumber: verse.surah,
                          surahName: surah.nameAr,
                        );
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('نسخ'),
                      onPressed: text == null
                          ? null
                          : () async {
                              await Clipboard.setData(ClipboardData(text: text));
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('تم نسخ الآية')),
                              );
                            },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = MushafPalette.of(context);
    final index = _index;
    final geometry = _geometry;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: palette == MushafPalette.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: palette.background,
        body: SafeArea(
          child: _error != null
              ? _ErrorView(error: _error!, onRetry: _bootstrap)
              : index == null || geometry == null
                  ? Center(
                      child: CircularProgressIndicator(color: palette.frame),
                    )
                  : Stack(
                      children: [
                        Positioned.fill(
                          child: PageView.builder(
                            controller: _controller,
                            // Physical mushaf: page 1 on the right.
                            reverse: true,
                            itemCount: MushafIndex.pageCount,
                            onPageChanged: _onPageChanged,
                            itemBuilder: (context, i) {
                              final page = i + 1;
                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _toggleChrome,
                                child: _MushafPageSlot(
                                  page: page,
                                  index: index,
                                  geometry: geometry,
                                  palette: palette,
                                  highlighted:
                                      page == _page ? _highlighted : null,
                                  onVerseLongPress: _onVerseLongPress,
                                ),
                              );
                            },
                          ),
                        ),
                        if (_chromeVisible) ...[
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: _TopBar(
                              palette: palette,
                              page: _page,
                              surahName: index.surahOfPage(_page).nameAr,
                              bookmarked: _progress.isPageBookmarked(_page),
                              onBack: () => Navigator.maybePop(context),
                              onJump: _showJumpSheet,
                              onBookmark: () async {
                                await _progress.togglePageBookmark(_page);
                                setState(() {});
                              },
                              onTafsir: () {
                                final surah = index.surahOfPage(_page);
                                openTafsirBottomSheet(
                                  context: context,
                                  surahNumber: surah.id,
                                  surahName: surah.nameAr,
                                );
                              },
                              onInfo: () => _showCredits(context),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: _BottomBar(
                              palette: palette,
                              page: _page,
                              onPrev: _page > 1 ? () => _goToPage(_page - 1) : null,
                              onNext: _page < MushafIndex.pageCount
                                  ? () => _goToPage(_page + 1)
                                  : null,
                              onJump: _showJumpSheet,
                            ),
                          ),
                        ],
                      ],
                    ),
        ),
      ),
    );
  }

  void _showCredits(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'مصدر المصحف',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'مصحف المدينة النبوية برواية حفص عن عاصم (604 صفحات).\n'
          'الخطوط والبيانات من مجمع الملك فهد لطباعة المصحف الشريف عبر '
          'Quran Foundation (QCF V2).\n'
          'Quran fonts provided by Quran Foundation.',
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(fontFamily: 'Tajawal', height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('حسناً', style: TextStyle(fontFamily: 'Tajawal')),
          ),
        ],
      ),
    );
  }
}

class _MushafPageSlot extends StatefulWidget {
  const _MushafPageSlot({
    required this.page,
    required this.index,
    required this.geometry,
    required this.palette,
    this.highlighted,
    this.onVerseLongPress,
  });

  final int page;
  final MushafIndex index;
  final MushafGeometry geometry;
  final MushafPalette palette;
  final VerseKey? highlighted;
  final void Function(VerseKey verse)? onVerseLongPress;

  @override
  State<_MushafPageSlot> createState() => _MushafPageSlotState();
}

class _MushafPageSlotState extends State<_MushafPageSlot>
    with AutomaticKeepAliveClientMixin {
  MushafPageData? _data;
  Object? _error;

  @override
  bool get wantKeepAlive => false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _MushafPageSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page) _load();
  }

  Future<void> _load() async {
    try {
      final data = await MushafRepository.instance.preparePage(widget.page);
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final data = _data;
    if (_error != null) {
      return Center(
        child: Text(
          'تعذر تحميل الصفحة ${widget.page}',
          style: TextStyle(color: widget.palette.label, fontFamily: 'Tajawal'),
        ),
      );
    }
    if (data == null) {
      return Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: widget.palette.frame,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = widget.geometry.size;
        final scaleW = constraints.maxWidth / size.width;
        final scaleH = constraints.maxHeight / size.height;
        final scale = scaleW < scaleH ? scaleW : scaleH;
        return ColoredBox(
          color: widget.palette.background,
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 3.2,
            boundaryMargin: const EdgeInsets.all(48),
            child: Center(
              child: SizedBox(
                width: size.width * scale,
                height: size.height * scale,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: MushafPage(
                    data: data,
                    index: widget.index,
                    geometry: widget.geometry,
                    palette: widget.palette,
                    basmala: MushafRepository.instance.basmalaWords,
                    highlighted: widget.highlighted,
                    onVerseLongPress: widget.onVerseLongPress,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.palette,
    required this.page,
    required this.surahName,
    required this.bookmarked,
    required this.onBack,
    required this.onJump,
    required this.onBookmark,
    required this.onTafsir,
    required this.onInfo,
  });

  final MushafPalette palette;
  final int page;
  final String surahName;
  final bool bookmarked;
  final VoidCallback onBack;
  final VoidCallback onJump;
  final VoidCallback onBookmark;
  final VoidCallback onTafsir;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.paper.withValues(alpha: 0.94),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: 'رجوع',
              onPressed: onBack,
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: palette.label),
            ),
            Expanded(
              child: GestureDetector(
                onTap: onJump,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'سورة $surahName',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: palette.label,
                      ),
                    ),
                    Text(
                      'صفحة ${toArabicDigits(page)}',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12,
                        color: palette.label.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'التفسير',
              onPressed: onTafsir,
              icon: Icon(Icons.menu_book_outlined, color: palette.label),
            ),
            IconButton(
              tooltip: 'علامة',
              onPressed: onBookmark,
              icon: Icon(
                bookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: palette.label,
              ),
            ),
            IconButton(
              tooltip: 'عن المصحف',
              onPressed: onInfo,
              icon: Icon(Icons.info_outline, color: palette.label),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.palette,
    required this.page,
    required this.onPrev,
    required this.onNext,
    required this.onJump,
  });

  final MushafPalette palette;
  final int page;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback onJump;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.paper.withValues(alpha: 0.94),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            // Next page is to the left in a physical RTL mushaf.
            IconButton(
              tooltip: 'الصفحة التالية',
              onPressed: onNext,
              icon: Icon(Icons.chevron_left_rounded, color: palette.label, size: 30),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: onJump,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.label,
                  side: BorderSide(color: palette.frame.withValues(alpha: 0.45)),
                ),
                child: Text(
                  'انتقل · ${toArabicDigits(page)} / ${toArabicDigits(MushafIndex.pageCount)}',
                  style: const TextStyle(fontFamily: 'Tajawal'),
                ),
              ),
            ),
            IconButton(
              tooltip: 'الصفحة السابقة',
              onPressed: onPrev,
              icon: Icon(Icons.chevron_right_rounded, color: palette.label, size: 30),
            ),
          ],
        ),
      ),
    );
  }
}

class _JumpSheet extends StatefulWidget {
  const _JumpSheet({
    required this.index,
    required this.currentPage,
    required this.onJump,
  });

  final MushafIndex index;
  final int currentPage;
  final ValueChanged<int> onJump;

  @override
  State<_JumpSheet> createState() => _JumpSheetState();
}

class _JumpSheetState extends State<_JumpSheet> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late final TextEditingController _pageCtrl;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _pageCtrl = TextEditingController(text: '${widget.currentPage}');
  }

  @override
  void dispose() {
    _tabs.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.72,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'الانتقال في المصحف',
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            TabBar(
              controller: _tabs,
              labelStyle: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w700),
              tabs: const [
                Tab(text: 'صفحة'),
                Tab(text: 'سورة'),
                Tab(text: 'جزء'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _PageJump(
                    controller: _pageCtrl,
                    onJump: widget.onJump,
                  ),
                  ListView.builder(
                    itemCount: widget.index.surahs.length,
                    itemBuilder: (context, i) {
                      final s = widget.index.surahs[i];
                      return ListTile(
                        title: Text(
                          '${toArabicDigits(s.id)}. سورة ${s.nameAr}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontFamily: 'Tajawal'),
                        ),
                        subtitle: Text(
                          'صفحة ${toArabicDigits(s.startPage)}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontFamily: 'Tajawal', fontSize: 12),
                        ),
                        onTap: () => widget.onJump(s.startPage),
                      );
                    },
                  ),
                  ListView.builder(
                    itemCount: widget.index.juzs.length,
                    itemBuilder: (context, i) {
                      final j = widget.index.juzs[i];
                      return ListTile(
                        title: Text(
                          'الجزء ${toArabicDigits(j.number)}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontFamily: 'Tajawal'),
                        ),
                        subtitle: Text(
                          'من ${j.firstVerse} · صفحة ${toArabicDigits(j.startPage)}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontFamily: 'Tajawal', fontSize: 12),
                        ),
                        onTap: () => widget.onJump(j.startPage),
                      );
                    },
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

class _PageJump extends StatelessWidget {
  const _PageJump({required this.controller, required this.onJump});

  final TextEditingController controller;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              labelText: 'رقم الصفحة (1–604)',
              border: OutlineInputBorder(),
            ),
            style: const TextStyle(fontFamily: 'Tajawal', fontSize: 20),
            onSubmitted: (v) {
              final n = int.tryParse(v.trim());
              if (n != null) onJump(n);
            },
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(controller.text.trim());
              if (n != null) onJump(n);
            },
            child: const Text('انتقال', style: TextStyle(fontFamily: 'Tajawal')),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'تعذر فتح المصحف',
              style: TextStyle(fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              '$error',
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Tajawal', fontSize: 13),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Tajawal')),
            ),
          ],
        ),
      ),
    );
  }
}
