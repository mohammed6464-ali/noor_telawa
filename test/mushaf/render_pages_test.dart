import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_noor_telawa/mushaf/mushaf_repository.dart';
import 'package:flutter_application_noor_telawa/mushaf/widgets/mushaf_ornaments.dart';
import 'package:flutter_application_noor_telawa/mushaf/widgets/mushaf_page.dart';
import 'package:flutter_test/flutter_test.dart';

/// Renders Mushaf pages to PNG for visual comparison with the printed Mushaf.
///
/// Run with: flutter test test/mushaf/render_pages_test.dart --dart-define=MUSHAF_RENDER_DIR=/tmp/mushaf_render
const _outDir = String.fromEnvironment('MUSHAF_RENDER_DIR');
const _pages = String.fromEnvironment('MUSHAF_RENDER_PAGES', defaultValue: '1,2,3,50,76,77,187,255,293,440,562,602,603,604');

Future<void> _loadAppFont(String family, String asset) async {
  final loader = FontLoader(family)..addFont(rootBundle.load(asset));
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('render pages to PNG', (tester) async {
    if (_outDir.isEmpty) return;
    Directory(_outDir).createSync(recursive: true);
    final repo = MushafRepository();

    await tester.runAsync(() async {
      await _loadAppFont('AmiriQuran', 'assets/fonts/Amiri-Regular.ttf');
    });
    final index = (await tester.runAsync(repo.index))!;
    final geometry = MushafGeometry(index.fullWidth);

    for (final dark in [false, true]) {
      for (final page in _pages.split(',').map(int.parse)) {
        if (dark && page != 3) continue;
        final data = (await tester.runAsync(() => repo.preparePage(page)))!;
        final key = GlobalKey();
        tester.view.physicalSize = geometry.size * 3;
        tester.view.devicePixelRatio = 3;
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: key,
              child: MushafPage(
                data: data,
                index: index,
                geometry: geometry,
                palette: dark ? MushafPalette.dark : MushafPalette.light,
                basmala: repo.basmalaWords,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 3);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          final name = '${_outDir}/page_${page.toString().padLeft(3, '0')}${dark ? '_dark' : ''}.png';
          File(name).writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
    }
    tester.view.reset();
  });
}
