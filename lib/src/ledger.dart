import 'dart:math';

import 'package:intl/intl.dart';

enum EntryKind { expense, payment }

enum SplitMode { shares, amounts }

final class Member {
  const Member(this.id, this.name);

  factory Member.fromJson(Map<String, dynamic> json) =>
      Member(json['id'] as String, json['name'] as String);

  final String id;
  final String name;

  Map<String, String> toJson() => {'id': id, 'name': name};
}

final class LedgerEntry {
  LedgerEntry({
    required this.id,
    required this.kind,
    required this.title,
    required this.date,
    required this.currency,
    required this.amount,
    required this.baseAmount,
    required Map<String, int> paidBy,
    required Map<String, int> beneficiaries,
    this.splitMode = SplitMode.shares,
    this.exchangeRate = '1',
    this.category = '',
    this.note = '',
    this.createdAt,
  }) : paidBy = Map.unmodifiable(paidBy),
       beneficiaries = Map.unmodifiable(beneficiaries);

  factory LedgerEntry.fromJson(Map<String, dynamic> json) => LedgerEntry(
    id: json['id'] as String,
    kind: EntryKind.values.byName(json['kind'] as String),
    title: json['title'] as String,
    date: DateTime.parse(json['date'] as String),
    currency: json['currency'] as String,
    amount: json['amount'] as int,
    baseAmount: json['baseAmount'] as int,
    paidBy: Map<String, int>.from(json['paidBy'] as Map),
    beneficiaries: Map<String, int>.from(json['beneficiaries'] as Map),
    splitMode: SplitMode.values.byName(json['splitMode'] as String),
    exchangeRate: json['exchangeRate'] as String? ?? '1',
    category: json['category'] as String? ?? '',
    note: json['note'] as String? ?? '',
    createdAt: json['createdAt'] == null
        ? null
        : DateTime.parse(json['createdAt'] as String),
  );

  final String id;
  final EntryKind kind;
  final String title;
  final DateTime date;
  final String currency;
  final int amount;
  final int baseAmount;
  final String exchangeRate;
  final String category;
  final String note;
  final DateTime? createdAt;

  /// Contributions in the transaction currency's minor units.
  final Map<String, int> paidBy;

  /// Shares, or exact minor units if [splitMode] is [SplitMode.amounts].
  final Map<String, int> beneficiaries;
  final SplitMode splitMode;

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'title': title,
    'date': date.toIso8601String(),
    'currency': currency,
    'amount': amount,
    'baseAmount': baseAmount,
    'exchangeRate': exchangeRate,
    'category': category,
    'note': note,
    'createdAt': createdAt?.toIso8601String(),
    'paidBy': paidBy,
    'beneficiaries': beneficiaries,
    'splitMode': splitMode.name,
  };

  Map<String, int> get paidInGroupCurrency => allocate(baseAmount, paidBy);
  Map<String, int> get owedInGroupCurrency =>
      allocate(baseAmount, beneficiaries);
}

final class ExpenseGroup {
  ExpenseGroup({
    required this.id,
    required this.name,
    required this.currency,
    Iterable<Member> members = const [],
    Iterable<LedgerEntry> entries = const [],
    Iterable<String> categories = const [],
    this.isExample = false,
    this.photo,
  }) : members = List.unmodifiable(members),
       entries = List.unmodifiable(entries),
       categories = List.unmodifiable(categories);

  factory ExpenseGroup.fromJson(Map<String, dynamic> json) => ExpenseGroup(
    id: json['id'] as String,
    name: json['name'] as String,
    currency: json['currency'] as String,
    members: (json['members'] as List).cast<Map<String, dynamic>>().map(
      Member.fromJson,
    ),
    entries: (json['entries'] as List).cast<Map<String, dynamic>>().map(
      LedgerEntry.fromJson,
    ),
    categories: (json['categories'] as List? ?? []).cast<String>(),
    isExample: json['isExample'] as bool? ?? false,
    photo: json['photo'] as String?,
  );

  final String id;
  final String name;
  final String currency;
  final List<Member> members;
  final List<LedgerEntry> entries;
  final List<String> categories;
  final bool isExample;
  final String? photo;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'currency': currency,
    'members': members.map((person) => person.toJson()).toList(),
    'entries': entries.map((entry) => entry.toJson()).toList(),
    'categories': categories,
    'isExample': isExample,
    'photo': photo,
  };

  ExpenseGroup copyWith({
    String? name,
    String? currency,
    Iterable<Member>? members,
    Iterable<LedgerEntry>? entries,
    Iterable<String>? categories,
    String? photo,
    bool removePhoto = false,
  }) => ExpenseGroup(
    id: id,
    name: name ?? this.name,
    currency: currency ?? this.currency,
    members: members ?? this.members,
    entries: entries ?? this.entries,
    categories: categories ?? this.categories,
    isExample: isExample,
    photo: removePhoto ? null : photo ?? this.photo,
  );

  String nameOf(String id) =>
      members.where((member) => member.id == id).firstOrNull?.name ?? '';

  ExpenseGroup withEntry(LedgerEntry entry) {
    final updated = [...entries];
    final index = updated.indexWhere((current) => current.id == entry.id);
    if (index == -1) {
      updated.add(entry);
    } else {
      updated[index] = entry;
    }
    return copyWith(entries: updated);
  }

  ExpenseGroup withoutEntry(String id) =>
      copyWith(entries: entries.where((entry) => entry.id != id));

  bool usesMember(String id) => entries.any(
    (entry) =>
        entry.paidBy.containsKey(id) || entry.beneficiaries.containsKey(id),
  );
}

final _random = Random.secure();

String newId() => List.generate(
  16,
  (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
).join();

const _prefixedSymbols = {
  'AUD': r'A$',
  'CAD': r'CA$',
  'HKD': r'HK$',
  'MXN': r'MX$',
  'NZD': r'NZ$',
  'SGD': r'S$',
};

NumberFormat currencyFormat(String currency, {int? decimalDigits}) {
  final symbol = _prefixedSymbols[currency];
  if (symbol == null) {
    return NumberFormat.simpleCurrency(
      name: currency,
      locale: 'en_US',
      decimalDigits: decimalDigits,
    );
  }
  return NumberFormat.currency(
    name: currency,
    symbol: symbol,
    locale: 'en_US',
    decimalDigits: decimalDigits,
  );
}

int currencyDecimals(String currency) =>
    currencyFormat(currency).decimalDigits!;

String currencySymbol(String currency) =>
    currencyFormat(currency).currencySymbol;

String formatMoney(int amount, String currency) => currencyFormat(
  currency,
).format(amount / pow(10, currencyDecimals(currency)));

String amountInput(int amount, String currency) {
  final digits = currencyDecimals(currency);
  return (amount / pow(10, digits)).toStringAsFixed(digits);
}

int? parseAmount(String input, String currency) {
  final value = input.trim().replaceAll(',', '.');
  final match = RegExp(r'^(\d*)(?:\.(\d*))?$').firstMatch(value);
  if (match == null || value.isEmpty || value == '.') return null;
  final fractional = match[2] ?? '';
  final precision = currencyDecimals(currency);
  if (fractional.length > precision) return null;
  final digits = '${match[1]}${fractional.padRight(precision, '0')}';
  final amount = int.tryParse(digits);
  return amount != null && amount <= 999999999999 ? amount : null;
}

/// Multiply a source amount by a decimal exchange rate and round once.
int? convertAmount(int amount, String source, String target, String rate) {
  final match = RegExp(
    r'^(\d*)(?:\.(\d{1,12}))?$',
  ).firstMatch(rate.trim().replaceAll(',', '.'));
  if (match == null) return null;
  final fractional = match[2] ?? '';
  final multiplier = BigInt.tryParse('${match[1]}$fractional');
  if (multiplier == null || multiplier <= BigInt.zero) return null;
  final denominator = BigInt.from(
    10,
  ).pow(fractional.length + currencyDecimals(source));
  final numerator =
      BigInt.from(amount) *
      multiplier *
      BigInt.from(10).pow(currencyDecimals(target));
  final rounded = (numerator + (denominator >> 1)) ~/ denominator;
  return rounded <= BigInt.from(999999999999) ? rounded.toInt() : null;
}

/// Largest-remainder allocation preserves the original total down to a cent.
Map<String, int> allocate(int total, Map<String, int> shares) {
  final positive = shares.entries.where((share) => share.value > 0).toList();
  if (positive.isEmpty) return {};
  final denominator = positive.fold(
    BigInt.zero,
    (sum, share) => sum + BigInt.from(share.value),
  );
  final allocations = <String, int>{};
  final remainders = <({String id, BigInt value, int index})>[];
  var remaining = total.abs();
  for (final (index, share) in positive.indexed) {
    final possible = BigInt.from(total.abs()) * BigInt.from(share.value);
    final assigned = (possible ~/ denominator).toInt();
    allocations[share.key] = assigned;
    remainders.add((
      id: share.key,
      value: possible % denominator,
      index: index,
    ));
    remaining -= assigned;
  }
  remainders.sort((a, b) {
    final comparison = b.value.compareTo(a.value);
    return comparison == 0 ? a.index.compareTo(b.index) : comparison;
  });
  for (final share in remainders.take(remaining)) {
    allocations.update(share.id, (value) => value + 1);
  }
  return total < 0
      ? allocations.map((id, value) => MapEntry(id, -value))
      : allocations;
}

final class Settlement {
  const Settlement(this.from, this.to, this.amount);
  final String from;
  final String to;
  final int amount;
}

final class GroupTotals {
  GroupTotals(ExpenseGroup group)
    : _balances = {for (final member in group.members) member.id: 0},
      _spending = {for (final member in group.members) member.id: 0} {
    for (final entry in group.entries) {
      final isExpense = entry.kind == EntryKind.expense;
      if (isExpense) total += entry.baseAmount;
      final preciseTotal = entry.baseAmount * _scale;
      for (final paid in allocate(preciseTotal, entry.paidBy).entries) {
        _balances.update(paid.key, (current) => current + paid.value);
      }
      for (final owed in allocate(preciseTotal, entry.beneficiaries).entries) {
        _balances.update(owed.key, (current) => current - owed.value);
        if (isExpense) {
          _spending.update(owed.key, (current) => current + owed.value);
        }
      }
    }
  }

  static const _scale = 1000;
  int total = 0;
  final Map<String, int> _balances;
  final Map<String, int> _spending;

  Map<String, int> get balances => _balances.map(
    (key, value) => MapEntry(key, value.abs() < _scale ? 0 : _round(value)),
  );
  Map<String, int> get spending =>
      _spending.map((key, value) => MapEntry(key, _round(value)));

  int spendingFor(Iterable<String> memberIds) =>
      _round(memberIds.fold(0, (sum, id) => sum + (_spending[id] ?? 0)));

  static int _round(int value) => (value / _scale).round();

  List<Settlement> get settlements {
    final active = _balances.entries
        .where((balance) => balance.value != 0)
        .toList();
    final precise = _preciseSettlements(active);
    return [
      for (final payment in precise)
        if (payment.amount >= _scale)
          Settlement(payment.from, payment.to, _round(payment.amount)),
    ];
  }

  static List<Settlement> _preciseSettlements(
    List<MapEntry<String, int>> active,
  ) {
    final greedy = _settle(active);
    if (active.length > 13 ||
        greedy.length == active.where((entry) => entry.value < 0).length ||
        greedy.length == active.where((entry) => entry.value > 0).length) {
      return greedy;
    }

    // Every independent zero-sum subset saves one payment. Find a maximum
    // partition for small groups and use the same pairing inside each subset.
    final limit = 1 << active.length;
    final sums = List.filled(limit, 0);
    final best = List.filled(limit, 0);
    final subset = List.filled(limit, 0);
    for (var mask = 1; mask < limit; mask++) {
      final first = mask & -mask;
      sums[mask] = sums[mask ^ first] + active[first.bitLength - 1].value;
      if (sums[mask] != 0) continue;
      best[mask] = 1;
      subset[mask] = mask;
      for (var part = (mask - 1) & mask; part > 0; part = (part - 1) & mask) {
        if (part & first == 0 || sums[part] != 0) continue;
        final candidate = 1 + best[mask ^ part];
        if (candidate <= best[mask]) continue;
        best[mask] = candidate;
        subset[mask] = part;
      }
    }
    if (active.length - best.last >= greedy.length) return greedy;
    final result = <Settlement>[];
    for (var mask = limit - 1; mask != 0; mask ^= subset[mask]) {
      result.addAll(
        _settle([
          for (final (index, entry) in active.indexed)
            if (subset[mask] & (1 << index) != 0) entry,
        ]),
      );
    }
    return result;
  }
}

List<Settlement> _settle(List<MapEntry<String, int>> balances) {
  final remaining = Map.fromEntries(balances);
  final result = <Settlement>[];
  while (remaining.isNotEmpty) {
    final debtor = remaining.entries.reduce(
      (a, b) => a.value <= b.value ? a : b,
    );
    final creditor = remaining.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    );
    if (debtor.value >= 0 || creditor.value <= 0) break;
    final amount = min(-debtor.value, creditor.value);
    result.add(Settlement(debtor.key, creditor.key, amount));
    remaining[debtor.key] = debtor.value + amount;
    remaining[creditor.key] = creditor.value - amount;
    remaining.removeWhere((_, amount) => amount == 0);
  }
  return result;
}
