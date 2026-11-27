import 'package:chip_in/src/chip_in.dart';
import 'package:chip_in/src/group_journal_memory.dart';
import 'package:chip_in/src/group_store.dart';
import 'package:chip_in/src/ledger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> tapTooltip(WidgetTester tester, String tooltip) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

Future<void> enterAmount(WidgetTester tester, String amount) async {
  final input = find.byKey(const Key('entry-amount'));
  if (input.evaluate().isEmpty) await tapText(tester, 'Amount');
  await tester.enterText(input, amount);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('outward swipes open the drawers from the bottom half', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 759);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final store = GroupStore(journal: MemoryGroupJournal(), watch: false);
    await store.ready;
    await store.put(
      ExpenseGroup(id: 'trip', name: 'Cabin trip', currency: 'USD'),
    );
    await tester.pumpWidget(ChipIn(store: store));
    await tester.pumpAndSettle();

    Future<void> swipe(double distance) async {
      await tester.dragFrom(const Offset(190, 580), Offset(distance, 0));
      await tester.pumpAndSettle();
    }

    await swipe(130);
    expect(find.text('Groups'), findsOneWidget);
    await tester.tapAt(const Offset(365, 580));
    await tester.pumpAndSettle();
    expect(find.text('Groups'), findsNothing);

    await swipe(-130);
    expect(find.text('No expenses'), findsOneWidget);
    expect(find.text('Group settings'), findsNothing);
    await swipe(-130);
    expect(find.text('Group settings'), findsOneWidget);
    await tapText(tester, 'Group history');
    expect(find.text('Group created'), findsOneWidget);
    await tapTooltip(tester, 'Back');
    expect(find.text('No expenses'), findsOneWidget);
    await swipe(130);
    expect(find.text('No expenses'), findsNothing);
    expect(find.text('Groups'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    store.dispose();
  });

  testWidgets('Cabin trip settles, rolls back and restores from history', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.75;
    tester.view.physicalSize = const Size(1080, 2088);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final local = MemoryGroupJournal();
    GroupStore open() => GroupStore(journal: local, watch: false);
    final store = open();
    await tester.pumpWidget(ChipIn(store: store));
    await tapText(tester, 'New group');
    await tester.enterText(find.byType(TextField), 'Cabin trip');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    final peopleInput = find.byType(TextField);
    final peopleFocus = tester.widget<TextField>(peopleInput).focusNode!;
    expect(peopleFocus.hasFocus, isTrue);
    for (final name in ['Blair', 'Casey', 'Alex']) {
      await tester.enterText(peopleInput, name);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(peopleFocus.hasFocus, isTrue);
      expect(find.text(name), findsOneWidget);
    }
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.text('Cabin trip'), findsOneWidget);
    expect(find.text(r'$0.00'), findsNWidgets(3));
    await tapText(tester, 'Expenses');
    expect(find.text('No expenses'), findsOneWidget);

    await tapTooltip(tester, 'Add');
    await tapText(tester, 'New expense');
    await tester.enterText(find.byKey(const Key('entry-title')), 'Groceries');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('entry-amount')))
          .focusNode!
          .hasFocus,
      isTrue,
    );
    await enterAmount(tester, '27.55');
    await tapText(tester, 'By');
    await tapText(tester, 'Alex');
    await tapText(tester, 'SAVE');
    expect(find.text('Groceries'), findsOneWidget);

    await tapTooltip(tester, 'Add');
    await tapText(tester, 'New payment');
    await enterAmount(tester, '4.00');
    await tapText(tester, 'From');
    await tapText(tester, 'Blair');
    await tapText(tester, 'To');
    await tapText(tester, 'Alex');
    await tapText(tester, 'SAVE');

    await tapText(tester, 'Overview');
    expect(find.text(r'$14.37'), findsOneWidget);
    expect(find.text(r'-$5.18'), findsOneWidget);
    expect(find.text(r'-$9.18'), findsOneWidget);
    await tapText(tester, 'Settle up');
    await tapText(tester, 'Suggested payments');
    await tapText(tester, r'$5.18');
    await tapText(tester, r'$9.18');
    await tapText(tester, 'Save payments');
    expect(find.text('No payments'), findsOneWidget);
    await tapTooltip(tester, 'Back');
    expect(find.text(r'$0.00'), findsNWidgets(3));

    await tapTooltip(tester, 'More options');
    await tapText(tester, 'Group history');
    await tapText(tester, 'Payments');
    expect(find.text('2 payments added'), findsOneWidget);
    expect(find.text('Expense added'), findsNothing);
    await tester.tap(find.text('Restore before').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'RESTORE');
    expect(find.text('Group restored'), findsOneWidget);
    expect(find.text('2 payments added'), findsOneWidget);
    expect(store.active!.entries, hasLength(2));
    await tester.tap(find.text('Restore before').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'RESTORE');
    expect(store.active!.entries, hasLength(4));
    await tapTooltip(tester, 'Back');
    expect(find.text(r'$0.00'), findsNWidgets(3));

    await tapTooltip(tester, 'More options');
    await tapText(tester, 'Archive group');
    await tapText(tester, 'ARCHIVE');
    expect(store.active, isNull);
    await tapText(tester, 'Archived groups');
    await tapText(tester, 'Cabin trip');
    expect(find.text('Group archived'), findsOneWidget);
    await tester.tap(find.text('Restore before').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'RESTORE');
    expect(store.active!.name, 'Cabin trip');

    await tester.pumpWidget(const SizedBox.shrink());
    store.dispose();
    final reopened = open();
    await tester.pumpWidget(ChipIn(store: reopened));
    expect(find.text('Cabin trip'), findsOneWidget);
    expect(find.text(r'$0.00'), findsNWidgets(3));
    expect(reopened.active!.entries.map((entry) => entry.kind), [
      EntryKind.expense,
      EntryKind.payment,
      EntryKind.payment,
      EntryKind.payment,
    ]);
    await tester.pumpWidget(const SizedBox.shrink());
    reopened.dispose();
  });
}
