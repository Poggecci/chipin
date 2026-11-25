import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'ledger.dart';

typedef RecordData = Map<String, dynamic>;

/// One group action in the journal. Edits carry only the changed fields and
/// entries. A restore uses the same patch format and records its source.
final class GroupRevision {
  GroupRevision(this.sequence, this._data);

  final int sequence;
  final RecordData _data;

  String get title => _data['title'] as String;
  DateTime? get recordedAt => switch (_data['recordedAt']) {
    final String value => DateTime.parse(value),
    _ => null,
  };
  List<String> get details => (_data['details'] as List? ?? []).cast<String>();
  bool get includesPayments => _data['payments'] == true;
  bool get isImport => _data['imported'] == true;

  void applyTo(GroupProjection state) {
    if (_data['patch'] case final RecordData patch) state.apply(patch);
    if (_data['archived'] case final bool archived) state.archived = archived;
  }

  GroupProjection startGroup() =>
      GroupProjection(ExpenseGroup.fromJson(_data['group'] as RecordData));
}

/// Mutable replay state. The UI reads a cached immutable group snapshot.
final class GroupProjection {
  GroupProjection(ExpenseGroup group)
    : _id = group.id,
      _name = group.name,
      _currency = group.currency,
      _isExample = group.isExample,
      _photo = group.photo,
      _categories = group.categories,
      _members = {for (final member in group.members) member.id: member},
      _entries = {for (final entry in group.entries) entry.id: entry},
      _snapshot = group;

  final String _id;
  String _name;
  String _currency;
  final bool _isExample;
  String? _photo;
  List<String> _categories;
  Map<String, Member> _members;
  Map<String, LedgerEntry> _entries;
  ExpenseGroup? _snapshot;
  bool archived = false;

  ExpenseGroup get group => _snapshot ??= ExpenseGroup(
    id: _id,
    name: _name,
    currency: _currency,
    isExample: _isExample,
    photo: _photo,
    categories: _categories,
    members: _members.values,
    entries: _entries.values,
  );

  void apply(RecordData patch) {
    _snapshot = null;
    _name = patch['name'] as String? ?? _name;
    _currency = patch['currency'] as String? ?? _currency;
    if (patch.containsKey('photo')) _photo = patch['photo'] as String?;
    if (patch['categories'] case final List categories) {
      _categories = categories.cast<String>();
    }
    if (patch['members'] case final RecordData members) {
      _members = _applyItems(_members, members, Member.fromJson);
    }
    if (patch['entries'] case final RecordData entries) {
      _entries = _applyItems(_entries, entries, LedgerEntry.fromJson);
    }
  }
}

Map<String, T> _applyItems<T extends Object>(
  Map<String, T> current,
  RecordData patch,
  T Function(RecordData) decode,
) {
  final updates = (patch['items'] as Map).cast<String, RecordData?>();
  for (final entry in updates.entries) {
    final value = entry.value;
    if (value == null) {
      current.remove(entry.key);
    } else {
      current[entry.key] = decode(value);
    }
  }
  final order = patch['order'] as List?;
  return order == null
      ? current
      : {for (final id in order.cast<String>()) id: current[id]!};
}

RecordData _diffItems<T>(
  List<T> before,
  List<T> after,
  String Function(T) idOf,
  Map<String, Object?> Function(T) encode,
) {
  if (listEquals(before, after)) return {};
  final previous = {for (final item in before) idOf(item): item};
  final next = {for (final item in after) idOf(item): item};
  final updates = <String, Object?>{};
  for (final item in next.entries) {
    final old = previous[item.key];
    if (identical(old, item.value)) continue;
    final data = encode(item.value);
    // Map iteration order is significant for rounding the entry splits.
    if (old == null || jsonEncode(encode(old)) != jsonEncode(data)) {
      updates[item.key] = data;
    }
  }
  for (final id in previous.keys) {
    if (!next.containsKey(id)) updates[id] = null;
  }
  final usualOrder = [
    ...previous.keys.where(next.containsKey),
    ...next.keys.where((id) => !previous.containsKey(id)),
  ];
  final order = next.keys.toList();
  final reordered = !listEquals(usualOrder, order);
  if (updates.isEmpty && !reordered) return {};
  return {'items': updates, if (reordered) 'order': order};
}

RecordData groupPatch(ExpenseGroup before, ExpenseGroup after) {
  final members = _diffItems(
    before.members,
    after.members,
    (m) => m.id,
    (m) => m.toJson(),
  );
  final entries = _diffItems(
    before.entries,
    after.entries,
    (e) => e.id,
    (e) => e.toJson(),
  );
  return {
    if (before.name != after.name) 'name': after.name,
    if (before.currency != after.currency) 'currency': after.currency,
    if (before.photo != after.photo) 'photo': after.photo,
    if (!listEquals(before.categories, after.categories))
      'categories': after.categories,
    if (members.isNotEmpty) 'members': members,
    if (entries.isNotEmpty) 'entries': entries,
  };
}

({String title, List<String> details, bool payments}) describeGroupPatch(
  ExpenseGroup before,
  ExpenseGroup after,
  RecordData patch,
) {
  final entryChanges = (patch['entries'] as RecordData?)?['items'] as Map?;
  final entryIds = entryChanges?.keys.toSet() ?? const {};
  final oldEntries = {
    for (final entry in before.entries)
      if (entryIds.contains(entry.id)) entry.id: entry,
  };
  final newEntries = {
    for (final entry in after.entries)
      if (entryIds.contains(entry.id)) entry.id: entry,
  };
  final payments = [
    ...oldEntries.values,
    ...newEntries.values,
  ].any((entry) => entry.kind == EntryKind.payment);
  String title;
  List<String> details;
  if (patch.containsKey('currency')) {
    title = 'Group currency changed';
    details = ['${before.currency} → ${after.currency}'];
  } else if (patch.containsKey('name')) {
    title = 'Group renamed';
    details = ['${before.name} → ${after.name}'];
  } else if (patch.containsKey('photo')) {
    title = after.photo == null ? 'Group photo removed' : 'Group photo saved';
    details = [];
  } else if (patch.containsKey('members')) {
    final old = {for (final member in before.members) member.id: member.name};
    final next = {for (final member in after.members) member.id: member.name};
    final added = next.keys.where((id) => !old.containsKey(id)).toList();
    final removed = old.keys.where((id) => !next.containsKey(id)).toList();
    if (added.isNotEmpty) {
      title = added.length == 1 ? 'Person added' : 'People added';
      details = [for (final id in added) next[id]!];
    } else if (removed.isNotEmpty) {
      title = 'Person removed';
      details = [for (final id in removed) old[id]!];
    } else {
      title = 'People updated';
      details = [
        for (final id in old.keys)
          if (old[id] != next[id]) '${old[id]} → ${next[id]}',
      ];
    }
  } else if (patch.containsKey('categories')) {
    final added = after.categories.where(
      (name) => !before.categories.contains(name),
    );
    final removed = before.categories.where(
      (name) => !after.categories.contains(name),
    );
    title = added.isNotEmpty ? 'Category added' : 'Category removed';
    details = [...added, ...removed];
  } else if (entryIds.length == 1) {
    final old = oldEntries.values.firstOrNull;
    final next = newEntries.values.firstOrNull;
    final kind = payments ? 'Payment' : 'Expense';
    title =
        '$kind ${old == null
            ? 'added'
            : next == null
            ? 'deleted'
            : 'edited'}';
    details = [
      if (old != null) _entryLabel(before, old),
      if (next != null) _entryLabel(after, next),
    ];
    if (old != null && next != null && details[0] != details[1]) {
      details = ['${details[0]} → ${details[1]}'];
    } else {
      details = [details.first];
    }
  } else {
    title = payments && oldEntries.isEmpty
        ? '${newEntries.length} payments added'
        : 'Entries updated';
    details = [
      for (final entry in newEntries.values) _entryLabel(after, entry),
    ];
  }
  return (title: title, details: details, payments: payments);
}

String _entryLabel(ExpenseGroup group, LedgerEntry entry) {
  final amount = formatMoney(entry.amount, entry.currency);
  if (entry.kind == EntryKind.expense) {
    return entry.title.isEmpty ? amount : '${entry.title} · $amount';
  }
  final from = entry.paidBy.keys.map(group.nameOf).join(', ');
  final to = entry.beneficiaries.keys.map(group.nameOf).join(', ');
  return '$from → $to · $amount';
}
