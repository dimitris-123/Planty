import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planty/theme/app_theme.dart';
import 'package:planty/widgets/app_navigation.dart';

void main() {
  testWidgets('Each top bar forwards its own actions', (tester) async {
    final events = <String>[];
    Future<void> render(PreferredSizeWidget bar) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(appBar: bar),
      ),
    );
    await render(
      PlantyAppBar(
        onMenu: () => events.add('menu'),
        onNotifications: () => events.add('notifications'),
      ),
    );
    expect(find.text('Planty'), findsOneWidget);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.tap(find.byTooltip('Menu'));
    await render(
      SubpageTopBar(
        title: 'My Plants',
        onBack: () => events.add('subpage'),
        onSort: () => events.add('sort'),
      ),
    );
    expect(find.text('My Plants'), findsOneWidget);
    await tester.tap(find.byTooltip('Sort'));
    await tester.tap(find.byTooltip('Back'));
    await render(SubpageTopBar(title: 'Add a Plant', onBack: () {}));
    expect(find.byTooltip('Sort'), findsNothing);
    await render(DetailsTopBar(onBack: () => events.add('details')));
    expect(find.text('Plant Details'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    expect(events, ['notifications', 'menu', 'sort', 'subpage', 'details']);
  });

  testWidgets(
    'Home, Light and Diary report their index and follow parent selection',
    (tester) async {
      const labels = ['Home', 'Light', 'Diary'];
      final events = <int>[];
      var selected = 2;
      late StateSetter updateParent;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: StatefulBuilder(
            builder: (context, setState) {
              updateParent = setState;
              return Scaffold(
                bottomNavigationBar: PlantyBottomNavigationBar(
                  selectedIndex: selected,
                  onDestinationSelected: events.add,
                ),
              );
            },
          ),
        ),
      );
      void expectSelected(int index) {
        for (final (i, label) in labels.indexed) {
          expect(
            tester.getSemantics(find.text(label)).flagsCollection.isSelected,
            i == index ? Tristate.isTrue : Tristate.isFalse,
          );
        }
      }

      expect(
        find.descendant(
          of: find.byType(PlantyBottomNavigationBar),
          matching: find.byType(InkWell),
        ),
        findsNWidgets(3),
      );
      for (final (index, label) in labels.indexed) {
        await tester.tap(find.text(label));
        await tester.pump();
        expectSelected(selected);
        updateParent(() => selected = index);
        await tester.pumpAndSettle();
        expectSelected(index);
      }
      expect(events, [0, 1, 2]);
    },
  );
}
