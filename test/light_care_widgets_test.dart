import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planty/models/light_reading.dart';
import 'package:planty/theme/app_theme.dart';
import 'package:planty/widgets/care_widgets.dart';
import 'package:planty/widgets/light_widgets.dart';

Widget sample(List<Widget> children) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Center(
      child: SizedBox(width: 320, child: ListView(children: children)),
    ),
  ),
);

void main() {
  testWidgets(
    'Unavailable values, zero readings and supplied light history stay distinct',
    (tester) async {
      await tester.pumpWidget(
        sample(const [
          LightGauge(),
          LightStatus(),
          LightHistory(readings: []),
          LocationWeatherBar(),
          WeatherStats(),
        ]),
      );
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('No readings yet'), findsOneWidget);
      expect(find.text('Weather unavailable'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(2));
      for (final lux in [0.0, 1200.0]) {
        await tester.pumpWidget(
          sample([
            LightGauge(lux: lux),
            const LightStatus(
              status: 'Sufficient Light',
              assessment: 'Optimal',
            ),
            LightHistory(
              readings: [
                LightReading(
                  plantId: 1,
                  lux: lux,
                  timestamp: DateTime(2026, 12, 21),
                ),
              ],
            ),
            const LocationWeatherBar(location: 'Athens', condition: 'Sunny'),
            WeatherStats(temperatureC: lux == 0 ? 0 : 24, humidityPercent: 65),
          ]),
        );
        expect(find.text(lux.toInt().toString()), findsOneWidget);
        expect(find.text('${lux.toInt()} lx'), findsOneWidget);
        expect(find.text(lux == 0 ? '0°C' : '24°C'), findsOneWidget);
        expect(find.text('65%'), findsOneWidget);
      }
    },
  );

  testWidgets(
    'Week selection and care completion follow the parent across a month boundary',
    (tester) async {
      var selected = DateTime(2026, 12, 31);
      var more = 0;
      var completions = 0;
      Future<void> render(bool completed) => tester.pumpWidget(
        sample([
          WeeklyCalendarCard(
            selectedDay: selected,
            onDaySelected: (d) => selected = d,
            onSeeMore: () => more++,
          ),
          CareTaskRow(
            plantName: 'Fern',
            description: 'Watering',
            completed: completed,
            onComplete: () => completions++,
          ),
        ]),
      );
      await render(false);
      await tester.tap(find.text('1'));
      expect(selected, DateTime(2027, 1, 1));
      await render(false);
      await tester.tap(find.text('See more'));
      await tester.tap(find.byType(Checkbox));
      expect((more, completions), (1, 1));
      await render(true);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
      await tester.tap(find.byType(Checkbox));
      expect(completions, 1);
    },
  );
}
