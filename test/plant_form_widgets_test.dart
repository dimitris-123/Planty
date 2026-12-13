import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planty/theme/app_theme.dart';
import 'package:planty/widgets/app_fields.dart';
import 'package:planty/widgets/plant_form_widgets.dart';

Widget sample(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Center(child: SizedBox(width: 380, child: child)),
  ),
);

void main() {
  testWidgets('Upload displays the parent photo and requests replacement', (
    tester,
  ) async {
    const photo = AssetImage('assets/icons/spa.png');
    var picks = 0;
    Future<void> render(ImageProvider? image) => tester.pumpWidget(
      sample(UploadPhotoContainer(image: image, onPickPhoto: () => picks++)),
    );
    await render(null);
    final upload = find.byType(UploadPhotoContainer);
    expect(tester.getSize(upload), const Size(380, 210));
    expect(find.text('Upload Plant Photo'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    await tester.tap(upload);
    expect(picks, 1);
    await render(photo);
    expect(find.image(photo), findsOneWidget);
    expect(find.text('Upload Plant Photo'), findsNothing);
    await tester.tap(upload);
    expect(picks, 2);
    await render(null);
    expect(find.text('Upload Plant Photo'), findsOneWidget);
    expect(find.image(photo), findsNothing);
  });

  testWidgets('Reminder requests both changes and follows the parent value', (
    tester,
  ) async {
    final changes = <bool>[];
    Future<void> render(bool value) => tester.pumpWidget(
      sample(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppTextField(label: 'Plant Name'),
            ReminderCard(value: value, onChanged: changes.add),
            if (value)
              AppDropdown<int>(
                label: 'Watering frequency',
                value: 3,
                items: const [
                  DropdownMenuItem(value: 3, child: Text('Every 3 days')),
                ],
                onChanged: (_) {},
              ),
          ],
        ),
      ),
    );
    final toggle = find.byType(Switch);
    await render(false);
    expect(tester.getSize(find.byType(ReminderCard)), const Size(380, 64));
    expect(tester.widget<Switch>(toggle).value, isFalse);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(changes, [true]);
    expect(tester.widget<Switch>(toggle).value, isFalse);
    await render(true);
    expect(tester.widget<Switch>(toggle).value, isTrue);
    expect(find.text('Every 3 days'), findsOneWidget);
    await tester.tap(toggle);
    expect(changes, [true, false]);
    await render(false);
    expect(tester.widget<Switch>(toggle).value, isFalse);
    expect(find.text('Every 3 days'), findsNothing);
  });
}
