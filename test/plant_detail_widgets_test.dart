import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planty/theme/app_theme.dart';
import 'package:planty/widgets/plant_detail_widgets.dart';

Widget sample(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Center(child: SizedBox(width: 320, child: child)),
  ),
);

void main() {
  testWidgets(
    'Media pages show supplied photos and fall back when unavailable',
    (tester) async {
      const first = AssetImage('assets/icons/spa.png');
      const second = AssetImage('assets/icons/sunny.png');
      Future<void> render(List<ImageProvider> images) =>
          tester.pumpWidget(sample(PlantMediaCarousel(images: images)));

      await render([]);
      expect(find.text('Plant Image'), findsOneWidget);
      expect(find.byType(PageView), findsNothing);
      await render([first, second]);
      expect(find.image(first).hitTestable(), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.image(second).hitTestable(), findsOneWidget);
      await render([const AssetImage('assets/missing_photo.png')]);
      await tester.pumpAndSettle();
      expect(find.text('Plant Image'), findsOneWidget);
    },
  );

  testWidgets(
    'Details follow the current plant and forward only enabled actions',
    (tester) async {
      final actions = <String>[];
      Future<void> render(
        String name,
        String room,
        String species,
        String? note,
        String lastWatering,
        String frequency,
        WateringState state,
      ) => tester.pumpWidget(
        sample(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlantHeaderRow(
                name: name,
                room: room,
                species: species,
                onEdit: () => actions.add('edit $name'),
              ),
              WateringStatusBanner(
                state: state,
                lastWatering: lastWatering,
                frequency: frequency,
              ),
              WaterActionButton(
                state: state,
                onWater: () => actions.add('water $name'),
              ),
              NotesCard(note: note, onAddNote: () => actions.add('note $name')),
            ],
          ),
        ),
      );
      await render(
        'Ivy',
        'Bedroom',
        'Hedera',
        null,
        'Never watered',
        'Every 3d',
        WateringState.pending,
      );
      for (final value in [
        'Ivy',
        'Bedroom • Hedera',
        'Never watered',
        'Every 3d',
        'No notes yet',
      ]) {
        expect(find.text(value), findsOneWidget);
      }
      await tester.tap(find.byTooltip('Edit plant'));
      await tester.tap(find.text('I just watered'));
      await tester.tap(find.text('+ Add Note'));

      for (final state in [WateringState.loading, WateringState.watered]) {
        await render(
          'Fern',
          'Office',
          'Nephrolepis',
          'East window',
          'Last watered today',
          'Every 5d',
          state,
        );
        expect(find.text('Ivy'), findsNothing);
        for (final value in [
          'Fern',
          'Office • Nephrolepis',
          'East window',
          'Last watered today',
          'Every 5d',
        ]) {
          expect(find.text(value), findsOneWidget);
        }
        final label = state == WateringState.loading ? 'Watering…' : 'Watered';
        expect(find.text(label), findsOneWidget);
        await tester.tap(find.text(label));
      }
      await tester.tap(find.text('+ Add Note'));
      expect(actions, ['edit Ivy', 'water Ivy', 'note Ivy', 'note Fern']);
    },
  );
}
