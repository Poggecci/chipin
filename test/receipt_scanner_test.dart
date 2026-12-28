import 'package:chip_in/src/chip_in.dart';
import 'package:chip_in/src/group_journal_memory.dart';
import 'package:chip_in/src/group_store.dart';
import 'package:chip_in/src/ledger.dart';
import 'package:chip_in/src/receipt_model.dart';
import 'package:chip_in/src/receipt_ocr.dart';
import 'package:chip_in/src/receipt_scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeOcrEngine implements ReceiptOcrEngine {
  _FakeOcrEngine(this.prices);

  final List<DetectedPrice> prices;

  @override
  void warmup() {}

  @override
  Future<List<DetectedPrice>> scanReceiptPrices(String dataUrl) async => prices;

  @override
  Future<({double? amount, String rawText})> recognizeCrop(
    String dataUrl,
    NormalizedBox box, {
    bool expectDollarPrefix = false,
  }) async => (amount: null, rawText: '');
}

void main() {
  const alice = Member('a', 'Alice');
  const bob = Member('b', 'Bob');
  const carol = Member('c', 'Carol');
  const members = [alice, bob, carol];

  group('receipt math', () {
    test('computes proportional tax and tip multiplier across items', () {
      final highlights = [
        ReceiptHighlight(
          id: 'h1',
          role: HighlightRole.item,
          strokes: const [],
          box: const NormalizedBox(x: 0.7, y: 0.3, width: 0.2, height: 0.03),
          amount: 20.00,
          ocrStatus: HighlightOcrStatus.done,
          assignees: const ['a'],
        ),
        ReceiptHighlight(
          id: 'h2',
          role: HighlightRole.item,
          strokes: const [],
          box: const NormalizedBox(x: 0.7, y: 0.36, width: 0.2, height: 0.03),
          amount: 30.00,
          ocrStatus: HighlightOcrStatus.done,
          assignees: const ['b'],
        ),
        ReceiptHighlight(
          id: 'h3',
          role: HighlightRole.item,
          strokes: const [],
          box: const NormalizedBox(x: 0.7, y: 0.42, width: 0.2, height: 0.03),
          amount: 10.00,
          ocrStatus: HighlightOcrStatus.done,
          assignees: const ['a', 'b'],
          splitMode: ItemSplitMode.equal,
        ),
        ReceiptHighlight(
          id: 'sub',
          role: HighlightRole.subtotal,
          strokes: const [],
          box: const NormalizedBox(x: 0.7, y: 0.6, width: 0.2, height: 0.03),
          amount: 60.00,
          ocrStatus: HighlightOcrStatus.done,
          assignees: const [],
        ),
        ReceiptHighlight(
          id: 'tot',
          role: HighlightRole.total,
          strokes: const [],
          box: const NormalizedBox(x: 0.7, y: 0.7, width: 0.2, height: 0.03),
          amount: 66.00,
          ocrStatus: HighlightOcrStatus.done,
          assignees: const [],
        ),
      ];

      final summary = computeReceiptSummary(
        highlights: highlights,
        members: members,
        manualTip: 12.00,
      );

      expect(summary.itemsSum, closeTo(60.00, 0.001));
      expect(summary.subtotalDiff, closeTo(0.0, 0.001));
      expect(summary.effectiveTotal, closeTo(78.00, 0.001));
      expect(summary.multiplier, closeTo(1.3, 0.001));

      // Alice: (20 + 5) * 1.3 = 32.50, Bob: (30 + 5) * 1.3 = 45.50
      expect(summary.perPerson[0].finalTotal, closeTo(32.50, 0.001));
      expect(summary.perPerson[1].finalTotal, closeTo(45.50, 0.001));
      expect(summary.perPerson[2].finalTotal, closeTo(0.0, 0.001));

      final split = toLedgerSplit(summary, 'USD');
      expect(split.totalMinor, 7800);
      expect(split.beneficiaries, {'a': 3250, 'b': 4550});
    });

    test('supports ratio and exact item split modes', () {
      final ratioItem = ReceiptHighlight(
        id: 'r1',
        role: HighlightRole.item,
        strokes: const [],
        box: const NormalizedBox(x: 0.7, y: 0.3, width: 0.2, height: 0.03),
        amount: 30.00,
        ocrStatus: HighlightOcrStatus.manual,
        assignees: const ['a', 'b'],
        splitMode: ItemSplitMode.ratio,
        shares: const {'a': 2, 'b': 1},
      );
      final ratioMap = getHighlightMemberAmounts(ratioItem);
      expect(ratioMap['a'], closeTo(20.0, 0.001));
      expect(ratioMap['b'], closeTo(10.0, 0.001));

      final exactItem = ReceiptHighlight(
        id: 'e1',
        role: HighlightRole.item,
        strokes: const [],
        box: const NormalizedBox(x: 0.7, y: 0.4, width: 0.2, height: 0.03),
        amount: 25.00,
        ocrStatus: HighlightOcrStatus.manual,
        assignees: const ['a', 'c'],
        splitMode: ItemSplitMode.exact,
        shares: const {'a': 17.50, 'c': 7.50},
      );
      final exactMap = getHighlightMemberAmounts(exactItem);
      expect(exactMap['a'], closeTo(17.50, 0.001));
      expect(exactMap['c'], closeTo(7.50, 0.001));
    });

    test('matches stroke box to detected price on the same line only', () {
      const prices = [
        DetectedPrice(
          id: 'p1',
          amount: 11.50,
          rawText: r'$11.50',
          confidence: 95,
          box: NormalizedBox(x: 0.72, y: 0.28, width: 0.16, height: 0.025),
          label: 'TRUFFLE FRIES',
        ),
        DetectedPrice(
          id: 'p2',
          amount: 22.00,
          rawText: r'$22.00',
          confidence: 95,
          box: NormalizedBox(x: 0.72, y: 0.34, width: 0.16, height: 0.025),
          label: 'MOFONGO',
        ),
      ];

      final hit = matchBoxToDetectedPrice(
        const NormalizedBox(x: 0.70, y: 0.282, width: 0.18, height: 0.022),
        prices,
      );
      expect(hit?.id, 'p1');
      expect(hit?.amount, 11.50);

      final miss = matchBoxToDetectedPrice(
        const NormalizedBox(x: 0.70, y: 0.50, width: 0.18, height: 0.022),
        prices,
      );
      expect(miss, isNull);
    });

    test('even split mode divides total evenly across selected members', () {
      final summary = computeReceiptSummary(
        highlights: const [],
        members: members,
        manualBillTotal: 100.00,
        manualTip: 20.00,
        splitMode: ReceiptSplitMode.even,
        evenSplitMemberIds: const {'a', 'b'},
      );
      expect(summary.effectiveTotal, closeTo(120.00, 0.001));
      expect(summary.perPerson[0].finalTotal, closeTo(60.00, 0.001));
      expect(summary.perPerson[1].finalTotal, closeTo(60.00, 0.001));
      expect(summary.perPerson[2].finalTotal, closeTo(0.0, 0.001));
    });
  });

  testWidgets('ReceiptScannerPage supports even split and returns result', (
    tester,
  ) async {
    final group = ExpenseGroup(
      id: 'g1',
      name: 'Dinner',
      currency: 'USD',
      members: members,
    );

    ReceiptSplitResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await openReceiptScanner(
                context,
                group: group,
                ocr: _FakeOcrEngine(const []),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Snap, highlight, split.'), findsOneWidget);
    await tester.tap(find.text('Split Total'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('receipt-title')), 'Bistro');
    final totalField = find.byType(TextField).at(1);
    await tester.enterText(totalField, '90');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('receipt-save')));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.title, 'Bistro');
    expect(result!.amount, 9000);
    expect(result!.beneficiaries, {'a': 3000, 'b': 3000, 'c': 3000});
  });

  testWidgets('WelcomePage can start from a receipt and create a group', (
    tester,
  ) async {
    final store = GroupStore(journal: MemoryGroupJournal(), watch: false);
    await store.ready;
    await tester.pumpWidget(ChipIn(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Scan receipt'), findsOneWidget);
    await tester.tap(find.text('Scan receipt'));
    await tester.pumpAndSettle();

    expect(find.text('Snap, highlight, split.'), findsOneWidget);
    await tester.tap(find.text('Split Total'));
    await tester.pumpAndSettle();

    // Add a second person inline ("Alex") alongside default "You"
    await tester.tap(find.byKey(const Key('receipt-add-person')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('receipt-add-person-input')),
      'Alex',
    );
    await tester.tap(find.byKey(const Key('receipt-add-person-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('receipt-title')), 'Taco Night');
    final totalField = find.byType(TextField).at(1);
    await tester.enterText(totalField, '40');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('receipt-save')));
    await tester.pumpAndSettle();

    // Group is automatically created and opened with the expense and balances
    expect(store.active, isNotNull);
    expect(store.active!.name, 'Taco Night');
    expect(store.active!.members.map((m) => m.name), ['You', 'Alex']);
    expect(store.active!.entries, hasLength(1));
    expect(store.active!.entries.first.amount, 4000);
    expect(find.text('Taco Night'), findsOneWidget);
    expect(find.text(r'$20.00'), findsOneWidget);
    expect(find.text(r'-$20.00'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    store.dispose();
  });
}
