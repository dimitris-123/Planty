import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planty/theme/app_theme.dart';
import 'package:planty/theme/planty_icon.dart';
import 'package:planty/widgets/garden_cards.dart';
import 'package:planty/widgets/plant_cards.dart';

const fern = 'Boston fern';
const monstera = 'Monstera deliciosa with an exceptionally long nickname';

void narrowAndroid(WidgetTester tester) {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(640, 1280);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Widget sample(Widget child) => MaterialApp(
  theme: AppTheme.light.copyWith(platform: TargetPlatform.android),
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

void main() {
  testWidgets(
    'Two grid cards fit a 320 dp Android screen and select the correct plant',
    (tester) async {
      narrowAndroid(tester);
      final selections = <String>[];
      const image = AssetImage('assets/icons/spa.png');
      await tester.pumpWidget(
        sample(
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisExtent: 224,
            children: [
              GridPlantCard(
                name: fern,
                roomOrSpecies: 'Kitchen',
                wateringStatus: 'Today',
                image: image,
                onTap: () => selections.add(fern),
              ),
              GridPlantCard(
                name: monstera,
                roomOrSpecies: 'Bedroom / Monstera deliciosa',
                wateringStatus: 'Water in three days',
                onTap: () => selections.add(monstera),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(GridPlantCard).first),
        const Size(138, 224),
      );
      expect(find.image(image), findsOneWidget);
      expect(
        find.image(const AssetImage('assets/icons/plant_grid_placeholder.png')),
        findsOneWidget,
      );
      for (final label in [
        'Kitchen',
        'Today',
        'Bedroom / Monstera deliciosa',
        'Water in three days',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(
        tester.widget<Text>(find.text(monstera)).overflow,
        TextOverflow.ellipsis,
      );
      await tester.tap(find.text(monstera));
      await tester.tap(find.text(fern));
      expect(selections, [monstera, fern]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Vertical cards retain their labels and callbacks with missing or unreadable photos',
    (tester) async {
      narrowAndroid(tester);
      final selections = <String>[];
      await tester.pumpWidget(
        sample(
          Row(
            children: [
              VerticalPlantCard(name: fern, onTap: () => selections.add(fern)),
              VerticalPlantCard(
                name: monstera,
                image: MemoryImage(Uint8List(3)),
                placeholder: const Icon(Icons.eco),
                onTap: () => selections.add(monstera),
              ),
            ],
          ),
        ),
      );
      // Let the image codec report the failed decode before checking the fallback.
      await tester.runAsync(() async {
        final context = tester.element(find.text(monstera));
        final photo = tester
            .widget<VerticalPlantCard>(find.byType(VerticalPlantCard).last)
            .image!;
        await precacheImage(photo, context, onError: (_, _) {});
      });
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.eco), findsOneWidget);
      expect(
        find.image(
          const AssetImage('assets/icons/plant_vertical_placeholder.png'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSize(find.byType(VerticalPlantCard).first),
        const Size(364 / 3, 194),
      );
      await tester.tap(find.text(fern));
      await tester.tap(find.text(monstera));
      expect(selections, [fern, monstera]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Garden stats, watering row and optional See all work in narrow columns',
    (tester) async {
      narrowAndroid(tester);
      final selections = <String>[];
      await tester.pumpWidget(
        sample(
          Column(
            children: [
              const SectionHeader(title: 'Today'),
              SectionHeader(
                title: 'My plants',
                onSeeAll: () => selections.add('all'),
              ),
              Row(
                children: [
                  Expanded(
                    child: WaterTodayRow(
                      name: monstera,
                      onTap: () => selections.add(monstera),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GardenStatCard(
                      label: 'DAY STREAK',
                      value: '28',
                      icon: PlantyIcon.localFireDepartment.build(),
                      onTap: () => selections.add('stat'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      expect(find.text('See all'), findsOneWidget);
      await tester.tap(find.text('See all'));
      await tester.tap(find.text(monstera));
      await tester.tap(find.text('28'));
      expect(selections, ['all', monstera, 'stat']);
      expect(tester.takeException(), isNull);
    },
  );
}
