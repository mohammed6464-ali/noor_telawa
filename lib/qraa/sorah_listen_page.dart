// ignore_for_file: unused_field

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

class SurahListenPage extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  final String readerId;
  final String readerName;

  const SurahListenPage({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.readerId,
    required this.readerName,
  });

  @override
  State<SurahListenPage> createState() => _SurahListenPageState();
}

class _SurahListenPageState extends State<SurahListenPage> {
  final AudioPlayer _player = AudioPlayer();
  final PageController _pageController = PageController();

  bool loading = true;
  bool showBottomBar = true;
  
  // ✅ لمتابعة الصفحة الحالية للتحكم في ظهور البسملة
  int _currentPageIndex = 0;

  // ✅ السرعة (كاملة)
  double playbackSpeed = 1.0;

  // ✅ لتقليل التهنيج أثناء السحب
  bool _isDragging = false;

  /// نص السورة
  final Map<int, String> surahText = {};

  /// صفحات المصحف
  late List<List<dynamic>> mushafPages;

  /// صفحات السورة فقط
  late List<List<dynamic>> surahPages;

  // ================= COLORS =================
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color lightGreen = Color(0xFF9CD6A0);

  @override
  void initState() {
    super.initState();
    _loadAll();
    _loadAudio();

    // ✅ لما السورة تخلص: يقف ويرجع للبداية
    _player.playerStateStream.listen((state) async {
      if (state.processingState == ProcessingState.completed) {
        await _player.pause();
        await _player.seek(Duration.zero);
        await _player.setSpeed(playbackSpeed);
        if (mounted) setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // ================= LOAD ALL =================
  Future<void> _loadAll() async {
    await _loadSurahText();
    await _loadPages();
    surahPages = _getSurahPages();
    if (mounted) setState(() => loading = false);
  }

  // ================= AUDIO =================
  String _audioUrl() {
    final file = widget.surahNumber.toString().padLeft(3, '0');
    return '${widget.readerId}$file.mp3';
  }

  Future<void> _loadAudio() async {
    await _player.setUrl(_audioUrl());
    await _player.setSpeed(playbackSpeed);
  }

  Future<void> _playWithSpeed() async {
    await _player.setSpeed(playbackSpeed);
    await _player.play();
  }

  // ================= LOAD SURAH TEXT =================
  Future<void> _loadSurahText() async {
    final raw = await rootBundle.loadString('assets/quran/quran_text.json');
    final List<dynamic> data = json.decode(raw);

    for (final item in data) {
      if (item['surah_number'] == widget.surahNumber) {
        surahText[item['verse_number']] = item['content'];
      }
    }

    if (widget.surahNumber != 1 && widget.surahNumber != 9) {
      final firstAyah = surahText[1];
      if (firstAyah != null) {
        surahText[1] = firstAyah
            .replaceFirst(
              RegExp(r'^بِسْمِ\s*ٱللَّهِ\s*ٱلرَّحْمَـٰنِ\s*ٱلرَّحِيمِ'),
              '',
            )
            .trim();
      }
    }
  }

  // ================= LOAD PAGES =================
  Future<void> _loadPages() async {
    final raw = await rootBundle.loadString('assets/quran/quran_pages.json');
    mushafPages = List<List<dynamic>>.from(json.decode(raw));
  }

  List<List<dynamic>> _getSurahPages() {
    return mushafPages.where((page) {
      return page.any((r) => r['surah'] == widget.surahNumber);
    }).toList();
  }

  // ================= HELPERS =================
  String toArabicNumber(int number) {
    const arabic = ['٠','١','٢','٣','٤','٥','٦','٧','٨','٩'];
    return number.toString().split('').map((e) => arabic[int.parse(e)]).join();
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
  }

  // ================= BUILD PAGE =================
  // ✅ أضفنا bool isFirstPageOfSurah للتحكم في البسملة
  Widget buildMushafPage(List<dynamic> pageRanges, bool isFirstPageOfSurah) {
    final spans = <InlineSpan>[];

    for (final range in pageRanges) {
      if (range['surah'] != widget.surahNumber) continue;

      for (int ayah = range['start']; ayah <= range['end']; ayah++) {
        final text = surahText[ayah];
        if (text == null || text.isEmpty) continue;

        spans.add(
          TextSpan(
            text: text,
            style: const TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: 17,
              height: 1.9,
              color: Colors.black,
            ),
          ),
        );

        spans.add(
          TextSpan(
            text: ' ﴿${toArabicNumber(ayah)}﴾ ',
            style: TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: 14,
              color: primaryGreen.withOpacity(0.8),
            ),
          ),
        );
      }
    }

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => setState(() => showBottomBar = !showBottomBar),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFDFBF7),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              // ================= HEADER =================
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [primaryGreen, lightGreen],
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        widget.surahName,
                        style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'بصوت ${widget.readerName}',
                        style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                      // ✅ منطق إخفاء البسملة: تظهر فقط في الصفحة الأولى للسورة وبشرط ألا تكون سورة التوبة
                      if (widget.surahNumber != 9 && isFirstPageOfSurah)
                        const Column(
                          children: [
                            SizedBox(height: 10),
                            Text(
                              '﷽',
                              style: TextStyle(
                                fontFamily: 'AmiriQuran',
                                fontSize: 25,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ================= TEXT =================
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: RichText(
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.justify,
                    text: TextSpan(children: spans),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= Progress Bar =================
  Widget _buildProgressBar() {
    return StreamBuilder<Duration>(
      stream: _player.positionStream,
      builder: (context, posSnap) {
        final position = posSnap.data ?? Duration.zero;

        return StreamBuilder<Duration?>(
          stream: _player.durationStream,
          builder: (context, durSnap) {
            final duration = durSnap.data;
            final totalMs = (duration?.inMilliseconds ?? 0);
            final posMs = position.inMilliseconds;
            final max = totalMs > 0 ? totalMs.toDouble() : 1.0;
            final value = _isDragging
                ? null
                : (totalMs > 0 ? posMs.clamp(0, totalMs).toDouble() : 0.0);

            final leftText = _formatDuration(position);
            final rightText = duration == null ? '--:--' : _formatDuration(duration);

            return Column(
              children: [
                Slider(
                  min: 0,
                  max: max,
                  value: value ?? (totalMs > 0 ? posMs.clamp(0, totalMs).toDouble() : 0.0),
                  activeColor: primaryGreen,
                  inactiveColor: primaryGreen.withOpacity(0.25),
                  onChangeStart: (_) async {
                    _isDragging = true;
                    await _player.pause();
                    setState(() {});
                  },
                  onChanged: (v) async {
                    await _player.seek(Duration(milliseconds: v.toInt()));
                  },
                  onChangeEnd: (_) async {
                    _isDragging = false;
                    await _player.setSpeed(playbackSpeed);
                    await _player.play();
                    setState(() {});
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(leftText, style: const TextStyle(fontSize: 12, color: primaryGreen)),
                      Text(rightText, style: const TextStyle(fontSize: 12, color: primaryGreen)),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: primaryGreen)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              reverse: isLtr,
              itemCount: surahPages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPageIndex = index;
                });
              },
              itemBuilder: (_, i) => buildMushafPage(surahPages[i], i == 0),
            ),

            // ================= BOTTOM BAR =================
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              bottom: showBottomBar ? 20 : -160,
              left: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: primaryGreen.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildProgressBar(),
                    const SizedBox(height: 6),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: primaryGreen),
                          onPressed: () => Navigator.pop(context),
                        ),

                        StreamBuilder<bool>(
                          stream: _player.playingStream,
                          builder: (_, snap) {
                            final playing = snap.data ?? false;
                            return IconButton(
                              icon: Icon(
                                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                size: 32,
                                color: primaryGreen,
                              ),
                              onPressed: () async {
                                final completed = _player.processingState == ProcessingState.completed;
                                if (completed) {
                                  await _player.seek(Duration.zero);
                                  await _playWithSpeed();
                                } else if (playing) {
                                  await _player.pause();
                                } else {
                                  await _playWithSpeed();
                                }
                              },
                            );
                          },
                        ),

                        DropdownButton<double>(
                          value: playbackSpeed,
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(value: 0.75, child: Text('0.75x')),
                            DropdownMenuItem(value: 1.0, child: Text('1x')),
                            DropdownMenuItem(value: 1.25, child: Text('1.25x')),
                            DropdownMenuItem(value: 1.5, child: Text('1.5x')),
                          ],
                          onChanged: (v) async {
                            if (v == null) return;
                            setState(() => playbackSpeed = v);
                            await _player.setSpeed(v);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}