import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planty/main.dart';
import 'package:planty/screens/app_shell.dart';
import 'package:planty/theme/app_theme.dart';
import 'package:planty/theme/planty_icon.dart';

void main() {
  testWidgets('Text, filled button and card inherit the Planty theme', (
    tester,
  ) async {
    await tester.pumpWidget(const MainApp());
    final theme = Theme.of(tester.element(find.byType(AppShell)));
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Column(
            children: [
              const Text('Google Sans Flex'),
              FilledButton(onPressed: () {}, child: const Text('Label')),
              const Card(child: Text('Notes', style: AppTheme.notesTitle)),
            ],
          ),
        ),
      ),
    );

    TextStyle renderedText(String label) => tester
        .widget<RichText>(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!;

    final body = renderedText('Google Sans Flex');
    expect(body.fontFamily, 'Google Sans Flex');
    expect(body.fontSize, 20);
    expect(body.color, const Color(0xFF1D1B20));
    final label = renderedText('Label');
    expect(label.fontFamily, 'Roboto');
    expect(label.fontSize, 14);
    expect(label.fontWeight, FontWeight.w500);
    expect(label.color, const Color(0xFFFFFFFF));
    Material surface(Finder parent) => tester.widget<Material>(
      find.descendant(of: parent, matching: find.byType(Material)).first,
    );
    expect(surface(find.byType(FilledButton)).color, const Color(0xFF6750A4));
    final card = surface(find.byType(Card));
    expect(card.color, const Color(0xFFF7F2FA));
    final shape = card.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(16));
    expect(shape.side.color, const Color(0xFFCAC4D0));
    final title = renderedText('Notes');
    expect(title.fontFamily, 'Roboto');
    expect(title.fontSize, 14);
    expect(title.fontWeight, FontWeight.w500);
    expect(title.height, 20 / 14);
    expect(title.letterSpacing, 0);
    expect(title.color, const Color(0xFF1D192B));
  });

  testWidgets('The icon catalogue builds all 30 themed icons', (tester) async {
    expect(PlantyIcon.values, hasLength(30));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Wrap(
            children: [
              for (final icon in PlantyIcon.values)
                icon.build(semanticLabel: icon.name),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(ImageIcon), findsNWidgets(28));
    expect(find.byIcon(Icons.ac_unit_rounded), findsOneWidget);
    expect(find.byIcon(Icons.device_thermostat), findsOneWidget);
  });

  testWidgets('Font loads and Figma icons composite on theme surfaces', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final loader = FontLoader('Google Sans Flex')
        ..addFont(rootBundle.load('assets/fonts/GoogleSansFlex.ttf'));
      await loader.load();
      final assets = PlantyIcon.values
          .map((icon) => icon.assetPath)
          .nonNulls
          .toSet();
      expect(assets, hasLength(28));
      for (final path in assets) {
        final bytes = await rootBundle.load(path);
        final codec = await ui.instantiateImageCodec(
          Uint8List.sublistView(bytes),
        );
        final frame = await codec.getNextFrame();
        final image = frame.image;
        final rect =
            Offset.zero & Size(image.width.toDouble(), image.height.toDouble());
        for (final background in [
          AppTheme.light.cardTheme.color!,
          AppTheme.light.colorScheme.surface,
          PlantyColors.freshGrown,
        ]) {
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder)
            ..drawRect(rect, Paint()..color = background);
          canvas.drawImage(image, Offset.zero, Paint());
          final picture = recorder.endRecording();
          final composite = await picture.toImage(image.width, image.height);
          final data = (await composite.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          // Read RGBA bytes explicitly to keep the check independent of endianness.
          final backgroundPixel =
              (background.toARGB32() << 8 | 0xFF) & 0xFFFFFFFF;
          final ink = 0x1C1B1FFF;
          var hasInk = false;
          for (var offset = 0; offset < data.lengthInBytes; offset += 4) {
            final pixel = data.getUint32(offset);
            if (pixel == ink) hasInk = true;
            if (pixel == 0xFFFFFFFF && backgroundPixel != 0xFFFFFFFF) {
              fail('White matte in $path on $background');
            }
          }
          expect(data.getUint32(0), backgroundPixel, reason: path);
          expect(hasInk, isTrue, reason: path);
          composite.dispose();
          picture.dispose();
        }
        frame.image.dispose();
        codec.dispose();
      }
    });
  });
}
