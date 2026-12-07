import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planty/theme/app_theme.dart';
import 'package:planty/widgets/app_buttons.dart';
import 'package:planty/widgets/app_fields.dart';
import 'package:planty/widgets/app_filters.dart';

Widget sample(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Center(child: SizedBox(width: 380, child: child)),
  ),
);

void main() {
  testWidgets('PrimaryButton accepts presses only when ready', (tester) async {
    var presses = 0;
    Future<void> render({bool enabled = true, bool loading = false}) =>
        tester.pumpWidget(
          sample(
            PrimaryButton(
              text: 'Save',
              onPressed: () => presses++,
              enabled: enabled,
              loading: loading,
            ),
          ),
        );
    await render();
    expect(tester.getSize(find.byType(FilledButton)), const Size(380, 48));
    await tester.tap(find.text('Save'));
    await render(enabled: false);
    await tester.tap(find.text('Save'));
    await render(loading: true);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    expect(presses, 1);
    await render();
    await tester.tap(find.text('Save'));
    expect(presses, 2);
  });

  testWidgets('Text validation preserves edits across parent rebuilds', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    String? lastInput;
    Widget field() => sample(
      Form(
        key: form,
        child: AppTextField(
          label: 'Plant Name',
          initialValue: 'Fern',
          validator: (text) =>
              (text ?? '').trim().length < 3 ? 'Too short' : null,
          onChanged: (text) => lastInput = text,
        ),
      ),
    );
    await tester.pumpWidget(field());
    expect(find.text('Fern'), findsOneWidget);
    expect(tester.getSize(find.byType(InputDecorator)).height, 56);
    await tester.enterText(find.byType(TextFormField), 'Fi');
    expect(form.currentState!.validate(), isFalse);
    await tester.pumpWidget(field());
    expect(find.text('Too short'), findsOneWidget);
    expect(find.text('Fi'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Ficus');
    expect(form.currentState!.validate(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Too short'), findsNothing);
    expect(lastInput, 'Ficus');
    expect(find.text('Ficus'), findsOneWidget);
  });

  testWidgets('A supplied text controller can read and replace input', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'First');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      sample(AppTextField(label: 'Name', controller: controller)),
    );
    expect(find.text('First'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Second');
    expect(controller.text, 'Second');
    controller.text = 'Third';
    await tester.pump();
    expect(find.text('Third'), findsOneWidget);
  });

  testWidgets('Dropdown validates and returns the selected typed value', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    final changes = <int?>[];
    Widget field(int? value) => sample(
      Form(
        key: form,
        child: AppDropdown<int>(
          label: 'Frequency',
          hint: 'Select option',
          value: value,
          items: const [
            DropdownMenuItem(value: 3, child: Text('Three days')),
            DropdownMenuItem(value: 7, child: Text('Seven days')),
          ],
          onChanged: changes.add,
          validator: (value) => value == null ? 'Choose a frequency' : null,
        ),
      ),
    );
    await tester.pumpWidget(field(null));
    expect(tester.getSize(find.byType(InputDecorator)).height, 56);
    expect(form.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Choose a frequency'), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seven days').last);
    await tester.pumpAndSettle();
    expect(changes, [7]);
    expect(form.currentState!.validate(), isTrue);
    await tester.pumpWidget(field(3));
    expect(
      tester
          .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
          .value,
      3,
    );
    expect(find.text('Choose a frequency'), findsNothing);
    expect(changes, [7]);
  });

  testWidgets('Search emits raw edits, submission and clearing', (
    tester,
  ) async {
    final changes = <String>[];
    String? submitted;
    await tester.pumpWidget(
      sample(
        AppSearchBar(
          hint: 'Search plants...',
          onChanged: changes.add,
          onSubmitted: (value) => submitted = value,
        ),
      ),
    );
    final input = find.byType(EditableText);
    expect(tester.getSize(find.byType(SearchBar)).height, 56);
    await tester.enterText(input, ' fern ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    expect(submitted, ' fern ');
    await tester.enterText(input, '');
    expect(changes, [' fern ', '']);
  });

  testWidgets('Filter proposes both states and follows its parent', (
    tester,
  ) async {
    final changes = <bool>[];
    Widget chip(bool selected) => sample(
      AppFilterChip(
        label: 'Filter',
        selected: selected,
        onSelected: changes.add,
      ),
    );
    await tester.pumpWidget(chip(false));
    await tester.tap(find.text('Filter'));
    expect(changes, [true]);
    expect(
      tester.widget<FilterChip>(find.byType(FilterChip)).selected,
      isFalse,
    );
    await tester.pumpWidget(chip(true));
    await tester.tap(find.text('Filter'));
    expect(changes, [true, false]);
  });
}
