import 'package:flutter/material.dart';

import '../mushaf_models.dart';
import '../mushaf_repository.dart';
import 'mushaf_ornaments.dart';

/// Fixed design geometry of a Mushaf page, in logical units.
///
/// A page is always laid out at [size] and then scaled as a whole, so line
/// breaks and word positions never depend on the screen.
class MushafGeometry {
  MushafGeometry(double mushafFullWidth)
      : em = textWidth * wordFill / mushafFullWidth {
    lineHeight = em * linePitch;
    size = Size(
      textWidth + 2 * (margin + frameInset),
      margin + headerHeight + 2 * frameInset + 15 * lineHeight + headerHeight + margin,
    );
  }

  static const double textWidth = 340;

  /// Share of a justified line covered by glyphs; the rest is word spacing.
  static const double wordFill = 0.92;
  static const double linePitch = 1.72;
  static const double margin = 10;
  static const double headerHeight = 24;
  static const double frameInset = 16;

  final double em;
  late final double lineHeight;
  late final Size size;

  Rect get frameRect => Rect.fromLTWH(
        margin,
        margin + headerHeight,
        size.width - 2 * margin,
        15 * lineHeight + 2 * frameInset,
      );

  Rect get textRect => frameRect.deflate(frameInset);

  /// Font size for a page so its justified lines fill [textWidth] like the
  /// others; QCF V2 page fonts differ slightly in their natural line width.
  double emForPage(MushafPageData data) =>
      data.page <= 2 ? em : textWidth * wordFill / data.fullWidth;
}

class MushafPage extends StatelessWidget {
  const MushafPage({
    super.key,
    required this.data,
    required this.index,
    required this.geometry,
    required this.palette,
    this.basmala,
    this.highlighted,
    this.onVerseLongPress,
    this.onVerseTap,
  });

  final MushafPageData data;
  final MushafIndex index;
  final MushafGeometry geometry;
  final MushafPalette palette;
  final List<MushafWord>? basmala;
  final VerseKey? highlighted;
  final void Function(VerseKey verse)? onVerseLongPress;
  final void Function(VerseKey verse)? onVerseTap;

  bool get _isOpening => data.page <= 2;

  @override
  Widget build(BuildContext context) {
    final g = geometry;
    final meta = index.page(data.page);
    final surah = index.surahOfPage(data.page);
    final labelStyle = TextStyle(
      fontFamily: 'AmiriQuran',
      fontSize: 13,
      height: 1.2,
      color: palette.label,
    );

    return MediaQuery.withNoTextScaling(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox.fromSize(
          size: g.size,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: palette.paper)),
              Positioned.fromRect(
                rect: Rect.fromLTWH(
                  g.frameRect.left + 6,
                  MushafGeometry.margin,
                  g.frameRect.width - 12,
                  MushafGeometry.headerHeight,
                ),
                child: Row(
                  children: [
                    Text('سورة ${surah.nameAr}', style: labelStyle),
                    const Spacer(),
                    Text(
                      'الجزء ${toArabicDigits(meta.juz)}  ·  الحزب ${toArabicDigits(meta.hizb)}',
                      style: labelStyle,
                    ),
                  ],
                ),
              ),
              Positioned.fromRect(
                rect: g.frameRect,
                child: CustomPaint(painter: PageFramePainter(palette)),
              ),
              Positioned.fromRect(
                rect: g.textRect,
                child: _isOpening
                    ? _buildOpeningLines()
                    : _buildLines(g.textRect.height / 15),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: g.frameRect.bottom + 2,
                height: MushafGeometry.headerHeight - 2,
                child: Center(
                  child: CustomPaint(
                    painter: PageNumberPainter(palette),
                    child: SizedBox(
                      width: 52,
                      height: 20,
                      child: Center(
                        child: Text(
                          toArabicDigits(data.page),
                          style: labelStyle.copyWith(fontSize: 12, height: 1),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLines(double lineHeight) {
    final em = geometry.emForPage(data);
    return Column(
      children: [
        for (var n = 1; n <= 15; n++)
          SizedBox(
            height: lineHeight,
            child: _lineFor(n, em, MushafGeometry.textWidth),
          ),
      ],
    );
  }

  /// Pages 1 and 2: eight centred lines inside an ornamental frame.
  Widget _buildOpeningLines() {
    final em = geometry.emForPage(data);
    final lineHeight = geometry.lineHeight * 1.12;
    final count = data.lines.length;
    final blockWidth = MushafGeometry.textWidth * 0.86;
    return Center(
      child: CustomPaint(
        painter: OpeningFramePainter(palette),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: lineHeight * 0.7),
          child: SizedBox(
            width: blockWidth - 28,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var n = 1; n <= count; n++)
                  SizedBox(height: lineHeight, child: _lineFor(n, em, blockWidth - 28)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lineFor(int number, double em, double width) {
    final line = data.lines.firstWhere(
      (l) => l.number == number,
      orElse: () => MushafLine(number: number, type: MushafLineType.ayah),
    );
    switch (line.type) {
      case MushafLineType.surahName:
        return _SurahTitle(
          surahId: line.surah!,
          em: em,
          palette: palette,
        );
      case MushafLineType.basmala:
        return _GlyphLine(
          words: basmala ?? const [],
          fontFamily: MushafRepository.fontFamily(1),
          em: em,
          width: width,
          justify: false,
          palette: palette,
        );
      case MushafLineType.ayah:
        return _GlyphLine(
          words: line.words,
          fontFamily: MushafRepository.fontFamily(data.page),
          em: em,
          width: width,
          justify: !line.centered,
          palette: palette,
          highlighted: highlighted,
          onVerseLongPress: onVerseLongPress,
          onVerseTap: onVerseTap,
        );
    }
  }
}

/// One original Mushaf line. Words are placed exactly as given by the data:
/// justified lines spread their words across the full width, short lines are
/// centred. If a line is wider than the slot, it is scaled down as a whole
/// instead of wrapping, so it can never overflow or reflow.
class _GlyphLine extends StatelessWidget {
  const _GlyphLine({
    required this.words,
    required this.fontFamily,
    required this.em,
    required this.width,
    required this.justify,
    required this.palette,
    this.highlighted,
    this.onVerseLongPress,
    this.onVerseTap,
  });

  final List<MushafWord> words;
  final String fontFamily;
  final double em;
  final double width;
  final bool justify;
  final MushafPalette palette;
  final VerseKey? highlighted;
  final void Function(VerseKey verse)? onVerseLongPress;
  final void Function(VerseKey verse)? onVerseTap;

  @override
  Widget build(BuildContext context) {
    if (words.isEmpty) return const SizedBox.shrink();
    final style = TextStyle(
      fontFamily: fontFamily,
      fontSize: em,
      height: 1.0,
      color: palette.text,
      letterSpacing: 0,
      wordSpacing: 0,
    );
    return Center(
      child: SizedBox(
        width: width,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: justify ? width : 0),
            child: Row(
              textDirection: TextDirection.rtl,
              mainAxisSize: justify ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment:
                  justify ? MainAxisAlignment.spaceBetween : MainAxisAlignment.center,
              children: [
                for (final w in words) _word(w, style),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _word(MushafWord w, TextStyle style) {
    final text = Text(
      w.glyph,
      style: style,
      maxLines: 1,
      softWrap: false,
      textDirection: TextDirection.rtl,
    );
    final selected =
        highlighted != null && w.surah == highlighted!.surah && w.ayah == highlighted!.ayah;
    final child = selected
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: palette.highlight,
              borderRadius: BorderRadius.circular(em * 0.15),
            ),
            child: text,
          )
        : text;
    if (onVerseLongPress == null && onVerseTap == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onVerseTap == null ? null : () => onVerseTap!(w.verse),
      onLongPress: onVerseLongPress == null ? null : () => onVerseLongPress!(w.verse),
      child: child,
    );
  }
}

class _SurahTitle extends StatelessWidget {
  const _SurahTitle({
    required this.surahId,
    required this.em,
    required this.palette,
  });

  final int surahId;
  final double em;
  final MushafPalette palette;

  @override
  Widget build(BuildContext context) {
    // Quran Foundation surah-names font: "001".."114" ligates to the
    // calligraphic Madani surah name.
    final code = surahId.toString().padLeft(3, '0');
    return Padding(
      padding: EdgeInsets.symmetric(vertical: em * 0.08),
      child: CustomPaint(
        painter: SurahTitlePainter(palette),
        child: Center(
          child: Text(
            code,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'SuraNames',
              fontSize: em * 1.35,
              height: 1.0,
              color: palette.text,
              fontFeatures: const [
                FontFeature.enable('liga'),
                FontFeature.enable('calt'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
