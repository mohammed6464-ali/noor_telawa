import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_noor_telawa/mushaf/mushaf_models.dart';
import 'package:flutter_application_noor_telawa/mushaf/mushaf_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MushafRepository repo;
  late MushafIndex index;

  setUpAll(() async {
    repo = MushafRepository();
    index = await repo.index();
  });

  test('Madani mushaf has 604 pages, 114 surahs, 30 juz', () {
    expect(index.pages.length, MushafIndex.pageCount);
    expect(index.surahs.length, 114);
    expect(index.juzs.length, 30);
    expect(index.fullWidth, greaterThan(0));
  });

  test('key surahs open on the printed Madani pages', () {
    const expected = {
      1: 1, // الفاتحة
      2: 2, // البقرة
      9: 187, // التوبة
      18: 293, // الكهف
      36: 440, // يس
      67: 562, // الملك
      112: 604, // الإخلاص
    };
    for (final entry in expected.entries) {
      expect(index.surah(entry.key).startPage, entry.value, reason: 'surah ${entry.key}');
    }
  });

  test('At-Tawbah has no basmala line; Al-Fatihah has no separate basmala', () async {
    final fatiha = await repo.page(1);
    expect(fatiha.hasBasmala, isFalse);
    expect(fatiha.hasSurahName, isTrue);
    expect(fatiha.lines.length, 8);

    final baqarah = await repo.page(2);
    expect(baqarah.hasBasmala, isTrue);
    expect(baqarah.hasSurahName, isTrue);
    expect(baqarah.lines.length, 8);

    final tawbah = await repo.page(187);
    expect(tawbah.hasSurahName, isTrue);
    expect(tawbah.hasBasmala, isFalse);
  });

  test('Al-Kahf starts mid-page 293 with prior ayahs retained', () async {
    final page = await repo.page(293);
    expect(page.lines.length, 15);
    final types = page.lines.map((l) => l.type).toList();
    expect(types.contains(MushafLineType.surahName), isTrue);
    expect(types.contains(MushafLineType.basmala), isTrue);
    // Lines before the surah title still carry previous-surah ayahs.
    final firstAyahLine = page.lines.firstWhere((l) => l.type == MushafLineType.ayah);
    expect(firstAyahLine.words, isNotEmpty);
    expect(firstAyahLine.words.first.surah, isNot(18));
  });

  test('regular pages have 15 line slots of original glyph words', () async {
    for (final p in [3, 50, 255, 440, 603, 604]) {
      final page = await repo.page(p);
      expect(page.lines, isNotEmpty, reason: 'page $p');
      if (p > 2) {
        expect(page.lines.every((l) => l.number >= 1 && l.number <= 15), isTrue);
      }
      for (final line in page.lines.where((l) => l.type == MushafLineType.ayah)) {
        expect(line.words, isNotEmpty, reason: 'page $p line ${line.number}');
        for (final w in line.words) {
          expect(w.glyph, isNotEmpty);
        }
      }
    }
  });

  test('pageOfVerse resolves Ayat al-Kursi to page 42', () {
    expect(index.pageOfVerse(const VerseKey(2, 255)), 42);
  });
}
