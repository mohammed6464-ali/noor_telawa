/*import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

class SurahListenPage extends StatefulWidget {
  final int surahIndex;
  final String surahName;
  final int ayatCount;
  final String readerId;
  final String readerName;

  const SurahListenPage({
    super.key,
    required this.surahIndex,
    required this.surahName,
    required this.ayatCount,
    required this.readerId,
    required this.readerName,
  });

  @override
  State<SurahListenPage> createState() => _SurahListenPageState();
}

class _SurahListenPageState extends State<SurahListenPage> {
  // ================= COLORS =================
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color lightGreen = Color(0xFF9CD6A0);
  static const Color bgColor = Color(0xFFF7F7F7);
  static const Color highlightColor = Color(0xFFFFF3B0);

  final AudioPlayer _player = AudioPlayer();
  final ScrollController _scrollController = ScrollController();

  List<String> surahAyat = [];
  int currentAyahIndex = -1;
  Duration totalDuration = Duration.zero;

  /// فهارس بداية السور
  static const List<int> ayahStartIndex = [
    0, 7, 293, 493, 669, 789, 954, 1160, 1235, 1364, 1473, 1596,
    1707, 1750, 1802, 1901, 2029, 2141, 2250, 2348, 2483, 2595,
    2673, 2791, 2855, 2932, 3159, 3252, 3340, 3409, 3469, 3503,
    3533, 3606, 3660, 3705, 3788, 3970, 4058, 4133, 4218, 4272,
    4325, 4414, 4473, 4510, 4545, 4583, 4612, 4630, 4675, 4735,
    4784, 4846, 4901, 4979, 5075, 5104, 5126, 5150, 5163, 5177,
    5188, 5199, 5217, 5229, 5241, 5271, 5323, 5375, 5419, 5447,
    5475, 5496, 5551, 5591, 5622, 5673, 5716, 5758, 5800, 5829,
    5848, 5884, 5909, 5931, 5948, 5967, 5993, 6023, 6043, 6058,
    6079, 6090, 6098, 6106, 6125, 6130, 6138, 6146, 6157, 6163,
    6171, 6179, 6188, 6193, 6197, 6204, 6207, 6213, 6216, 6221,
    6225, 6230, 6236,
  ];

  @override
  void initState() {
    super.initState();
    _loadAudio();
    _loadSurahText();
    _listenToAudio();
  }

  // ================= AUDIO =================
  String _audioUrl() {
    final file = widget.surahIndex.toString().padLeft(3, '0');
    return '${widget.readerId}$file.mp3';
  }

  Future<void> _loadAudio() async {
    await _player.setUrl(_audioUrl());
  }

  void _listenToAudio() {
    _player.durationStream.listen((d) {
      if (d != null) totalDuration = d;
    });

    _player.positionStream.listen((pos) {
      if (totalDuration.inMilliseconds == 0) return;

      final ayahDuration =
          totalDuration.inMilliseconds / widget.ayatCount;

      final index =
          (pos.inMilliseconds / ayahDuration).floor();

      if (index != currentAyahIndex &&
          index >= 0 &&
          index < surahAyat.length) {
        setState(() => currentAyahIndex = index);

        _scrollController.animateTo(
          index * 70.0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  // ================= HELPERS =================
  String toArabicNumber(int number) {
    const arabic = ['٠','١','٢','٣','٤','٥','٦','٧','٨','٩'];
    return number.toString().split('').map((e) => arabic[int.parse(e)]).join();
  }

  String cleanAyah(String line) {
    final parts = line.split('|');
    if (parts.length < 3) return '';
    return parts[2].trim();
  }

  Future<void> _loadSurahText() async {
    final text = await rootBundle.loadString('assets/quran/quran-uthmani.txt');
    final allLines = text.split('\n');

    final start = ayahStartIndex[widget.surahIndex - 1];
    final end = start + widget.ayatCount;

    setState(() {
      surahAyat = allLines
          .sublist(start, end)
          .map(cleanAyah)
          .where((a) => a.isNotEmpty)
          .toList();
    });
  }

  @override
  void dispose() {
    _player.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // ================= TOP BAR =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: primaryGreen),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'AI-tilawa',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: primaryGreen,
                    ),
                  ),
                ],
              ),
            ),

            // ================= HEADER =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 170,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [primaryGreen, lightGreen],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                    const Spacer(),
                    const Center(
                      child: Text(
                        '﷽',
                        style: TextStyle(
                          fontFamily: 'AmiriQuran',
                          fontSize: 28,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // ================= ACTION BAR =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 54,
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
                child: StreamBuilder<bool>(
                  stream: _player.playingStream,
                  builder: (context, snap) {
                    final isPlaying = snap.data ?? false;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        IconButton(
                          icon: Icon(
                            isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 30,
                            color: primaryGreen,
                          ),
                          onPressed: () async {
                            isPlaying
                                ? await _player.pause()
                                : await _player.play();
                          },
                        ),
                        const Text(
                          '100%',
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: primaryGreen,
                          ),
                        ),
                        const Icon(Icons.menu_book_outlined,
                            color: primaryGreen),
                        const Icon(Icons.mic_none_rounded,
                            color: primaryGreen),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 18),

            // ================= SURAH TEXT =================
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                child: RichText(
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.justify,
                  text: TextSpan(
                    children: List.generate(surahAyat.length, (index) {
                      final isActive = index == currentAyahIndex;

                      return TextSpan(
                        children: [
                          TextSpan(
                            text: surahAyat[index],
                            style: TextStyle(
                              fontFamily: 'AmiriQuran',
                              fontSize: 28,
                              height: 2.3,
                              color: Colors.black,
                              backgroundColor:
                                  isActive ? highlightColor : null,
                            ),
                          ),
                          TextSpan(
                            text: ' ﴿${toArabicNumber(index + 1)}﴾ ',
                            style: TextStyle(
                              fontFamily: 'AmiriQuran',
                              fontSize: 22,
                              height: 2.3,
                              color: primaryGreen.withOpacity(0.75),
                              backgroundColor:
                                  isActive ? highlightColor : null,
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}*/
