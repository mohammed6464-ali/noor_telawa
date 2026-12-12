class VerseKey implements Comparable<VerseKey> {
  final int surah;
  final int ayah;

  const VerseKey(this.surah, this.ayah);

  factory VerseKey.parse(String key) {
    final parts = key.split(':');
    return VerseKey(int.parse(parts[0]), int.parse(parts[1]));
  }

  @override
  int compareTo(VerseKey other) =>
      surah != other.surah ? surah - other.surah : ayah - other.ayah;

  @override
  bool operator ==(Object other) =>
      other is VerseKey && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => surah * 1000 + ayah;

  @override
  String toString() => '$surah:$ayah';
}

class SurahInfo {
  final int id;
  final String nameAr;
  final String nameEn;
  final int versesCount;
  final bool isMakki;
  final int startPage;
  final int endPage;

  const SurahInfo({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.versesCount,
    required this.isMakki,
    required this.startPage,
    required this.endPage,
  });

  factory SurahInfo.fromJson(Map<String, dynamic> j) => SurahInfo(
    id: j['id'] as int,
    nameAr: j['ar'] as String,
    nameEn: j['en'] as String,
    versesCount: j['verses'] as int,
    isMakki: j['place'] == 'makkah',
    startPage: j['start'] as int,
    endPage: j['end'] as int,
  );
}

class JuzInfo {
  final int number;
  final int startPage;
  final VerseKey firstVerse;

  const JuzInfo({
    required this.number,
    required this.startPage,
    required this.firstVerse,
  });

  factory JuzInfo.fromJson(Map<String, dynamic> j) => JuzInfo(
    number: j['juz'] as int,
    startPage: j['start'] as int,
    firstVerse: VerseKey.parse(j['from'] as String),
  );
}

class PageMeta {
  final int page;
  final int juz;
  final int hizb;
  final VerseKey from;
  final VerseKey to;

  const PageMeta({
    required this.page,
    required this.juz,
    required this.hizb,
    required this.from,
    required this.to,
  });

  factory PageMeta.fromJson(Map<String, dynamic> j) => PageMeta(
    page: j['p'] as int,
    juz: j['juz'] as int,
    hizb: j['hizb'] as int,
    from: VerseKey.parse(j['from'] as String),
    to: VerseKey.parse(j['to'] as String),
  );
}

class MushafIndex {
  static const int pageCount = 604;

  final List<SurahInfo> surahs;
  final List<JuzInfo> juzs;
  final List<PageMeta> pages;

  /// Median natural width (in em) of a justified line across the Mushaf.
  final double fullWidth;

  const MushafIndex({
    required this.surahs,
    required this.juzs,
    required this.pages,
    required this.fullWidth,
  });

  factory MushafIndex.fromJson(Map<String, dynamic> j) => MushafIndex(
    surahs: (j['surahs'] as List)
        .map((e) => SurahInfo.fromJson(e as Map<String, dynamic>))
        .toList(growable: false),
    juzs: (j['juzs'] as List)
        .map((e) => JuzInfo.fromJson(e as Map<String, dynamic>))
        .toList(growable: false),
    pages: (j['pages'] as List)
        .map((e) => PageMeta.fromJson(e as Map<String, dynamic>))
        .toList(growable: false),
    fullWidth: (j['fullWidth'] as num).toDouble(),
  );

  SurahInfo surah(int id) => surahs[id - 1];

  PageMeta page(int page) => pages[page - 1];

  /// The surah shown in the page header: the one the page's first verse belongs to.
  SurahInfo surahOfPage(int page) => surah(pages[page - 1].from.surah);

  int pageOfVerse(VerseKey key) {
    for (final meta in pages) {
      if (meta.to.compareTo(key) >= 0) return meta.page;
    }
    return pageCount;
  }
}

enum MushafLineType { ayah, surahName, basmala }

class MushafWord {
  final int surah;
  final int ayah;

  /// QCF V2 glyph code(s) for this word in the page font.
  final String glyph;
  final bool isAyahEnd;

  const MushafWord({
    required this.surah,
    required this.ayah,
    required this.glyph,
    required this.isAyahEnd,
  });

  VerseKey get verse => VerseKey(surah, ayah);
}

class MushafLine {
  final int number;
  final MushafLineType type;
  final List<MushafWord> words;
  final bool centered;

  /// Surah introduced by a title or basmala line.
  final int? surah;

  const MushafLine({
    required this.number,
    required this.type,
    this.words = const [],
    this.centered = false,
    this.surah,
  });

  factory MushafLine.fromJson(Map<String, dynamic> j) {
    final n = j['n'] as int;
    switch (j['t']) {
      case 'surah':
        return MushafLine(number: n, type: MushafLineType.surahName, surah: j['s'] as int);
      case 'basmala':
        return MushafLine(number: n, type: MushafLineType.basmala, surah: j['s'] as int);
      default:
        return MushafLine(
          number: n,
          type: MushafLineType.ayah,
          centered: j['c'] as bool,
          words: (j['w'] as List)
              .map((w) => MushafWord(
                    surah: w['s'] as int,
                    ayah: w['a'] as int,
                    glyph: w['g'] as String,
                    isAyahEnd: w['e'] as bool,
                  ))
              .toList(growable: false),
        );
    }
  }
}

class MushafPageData {
  final int page;

  /// Median natural width (in em) of this page's justified lines.
  final double fullWidth;
  final List<MushafLine> lines;

  const MushafPageData({
    required this.page,
    required this.fullWidth,
    required this.lines,
  });

  factory MushafPageData.fromJson(Map<String, dynamic> j) => MushafPageData(
    page: j['p'] as int,
    fullWidth: (j['full'] as num).toDouble(),
    lines: (j['lines'] as List)
        .map((e) => MushafLine.fromJson(e as Map<String, dynamic>))
        .toList(growable: false),
  );

  bool get hasBasmala => lines.any((l) => l.type == MushafLineType.basmala);

  bool get hasSurahName => lines.any((l) => l.type == MushafLineType.surahName);
}
