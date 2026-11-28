import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:assignment_two_flutter_ui/main.dart';

void main() {
  Future<void> pumpMobileApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const StudyFlowApp());
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> tapNavigation(WidgetTester tester, int index) async {
    final bar = tester.getRect(find.byType(BottomNavigationBar));
    await tester.tapAt(
      Offset(bar.left + bar.width * (index + 0.5) / 4, bar.center.dy),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'PageController bottom navigation opens all four required pages',
    (tester) async {
      await pumpMobileApp(tester);

      final pageView = tester.widget<PageView>(find.byType(PageView));
      expect(pageView.physics, isA<NeverScrollableScrollPhysics>());
      expect(find.text('Moin Uddin Chisty'), findsOneWidget);
      expect(find.text('MC'), findsOneWidget);

      await tapNavigation(tester, 1);
      expect(find.text('Tasks'), findsNWidgets(2));
      expect(
        tester
            .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
            .currentIndex,
        1,
      );

      await tapNavigation(tester, 2);
      expect(find.text('Moin Uddin Chisty'), findsOneWidget);
      expect(find.text('2210238'), findsOneWidget);
      expect(find.text('2210238@iub.edu.bd'), findsOneWidget);
      expect(find.text('01643676669'), findsOneWidget);
      expect(find.text('CSE'), findsOneWidget);
      expect(find.text('12th'), findsOneWidget);

      await tapNavigation(tester, 3);
      expect(find.text('Progress'), findsNWidgets(2));
    },
  );

  testWidgets('task search, sort, add, and clear controls work', (
    tester,
  ) async {
    await pumpMobileApp(tester);
    await tapNavigation(tester, 1);

    expect(find.text('5 OPEN · 0 DONE'), findsOneWidget);
    await tester.tap(find.text('Show completed'));
    await tester.pumpAndSettle();
    expect(find.text('No completed tasks yet.'), findsOneWidget);
    await tester.tap(find.text('Show open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'database');
    await tester.pumpAndSettle();
    expect(find.text('Prepare database assignment'), findsOneWidget);
    expect(find.text('Read chapter 4 and make notes'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('clear-task-search')));
    await tester.pumpAndSettle();
    expect(find.text('Read chapter 4 and make notes'), findsOneWidget);

    await tester.tap(find.byTooltip('Sort tasks'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Complete weekly problem set')).dy,
      lessThan(
        tester.getTopLeft(find.text('Read chapter 4 and make notes')).dy,
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'database');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-task-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add task'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a task name first.'), findsOneWidget);
    expect(find.text('Add a task'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).last,
      'Review graph algorithms',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add task'));
    await tester.pumpAndSettle();
    expect(find.text('6 OPEN · 0 DONE'), findsOneWidget);
    expect(find.text('Review graph algorithms'), findsOneWidget);

    await tapNavigation(tester, 0);
    expect(
      find.byKey(const ValueKey('home-task-Review graph algorithms')),
      findsOneWidget,
    );
  });

  testWidgets('task completion updates Home and Progress', (tester) async {
    await pumpMobileApp(tester);
    await tapNavigation(tester, 1);

    await tester.tap(find.byIcon(Icons.check_box_outline_blank_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('4 OPEN · 1 DONE'), findsOneWidget);

    await tapNavigation(tester, 0);
    expect(find.text('DONE'), findsOneWidget);

    await tapNavigation(tester, 3);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('completed-task-count-card')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('home links open Tasks and class schedule', (tester) async {
    await pumpMobileApp(tester);

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.text('Tasks'), findsNWidgets(2));

    await tapNavigation(tester, 0);
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text("Today's classes"), findsNWidgets(2));
    expect(find.text('Computer Networks'), findsNWidgets(2));
  });

  testWidgets('progress week controls and subject details work', (
    tester,
  ) async {
    await pumpMobileApp(tester);
    await tapNavigation(tester, 3);

    expect(find.text('This week · Nov 8–14'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('previous-week')));
    await tester.pumpAndSettle();
    expect(find.text('Last week · Nov 1–7'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('next-week')));
    await tester.pumpAndSettle();
    expect(find.text('This week · Nov 8–14'), findsOneWidget);

    await tester.ensureVisible(find.text('View all'));
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();
    expect(find.text('Subject progress'), findsOneWidget);
    expect(find.text('Database Systems · 62%'), findsOneWidget);
  });

  testWidgets('profile preferences and settings controls respond', (
    tester,
  ) async {
    await pumpMobileApp(tester);
    await tapNavigation(tester, 2);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);

    final dailyReminderSwitch = find.byType(Switch).at(1);
    await tester.tap(dailyReminderSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(dailyReminderSwitch).value, isFalse);

    await tester.tap(find.byTooltip('Profile settings'));
    await tester.pumpAndSettle();
    expect(find.text('Profile settings'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(
      find.text('This study planner demo has no account session to end.'),
      findsOneWidget,
    );
  });

  testWidgets('dark mode switch changes the app theme globally', (
    tester,
  ) async {
    await pumpMobileApp(tester);
    await tapNavigation(tester, 2);

    final darkModeSwitch = find.byType(Switch).at(2);
    expect(tester.widget<Switch>(darkModeSwitch).value, isFalse);
    await tester.tap(darkModeSwitch);
    await tester.pumpAndSettle();

    final pageViewContext = tester.element(find.byType(PageView));
    expect(Theme.of(pageViewContext).brightness, Brightness.dark);
    expect(
      Theme.of(pageViewContext).colorScheme.surface,
      const Color(0xFF1A2232),
    );
    expect(tester.widget<Switch>(darkModeSwitch).value, isTrue);

    await tapNavigation(tester, 0);
    expect(
      Theme.of(tester.element(find.byType(PageView))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('profile preference switches retain their session values', (
    tester,
  ) async {
    await pumpMobileApp(tester);
    await tapNavigation(tester, 2);

    final dailyReminderSwitch = find.byType(Switch).at(1);
    await tester.tap(dailyReminderSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(dailyReminderSwitch).value, isFalse);

    await tapNavigation(tester, 0);
    await tapNavigation(tester, 2);
    expect(tester.widget<Switch>(find.byType(Switch).at(1)).value, isFalse);
  });
}
