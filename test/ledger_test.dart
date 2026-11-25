import 'package:chip_in/src/group_store.dart';
import 'package:chip_in/src/ledger.dart';
import 'package:flutter_test/flutter_test.dart';

const _members = [
  Member('alex', 'Alex'),
  Member('blair', 'Blair'),
  Member('casey', 'Casey'),
];

void main() {
  test(
    'Cabin trip matches the Android balance, spending, and payment amounts',
    () {
      final expense = _entry(
        id: 'lunch',
        amount: 2755,
        paidBy: {'alex': 2755},
        beneficiaries: {'alex': 1, 'blair': 1, 'casey': 1},
      );
      final payment = _entry(
        id: 'payment',
        kind: EntryKind.payment,
        amount: 400,
        paidBy: {'blair': 400},
        beneficiaries: {'alex': 400},
        splitMode: SplitMode.amounts,
      );

      final totals = GroupTotals(_group([expense, payment]));
      expect(totals.balances, {'alex': 1437, 'blair': -518, 'casey': -918});
      expect(totals.spending, {'alex': 918, 'blair': 918, 'casey': 918});
    expect(totals.spendingFor(['alex', 'blair']), 1837);
      expect(totals.total, 2755);
      expect(
        totals.settlements.map(
          (payment) => (payment.from, payment.to, payment.amount),
        ),
        unorderedEquals([('blair', 'alex', 518), ('casey', 'alex', 918)]),
      );
    },
  );

  test('fractional shares accumulate before displayed amounts are rounded', () {
    final entries = [
      for (final id in ['one', 'two'])
        _entry(
          id: id,
          amount: 1,
          paidBy: {'alex': 1},
          beneficiaries: {'alex': 1, 'blair': 1, 'casey': 1},
        ),
    ];

    expect(GroupTotals(_group(entries.take(1))).spending, {
      'alex': 0,
      'blair': 0,
      'casey': 0,
    });
    final totals = GroupTotals(_group(entries));
    expect(totals.spending, {'alex': 1, 'blair': 1, 'casey': 1});
    expect(totals.total, 2);
  });

  test('multiple payers and exact custom amounts both affect the balances', () {
    final expense = _entry(
      id: 'cabin',
      amount: 2755,
      paidBy: {'alex': 2000, 'blair': 755},
      beneficiaries: {'alex': 1000, 'blair': 500, 'casey': 1255},
      splitMode: SplitMode.amounts,
    );
    final totals = GroupTotals(_group([expense]));

    expect(expense.paidInGroupCurrency, {'alex': 2000, 'blair': 755});
    expect(expense.owedInGroupCurrency, {
      'alex': 1000,
      'blair': 500,
      'casey': 1255,
    });
    expect(totals.balances, {'alex': 1000, 'blair': 255, 'casey': -1255});
  });

  test('exchange rates round once in the target currency minor unit', () {
    expect(convertAmount(2755, 'JPY', 'USD', '0,0061'), 1681);
    expect(convertAmount(345, 'USD', 'JPY', '150'), 518);
    expect(convertAmount(1235, 'USD', 'BHD', '0.376'), 4644);
    expect(convertAmount(1, 'BHD', 'USD', '5'), 1);
    expect(convertAmount(2755, 'JPY', 'USD', '0'), isNull);
  });

  test('settlement finds a four-payment partition in a six-person group', () {
    final group = _group(
      [
        _entry(
          id: 'shared',
          amount: 2000,
          paidBy: {'alex': 900, 'blair': 800, 'casey': 300},
          beneficiaries: {'dana': 800, 'eli': 700, 'fin': 500},
          splitMode: SplitMode.amounts,
        ),
      ],
      members: [
        ..._members,
        const Member('dana', 'Dana'),
        const Member('eli', 'Eli'),
        const Member('fin', 'Fin'),
      ],
    );

    final totals = GroupTotals(group);
    final unsettled = totals.balances;
    expect(totals.settlements, hasLength(4));
    for (final payment in totals.settlements) {
      unsettled.update(payment.from, (balance) => balance + payment.amount);
      unsettled.update(payment.to, (balance) => balance - payment.amount);
    }
    expect(unsettled.values, everyElement(0));
  });

  test('group and foreign expense survive a store restart', () {
    final disk = <String, String>{};
    GroupStore restart() => GroupStore(
      read: (key) => disk[key],
      write: (key, value) => disk[key] = value,
      watch: false,
    );

    final group = _group([
      _entry(
        id: 'supplies',
        amount: 2755,
        currency: 'JPY',
        baseAmount: 1681,
        exchangeRate: '0.0061',
        createdAt: DateTime(2026, 11, 25, 13, 30),
        paidBy: {'alex': 1500, 'blair': 1255},
        beneficiaries: {'alex': 2000, 'casey': 755},
        splitMode: SplitMode.amounts,
        category: 'Groceries',
        note: 'Receipt saved at the cabin',
      ),
    ]);
    final first = restart();
    expect(first.hasStarted, isFalse);
    first.put(group);
    first.dispose();

    final reopened = restart();
    expect(reopened.hasStarted, isTrue);
    expect(reopened.loadError, isNull);
    expect(reopened.byId(group.id)?.toJson(), group.toJson());
    reopened.remove(group.id);
    reopened.dispose();

    final empty = restart();
    expect(empty.groups, isEmpty);
    expect(empty.hasStarted, isTrue);
    empty.dispose();
  });
}

ExpenseGroup _group(
  Iterable<LedgerEntry> entries, {
  Iterable<Member> members = _members,
}) => ExpenseGroup(
  id: 'cabin-trip',
  name: 'Cabin trip',
  currency: 'USD',
  members: members,
  entries: entries,
);

LedgerEntry _entry({
  required String id,
  required int amount,
  required Map<String, int> paidBy,
  required Map<String, int> beneficiaries,
  EntryKind kind = EntryKind.expense,
  SplitMode splitMode = SplitMode.shares,
  String currency = 'USD',
  int? baseAmount,
  String exchangeRate = '1',
  String category = '',
  String note = '',
  DateTime? createdAt,
}) => LedgerEntry(
  id: id,
  kind: kind,
  title: id,
  date: DateTime(2026, 11, 24),
  currency: currency,
  amount: amount,
  baseAmount: baseAmount ?? amount,
  paidBy: paidBy,
  beneficiaries: beneficiaries,
  splitMode: splitMode,
  exchangeRate: exchangeRate,
  category: category,
  note: note,
  createdAt: createdAt,
);
