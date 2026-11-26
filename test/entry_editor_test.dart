import 'package:chip_in/src/app_ui.dart';
import 'package:chip_in/src/entry_editor.dart';
import 'package:chip_in/src/exchange_rates.dart';
import 'package:chip_in/src/ledger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final _group = ExpenseGroup(
  id: 'cabin',
  name: 'Cabin trip',
  currency: 'USD',
  members: const [
    Member('blair', 'Blair'),
    Member('casey', 'Casey'),
    Member('alex', 'Alex'),
  ],
);

Future<void> _start(
  WidgetTester tester, {
  required ValueChanged<LedgerEntry?> onClosed,
  EntryKind kind = EntryKind.expense,
  LedgerEntry? existing,
  bool Function(LedgerEntry)? onUpdate,
  bool Function()? onDelete,
}) async {
  tester.view.devicePixelRatio = 2.75;
  tester.view.physicalSize = const Size(1080, 2088);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      theme: chipTheme(),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => onClosed(
              await openEntryEditor(
                context,
                group: _group,
                kind: kind,
                existing: existing,
                onUpdate: onUpdate,
                onDelete: onDelete,
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await _tap(tester, 'Open');
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _enterAmount(WidgetTester tester, String value) async {
  final input = find.byKey(const Key('entry-amount'));
  if (input.evaluate().isEmpty) await _tap(tester, 'Amount');
  await tester.enterText(input, value);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('creates a categorized expense with a single beneficiary', (
    tester,
  ) async {
    LedgerEntry? saved;
    await _start(tester, onClosed: (entry) => saved = entry);

    await _tap(tester, 'SAVE');
    expect(find.text('Select who paid'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('entry-title')),
      'Cabin snacks',
    );
    await tester.tap(find.byTooltip('Category'));
    await tester.pumpAndSettle();
    await _tap(tester, 'Groceries');
    await _enterAmount(tester, '27.55');
    await _tap(tester, 'By');
    await _tap(tester, 'Alex');
    await _tap(tester, 'For');
    expect(find.text(r'$9.18'), findsOneWidget);
    expect(find.text('for each'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Casey'));
    await tester.pumpAndSettle();
    await _tap(tester, 'DONE');
    await _tap(tester, 'SAVE');

    expect(saved?.title, 'Cabin snacks');
    expect(saved?.category, 'Groceries');
    expect(saved?.paidBy, {'alex': 2755});
    expect(saved?.owedInGroupCurrency, {'casey': 2755});
  });

  testWidgets(
    'multiple payers keep the unassigned amount with the first payer',
    (tester) async {
      LedgerEntry? saved;
      await _start(tester, onClosed: (entry) => saved = entry);
      await _enterAmount(tester, '12.00');
      await _tap(tester, 'By');
      await _tap(tester, 'Multiple');
      await _tap(tester, 'Alex');
      await _tap(tester, 'Blair');
      expect(find.text('Remainder'), findsOneWidget);
      final amount = find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(amount, '2.12');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await _tap(tester, 'SAVE');

      expect(saved?.paidBy, {'alex': 988, 'blair': 212});
      expect(saved?.owedInGroupCurrency, {
        'alex': 400,
        'blair': 400,
        'casey': 400,
      });
    },
  );

  testWidgets(
    'split dialog keeps people beside the inputs and switches split modes',
    (tester) async {
      LedgerEntry? saved;
      await _start(tester, onClosed: (entry) => saved = entry);
      await _enterAmount(tester, '2.00');
      await _tap(tester, 'By');
      await _tap(tester, 'Alex');
      await _tap(tester, 'For');
      final split = find.byKey(const Key('entry-split-dialog'));
      final people = find.descendant(
        of: split,
        matching: find.byType(FilterChip),
      );
      final summary = find.descendant(
        of: split,
        matching: find.text('for each'),
      );
      expect(
        tester.getTopLeft(people.first).dy - tester.getBottomLeft(summary).dy,
        lessThan(32),
      );
      await tester.tap(find.widgetWithText(FilterChip, 'Alex'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Blair'));
      await tester.pumpAndSettle();
      final percentageInput = find.descendant(
        of: find.byKey(const ValueKey('share-alex-true')),
        matching: find.byType(TextField),
      );
      expect(tester.widget<TextField>(percentageInput).controller?.text, '50');

      await _tap(tester, 'Use shares');
      final shareInput = find.descendant(
        of: find.byKey(const ValueKey('share-alex-false')),
        matching: find.byType(TextField),
      );
      expect(tester.widget<TextField>(shareInput).controller?.text, '1');
      await tester.enterText(shareInput, '2');
      await tester.pumpAndSettle();
      for (final key in [
        'split-amount-alex',
        'share-blair-false',
        'split-amount-blair',
      ]) {
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        final field = tester.widget<TextField>(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(TextField),
          ),
        );
        expect(field.focusNode!.hasFocus, isTrue);
      }
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await _tap(tester, 'SAVE');

      expect(saved?.beneficiaries, {'alex': 2, 'blair': 1});
      expect(saved?.owedInGroupCurrency, {'alex': 133, 'blair': 67});
    },
  );

  testWidgets('chooses a past date and converts foreign currency offline', (
    tester,
  ) async {
    LedgerEntry? saved;
    await _start(tester, onClosed: (entry) => saved = entry);
    await _enterAmount(tester, '2.00');
    await _tap(tester, 'By');
    await _tap(tester, 'Alex');
    await _tap(tester, 'More');
    await _tap(tester, 'Currency');
    await _tap(tester, 'Australian Dollar');
    expect(find.text(r'A$2.00'), findsOneWidget);
    expect(find.text('Exchange rate'), findsNothing);
    await _tap(tester, 'Date');
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await _tap(tester, '1');
    await _tap(tester, 'OK');
    await _tap(tester, 'SAVE');

    final now = DateTime.now();
    expect(saved?.date, DateTime(now.year, now.month - 1));
    expect(saved?.amount, 200);
    expect(saved?.currency, 'AUD');
    expect(
      saved?.baseAmount,
      convertAmount(200, 'AUD', 'USD', defaultRate('AUD', 'USD')!),
    );
  });

  testWidgets('editing and deleting a payment uses the details screen', (
    tester,
  ) async {
    const entryId = 'payment-entry';
    final payment = LedgerEntry(
      id: entryId,
      kind: EntryKind.payment,
      title: '',
      date: DateUtils.dateOnly(DateTime.now()),
      currency: 'USD',
      amount: 400,
      baseAmount: 400,
      paidBy: {'blair': 400},
      beneficiaries: {'alex': 1},
    );
    LedgerEntry? updated;
    var deleted = false;
    await _start(
      tester,
      kind: EntryKind.payment,
      existing: payment,
      onClosed: (_) {},
      onUpdate: (entry) {
        updated = entry;
        return true;
      },
      onDelete: () => deleted = true,
    );
    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);

    await _tap(tester, 'EDIT');
    await _enterAmount(tester, '5.18');
    await _tap(tester, 'DONE');
    expect(find.text('EDIT'), findsOneWidget);
    expect(find.text(r'$5.18'), findsOneWidget);
    expect(updated?.id, entryId);
    expect(updated?.paidBy, {'blair': 518});

    await _tap(tester, 'EDIT');
    await _tap(tester, 'Delete');
    expect(find.text('Delete payment?'), findsOneWidget);
    await _tap(tester, 'CANCEL');
    expect(deleted, false);
    await _tap(tester, 'Delete');
    await _tap(tester, 'DELETE');
    expect(deleted, true);
    expect(find.text('Open'), findsOneWidget);
  });
}
