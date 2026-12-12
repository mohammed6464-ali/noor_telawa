#!/usr/bin/env python3
"""Builds the offline Madani Mushaf (KFGQPC QCF V2, 1421H print, 604 pages) assets.

Every glyph code and line number comes verbatim from the Quran.com / Quran
Foundation API (the same project that publishes QUL); the page fonts come from
the documented Quran Foundation font URLs for the very same V2 edition.
Nothing in the Quranic text is typed, edited or generated here: the script
only downloads, regroups by (page, line) and validates.

Font licence: bundling is allowed while the app owner keeps an active Quran
Foundation Developer Console account and the app credits "Quran fonts
provided by Quran Foundation" (shown in the Mushaf index sheet).

Usage (from the project root):
    python3 -m venv /tmp/fenv && /tmp/fenv/bin/pip install fonttools skia-pathops freetype-py numpy
    /tmp/fenv/bin/python tool/mushaf/build_mushaf_assets.py fetch
    /tmp/fenv/bin/python tool/mushaf/build_mushaf_assets.py build

Outputs (under assets/mushaf/):
    index.json            surahs, juzs, per-page header metadata
    pages/NNN.json        the 15 (or 8) lines of each page
    fonts/pNNN.ttf.gz     the page font (see optimise_font)
    sura_names.ttf        calligraphic surah names
    verses_text.json      Uthmani Unicode text per verse (copy / share)
"""

import concurrent.futures
import gzip
import json
import os
import subprocess
import sys
import urllib.parse

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
CACHE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '.cache')
OUT = os.path.join(ROOT, 'assets', 'mushaf')

API = 'https://api.quran.com/api/v4'
FONT_URL = 'https://verses.quran.foundation/fonts/quran/hafs/v2/ttf/p{page}.ttf'
SURAH_NAMES_URL = 'https://verses.quran.foundation/fonts/quran/surah-names/v1/sura_names.ttf'

TOTAL_PAGES = 604
TOTAL_SURAHS = 114
TOTAL_VERSES = 6236

# Pages 1 and 2 are printed as 8 centred lines inside an ornamental frame.
SPECIAL_PAGES = {1: 8, 2: 8}
LINES_PER_PAGE = 15


def curl(url, dest):
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    tmp = dest + '.part'
    for _ in range(5):
        r = subprocess.run(['curl', '-sSfL', '--retry', '3', '-o', tmp, url])
        if r.returncode == 0 and os.path.getsize(tmp) > 0:
            os.replace(tmp, dest)
            return
    raise RuntimeError(f'download failed: {url}')


def cached_json(name, url):
    path = os.path.join(CACHE, name)
    if not os.path.exists(path):
        curl(url, path)
    with open(path, encoding='utf-8') as f:
        return json.load(f)


def page_url(page, api_page):
    q = urllib.parse.urlencode({
        'words': 'true',
        'per_page': 50,
        'page': api_page,
        'mushaf': 1,
        'word_fields': 'code_v2,line_v2,v2_page,line_number,page_number,text_uthmani',
        'fields': 'text_uthmani,page_number,juz_number,hizb_number,rub_el_hizb_number,sajdah_number',
    })
    return f'{API}/verses/by_page/{page}?{q}'


def fetch_page(page):
    verses = []
    api_page = 1
    while True:
        data = cached_json(f'pages/{page:03d}_{api_page}.json', page_url(page, api_page))
        verses.extend(data['verses'])
        nxt = data['pagination'].get('next_page')
        if not nxt:
            return verses
        api_page = nxt


def fetch_font(page):
    path = os.path.join(CACHE, 'fonts', f'p{page}.ttf')
    if not os.path.exists(path):
        curl(FONT_URL.format(page=page), path)
    return path


def cmd_fetch():
    cached_json('chapters_ar.json', f'{API}/chapters?language=ar')
    cached_json('chapters_en.json', f'{API}/chapters?language=en')
    cached_json('juzs.json', f'{API}/juzs')
    with concurrent.futures.ThreadPoolExecutor(16) as ex:
        list(ex.map(fetch_page, range(1, TOTAL_PAGES + 1)))
        list(ex.map(fetch_font, range(1, TOTAL_PAGES + 1)))
    curl(SURAH_NAMES_URL, os.path.join(CACHE, 'sura_names.ttf'))
    print('fetch complete:', CACHE)


# --------------------------------------------------------------------------
# Build
# --------------------------------------------------------------------------

RASTER_PX = 96


def _rasterise(font, name, bounds, even_odd=False):
    """Coverage array (0..1) of glyph `name` over `bounds` in font units."""
    from fontTools.misc.transform import Scale
    from fontTools.pens.freetypePen import FreeTypePen

    scale = RASTER_PX / font['head'].unitsPerEm
    x0, y0, x1, y1 = bounds
    pen = FreeTypePen(font.getGlyphSet())
    font.getGlyphSet()[name].draw(pen)
    return pen.array(
        width=int((x1 - x0) * scale) + 4, height=int((y1 - y0) * scale) + 4,
        transform=Scale(scale).translate(-x0 + 2 / scale, -y0 + 2 / scale),
        evenOdd=even_odd)


def _bounds(font, name):
    from fontTools.pens.boundsPen import ControlBoundsPen

    pen = ControlBoundsPen(font.getGlyphSet())
    font.getGlyphSet()[name].draw(pen)
    return pen.bounds


def _has_solid_region(changed):
    """True if some 2x2 block of pixels changed: a hollow body, a lost dot or
    mark. Thinner changes are hairline seams between abutting contours."""
    return bool((changed[:-1, :-1] & changed[1:, :-1] & changed[:-1, 1:] & changed[1:, 1:]).any())


def glyphs_with_overlaps(font):
    """Glyphs whose filled shape depends on the fill rule: their contours
    overlap, which Apple's CoreText (iOS) renders hollow while FreeType
    (Android) fills them under the TrueType nonzero rule."""
    import numpy as np

    names = []
    for name in font.getGlyphOrder():
        bounds = _bounds(font, name)
        if bounds is None:
            continue
        nonzero = _rasterise(font, name, bounds)
        even_odd = _rasterise(font, name, bounds, even_odd=True)
        if np.abs(nonzero - even_odd).max() > 0.5:
            names.append(name)
    return names


def verify_same_shapes(original, processed, label):
    """Fails unless every glyph (compared by glyph order, so ligature glyphs
    are covered too) keeps its advance width and its nonzero-filled shape.
    Returns the largest changed area of one glyph, in em²."""
    import numpy as np
    from fontTools.ttLib import TTFont

    a, b = TTFont(original), TTFont(processed)
    a_order, b_order = a.getGlyphOrder(), b.getGlyphOrder()
    if len(a_order) != len(b_order) or a.getBestCmap().keys() != b.getBestCmap().keys():
        raise RuntimeError(f'{label}: glyph set changed')
    worst = 0.0
    for i, (a_name, b_name) in enumerate(zip(a_order, b_order)):
        if a['hmtx'][a_name][0] != b['hmtx'][b_name][0]:
            raise RuntimeError(f'{label}: advance width of glyph {i} changed')
        a_box, b_box = _bounds(a, a_name), _bounds(b, b_name)
        if a_box is None or b_box is None:
            if a_box != b_box:
                raise RuntimeError(f'{label}: glyph {i} gained or lost its outline')
            continue
        box = (min(a_box[0], b_box[0]), min(a_box[1], b_box[1]),
               max(a_box[2], b_box[2]), max(a_box[3], b_box[3]))
        diff = np.abs(_rasterise(a, a_name, box) - _rasterise(b, b_name, box))
        if _has_solid_region(diff > 0.5):
            raise RuntimeError(f'{label}: glyph {i} ({a_name}) changed shape')
        worst = max(worst, float(diff.sum()) / RASTER_PX / RASTER_PX)
    return worst


def merge_overlaps(font):
    """Merges the contours of overlapping glyphs only; all others are left
    untouched."""
    from fontTools.ttLib.removeOverlaps import removeOverlaps

    names = glyphs_with_overlaps(font)
    removeOverlaps(font, glyphNames=names)
    return len(names)


def optimise_font(page):
    """Prepares a page font for bundling without changing any glyph's shape.

    - drops TrueType hinting and tables Flutter does not use;
    - merges the contours of glyphs whose contours overlap into the filled
      shape they describe under the TrueType nonzero rule, so CoreText (iOS)
      and FreeType (Android) render them alike; every glyph is then verified
      against the original.
    """
    from fontTools import subset
    from fontTools.ttLib import TTFont

    tmp = os.path.join(CACHE, 'min_v2', f'p{page}.ttf')
    dest = os.path.join(OUT, 'fonts', f'p{page:03d}.ttf.gz')
    if os.path.exists(tmp) and os.path.exists(dest):
        font = TTFont(tmp)
        return font['head'].unitsPerEm, {
            cp: font['hmtx'][name][0] for cp, name in font.getBestCmap().items()}, None

    font = TTFont(fetch_font(page))
    opts = subset.Options()
    opts.hinting = False
    opts.drop_tables += ['FFTM', 'prop', 'hdmx', 'VDMX', 'LTSH', 'DSIG']
    opts.glyph_names = False
    opts.notdef_outline = True
    opts.layout_features = ['*']
    opts.name_IDs = ['*']
    opts.name_languages = ['*']
    sub = subset.Subsetter(opts)
    sub.populate(glyphs=font.getGlyphOrder())
    sub.subset(font)
    merge_overlaps(font)

    os.makedirs(os.path.dirname(tmp), exist_ok=True)
    font.save(tmp)
    worst = verify_same_shapes(fetch_font(page), tmp, f'p{page}')

    upm = font['head'].unitsPerEm
    cmap = font.getBestCmap()
    hmtx = font['hmtx']
    advances = {cp: hmtx[name][0] for cp, name in cmap.items()}

    with open(tmp, 'rb') as f:
        data = f.read()
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with open(dest, 'wb') as f:
        f.write(gzip.compress(data, 9, mtime=0))
    return upm, advances, worst


def load_all_verses(problems):
    """All verses in mushaf order. The by_page endpoint groups a few verses
    under a neighbouring page, so pages are rebuilt from each word's own
    v2_page / line_v2 instead."""
    verses = {}
    for page in range(1, TOTAL_PAGES + 1):
        for v in fetch_page(page):
            if v['verse_key'] in verses:
                problems.append(f'verse {v["verse_key"]} returned twice')
            verses[v['verse_key']] = v
    ordered = sorted(verses.values(), key=lambda v: tuple(int(x) for x in v['verse_key'].split(':')))
    for v in ordered:
        if [w['position'] for w in v['words']] != list(range(1, len(v['words']) + 1)):
            problems.append(f'verse {v["verse_key"]}: word positions are not contiguous')
        if v['words'][-1]['char_type_name'] != 'end':
            problems.append(f'verse {v["verse_key"]}: last word is not the ayah-end marker')
    return ordered


def locate_headers(all_verses):
    """(page, line) -> (kind, surah) for every surah title and basmala line.

    They sit directly above the first verse of each surah. When a surah's
    first verse is on line 2, its title is printed on line 15 of the
    previous page (e.g. An-Nisa: title on page 76, basmala on page 77)."""
    special = {}

    def place(page, line, kind, surah):
        if line < 1:
            page -= 1
            line += LINES_PER_PAGE
        special[(page, line)] = (kind, surah)

    for v in all_verses:
        surah, ayah = (int(x) for x in v['verse_key'].split(':'))
        if ayah != 1:
            continue
        w = v['words'][0]
        page, first_line = w['v2_page'], w['line_v2']
        if surah in (1, 9):
            place(page, first_line - 1, 'surah', surah)
        else:
            place(page, first_line - 1, 'basmala', surah)
            place(page, first_line - 2, 'surah', surah)
    return special


def build_surah_names_font():
    """Quran Foundation surah-names font: the text "001".."114" ligates to the
    calligraphic surah name. Normalised like the page fonts."""
    from fontTools.ttLib import TTFont

    src = os.path.join(CACHE, 'sura_names.ttf')
    if not os.path.exists(src):
        curl(SURAH_NAMES_URL, src)
    dest = os.path.join(OUT, 'sura_names.ttf')
    font = TTFont(src)
    merge_overlaps(font)
    font.save(dest)
    verify_same_shapes(src, dest, 'surah-names')


def build_page(page, page_words, special_all, upm, advances, problems):
    line_count = SPECIAL_PAGES.get(page, LINES_PER_PAGE)
    lines = {n: [] for n in range(1, line_count + 1)}

    for v, w in page_words:
        surah, ayah = (int(x) for x in v['verse_key'].split(':'))
        ln = w['line_v2']
        if ln not in lines:
            problems.append(f'p{page}: line {ln} out of range')
            continue
        # A few words carry the rub' al-hizb ornament as a separate glyph,
        # separated by a space the page font does not define.
        for glyph in w['code_v2'].split(' '):
            if not glyph:
                continue
            for ch in glyph:
                if ord(ch) not in advances:
                    problems.append(f'p{page}: glyph U+{ord(ch):04X} missing from font')
            lines[ln].append({
                's': surah,
                'a': ayah,
                'g': glyph,
                'e': w['char_type_name'] == 'end',
            })

    # Every line without words must be a surah title or a basmala.
    special = {line: v for (p, line), v in special_all.items() if p == page}

    out_lines = []
    for n in range(1, line_count + 1):
        words = lines[n]
        if words:
            if n in special:
                problems.append(f'p{page}: line {n} has words and a {special[n][0]}')
            width = sum(advances.get(ord(ch), 0) for w in words for ch in w['g'])
            out_lines.append({'n': n, 't': 'ayah', 'w': words, 'width': width / upm})
        elif n in special:
            kind, surah = special[n]
            out_lines.append({'n': n, 't': kind, 's': surah})
        else:
            problems.append(f'p{page}: line {n} is empty and unexplained')
            out_lines.append({'n': n, 't': 'blank'})

    for n in special:
        if n < 1 or n > line_count:
            problems.append(f'p{page}: {special[n][0]} for surah {special[n][1]} falls on line {n}')

    return out_lines


def repair_line_boundaries(page, lines, upm, advances, repairs):
    """Fixes the few spots where the API puts a boundary word on the wrong line.

    QCF V2 glyphs are drawn per line, so every justified line of a page has
    (almost) the same natural width. A pair where one line is ~11% too wide
    and its neighbour equally too narrow means one word sits on the wrong
    line. The word is moved only if that brings both lines back to the page
    width; word order and glyphs are untouched. As of the last build this
    applies to pages 27, 177, 400 and 443, each matching the line breaks of
    two other KFGQPC-derived datasets (qcf_quran, qcf_quran_plus)."""

    def width(words):
        return sum(advances[ord(ch)] for w in words for ch in w['g']) / upm

    ayah = [l for l in lines if l['t'] == 'ayah']
    widths = sorted(l['width'] for l in ayah)
    median = widths[len(widths) // 2]
    for a, b in zip(ayah, ayah[1:]):
        if b['n'] != a['n'] + 1:
            continue
        if a['width'] > median * 1.06 and b['width'] < median * 0.94:
            new_a, new_b = a['w'][:-1], a['w'][-1:] + b['w']
        elif a['width'] < median * 0.94 and b['width'] > median * 1.06:
            new_a, new_b = a['w'] + b['w'][:1], b['w'][1:]
        else:
            continue
        wa, wb = width(new_a), width(new_b)
        if abs(wa - median) < median * 0.02 and abs(wb - median) < median * 0.02:
            repairs.append(f'p{page}: moved one word between lines {a["n"]} and {b["n"]} '
                           f'({a["width"]:.2f}/{b["width"]:.2f} -> {wa:.2f}/{wb:.2f})')
            a['w'], b['w'] = new_a, new_b
            a['width'], b['width'] = wa, wb


def mark_alignment(page, lines, next_page_first, centred):
    """Returns the page's justified line width and flags centred lines.

    Pages 1-2 are fully centred. Elsewhere a line is centred when it is the
    short closing line of a surah (followed by a surah title), or clearly
    too short to be justified."""
    ayah = [l for l in lines if l['t'] == 'ayah']
    widths = sorted(l['width'] for l in ayah)
    full = widths[len(widths) // 2]
    following = {l['n']: l for l in lines}
    for l in ayah:
        nxt = following.get(l['n'] + 1)
        if nxt is None and l['n'] == LINES_PER_PAGE:
            nxt = next_page_first
        ends_surah = nxt is None or nxt['t'] == 'surah'
        ratio = l['width'] / full
        l['c'] = page in SPECIAL_PAGES or ratio < 0.75 or (ends_surah and ratio < 0.9)
        if l['c'] and page not in SPECIAL_PAGES:
            centred.append((page, l['n'], round(ratio, 2)))
    return full


def cmd_build():
    os.makedirs(os.path.join(OUT, 'pages'), exist_ok=True)
    ch_ar = cached_json('chapters_ar.json', '')['chapters']
    ch_en = cached_json('chapters_en.json', '')['chapters']
    juzs = cached_json('juzs.json', '')['juzs']
    en_by_id = {c['id']: c for c in ch_en}

    problems = []
    repairs = []
    surah_start = {}
    surah_first_line = {}
    verse_count = 0
    verse_text = {}
    page_meta = []
    juz_start = {}
    full_widths = []

    with concurrent.futures.ProcessPoolExecutor() as ex:
        fonts = list(ex.map(optimise_font, range(1, TOTAL_PAGES + 1), chunksize=8))
    checked = [w for _, _, w in fonts if w is not None]
    if checked:
        print(f'fonts verified: {len(checked)}, largest changed glyph area {max(checked):.6f} em²')
    build_surah_names_font()

    all_verses = load_all_verses(problems)
    words_by_page = {p: [] for p in range(1, TOTAL_PAGES + 1)}
    for v in all_verses:
        verse_count += 1
        verse_text[v['verse_key']] = v['text_uthmani']
        surah, ayah = (int(x) for x in v['verse_key'].split(':'))
        for w in v['words']:
            if w['v2_page'] != w['page_number'] or w['line_v2'] != w['line_number']:
                problems.append(f'{v["verse_key"]}#{w["position"]}: v2 and default layout disagree')
            words_by_page[w['v2_page']].append((v, w))
        first_page = v['words'][0]['v2_page']
        if ayah == 1:
            surah_start[surah] = first_page
            surah_first_line[surah] = v['words'][0]['line_v2']
        juz_start.setdefault(v['juz_number'], first_page)

    special_all = locate_headers(all_verses)
    page_lines = {}
    for page in range(1, TOTAL_PAGES + 1):
        upm, advances, _ = fonts[page - 1]
        page_lines[page] = build_page(page, words_by_page[page], special_all, upm, advances, problems)
        if page not in SPECIAL_PAGES:
            repair_line_boundaries(page, page_lines[page], upm, advances, repairs)

    centred = []
    previous_last = None
    for page in range(1, TOTAL_PAGES + 1):
        page_words = words_by_page[page]
        lines = page_lines[page]
        next_first = page_lines[page + 1][0] if page < TOTAL_PAGES else None
        full = mark_alignment(page, lines, next_first, centred)
        if page not in SPECIAL_PAGES:
            full_widths.append(full)

        # A page starting mid-verse belongs to that verse's juz / hizb.
        first = page_words[0][0]
        last = page_words[-1][0]
        if previous_last is not None:
            prev_key = tuple(int(x) for x in previous_last['verse_key'].split(':'))
            first_key = tuple(int(x) for x in first['verse_key'].split(':'))
            if first_key < prev_key:
                problems.append(f'p{page}: starts before the end of the previous page')
        previous_last = last
        verses = list({v['verse_key']: v for v, _ in page_words}.values())
        page_meta.append({
            'p': page,
            'juz': first['juz_number'],
            'hizb': first['hizb_number'],
            'rub': first['rub_el_hizb_number'],
            'from': first['verse_key'],
            'to': last['verse_key'],
            'sajdah': [v['verse_key'] for v in verses if v.get('sajdah_number')],
        })

        with open(os.path.join(OUT, 'pages', f'{page:03d}.json'), 'w', encoding='utf-8') as f:
            json.dump({'p': page, 'full': full, 'lines': lines}, f, ensure_ascii=False,
                      separators=(',', ':'))

    surahs = []
    for c in sorted(ch_ar, key=lambda c: c['id']):
        sid = c['id']
        if surah_start.get(sid) != c['pages'][0]:
            problems.append(f'surah {sid}: layout start {surah_start.get(sid)} != chapter meta {c["pages"][0]}')
        surahs.append({
            'id': sid,
            'ar': c['name_arabic'],
            'en': en_by_id[sid]['name_simple'],
            'verses': c['verses_count'],
            'place': c['revelation_place'],
            'start': surah_start[sid],
            'end': c['pages'][1],
            'line': surah_first_line[sid],
            'bismillah': c['bismillah_pre'],
        })

    juz_list = []
    for j in sorted(juzs, key=lambda j: j['juz_number']):
        n = j['juz_number']
        if any(x['juz'] == n for x in juz_list):
            continue
        first_key = min(j['verse_mapping'].items(), key=lambda kv: int(kv[0]))
        juz_list.append({
            'juz': n,
            'start': juz_start[n],
            'from': f'{first_key[0]}:{first_key[1].split("-")[0]}',
        })

    if verse_count != TOTAL_VERSES:
        problems.append(f'verse count {verse_count} != {TOTAL_VERSES}')
    if len(surahs) != TOTAL_SURAHS:
        problems.append(f'surah count {len(surahs)} != {TOTAL_SURAHS}')

    with open(os.path.join(OUT, 'index.json'), 'w', encoding='utf-8') as f:
        json.dump({
            'edition': 'KFGQPC QCF V2 (Madani 1421H, Hafs an Asim, 604 pages)',
            'source': 'api.quran.com/api/v4 (mushaf=1, code_v2/line_v2/v2_page)',
            'surahs': surahs,
            'juzs': juz_list,
            'pages': page_meta,
            'fullWidth': sorted(full_widths)[len(full_widths) // 2],
        }, f, ensure_ascii=False, separators=(',', ':'))

    with open(os.path.join(OUT, 'verses_text.json'), 'w', encoding='utf-8') as f:
        json.dump(verse_text, f, ensure_ascii=False, separators=(',', ':'))

    print('pages', TOTAL_PAGES, 'verses', verse_count, 'surahs', len(surahs))
    for r in repairs:
        print('repaired', r)
    print('centred lines (page, line, width ratio):', centred)
    if problems:
        print('PROBLEMS:')
        for p in problems:
            print('  ', p)
        sys.exit(1)
    print('no problems')


if __name__ == '__main__':
    {'fetch': cmd_fetch, 'build': cmd_build}[sys.argv[1]]()
