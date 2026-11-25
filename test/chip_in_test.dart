import 'package:chip_in/src/chip_in.dart';
import 'package:chip_in/src/group_store.dart';
import 'package:chip_in/src/ledger.dart';
import 'package:flutter/material.dart';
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
  testWidgets('Cabin trip settles and restores from the local ledger', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.75;
    tester.view.physicalSize = const Size(1080, 2088);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final local = <String, String>{};
    GroupStore open() => GroupStore(
      read: (key) => local[key],
      write: (key, value) => local[key] = value,
      watch: false,
    );
    final store = open();
    await tester.pumpWidget(ChipIn(store: store));
    await tapText(tester, 'New group');
    await tester.enterText(find.byType(TextField), 'Cabin trip');
    await tapText(tester, 'NEXT');
    for (final name in ['Blair', 'Casey', 'Alex']) {
      await tester.enterText(find.byType(TextField), name);
      await tester.pumpAndSettle();
      await tapText(tester, 'ADD');
    }
    await tapText(tester, 'CREATE');
    expect(find.text('Cabin trip'), findsOneWidget);
    expect(find.text(r'$0.00'), findsNWidgets(3));
    await tapText(tester, 'Expenses');
    expect(find.text('No expenses'), findsOneWidget);

    await tapTooltip(tester, 'Add');
    await tapText(tester, 'New expense');
    await tester.enterText(find.byKey(const Key('entry-title')), 'Groceries');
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
