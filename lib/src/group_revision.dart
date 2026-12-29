import 'package:flutter/foundation.dart';

import 'ledger.dart';
import 'ledger_codec.dart';
import 'proto/ledger.pb.dart' as pb;

final class GroupRevision {
  GroupRevision(this.sequence, pb.Revision data) : data = data..freeze();

  final int sequence;
  final pb.Revision data;

  String get title => data.title;
  DateTime? get recordedAt =>
      data.hasRecordedAt() ? DateTime.parse(data.recordedAt) : null;
  List<String> get details => data.details;
  bool get includesPayments => data.payments;

  void applyTo(GroupProjection state) {
    if (data.hasPatch()) state.apply(data.patch);
    if (data.hasArchived()) state.archived = data.archived;
  }

  GroupProjection startGroup(String id) =>
      GroupProjection(decodeGroup(id, data.start))..archived = data.archived;
}

/// Replays changes into cached immutable snapshots for the UI.
final class GroupProjection {
  GroupProjection(this.group);

  ExpenseGroup group;
  bool archived = false;

  void apply(pb.GroupPatch patch) {
    group = group.copyWith(
      name: patch.hasName() ? patch.name : null,
      currency: patch.hasCurrency() ? patch.currency : null,
      photo: patch.hasPhotoPng() ? decodePhoto(patch.photoPng) : null,
      removePhoto: patch.removePhoto,
      categories: patch.hasCategories() ? patch.categories.values : null,
      members: patch.hasMembers()
          ? _applyItems(
              group.members,
              (member) => member.id,
              patch.members.upsert.map(decodeMember),
              patch.members.remove,
              patch.members.hasOrder() ? patch.members.order.values : null,
            )
          : null,
      entries: patch.hasEntries()
          ? _applyItems(
              group.entries,
              (entry) => entry.id,
              patch.entries.upsert.map(decodeEntry),
              patch.entries.remove,
              patch.entries.hasOrder() ? patch.entries.order.values : null,
            )
          : null,
      receiptImages: patch.hasReceiptImages()
          ? _applyReceiptImages(group.receiptImages, patch.receiptImages)
          : null,
    );
  }
}

Map<String, String> _applyReceiptImages(
  Map<String, String> current,
  pb.ReceiptImageChanges changes,
) {
  final updated = Map<String, String>.of(current);
  for (final id in changes.remove) {
    updated.remove(id);
  }
  for (final image in changes.upsert) {
    final decoded = decodeReceiptImage(image);
    updated[decoded.key] = decoded.value;
  }
  return updated;
}

Iterable<T> _applyItems<T>(
  List<T> current,
  String Function(T) idOf,
  Iterable<T> upsert,
  List<String> remove,
  List<String>? order,
) {
  final items = {for (final item in current) idOf(item): item};
  for (final id in remove) {
    items.remove(id);
  }
  for (final item in upsert) {
    items[idOf(item)] = item;
  }
  if (order == null) return items.values;
  final ids = order.toSet();
  if (ids.length != order.length ||
      ids.length != items.length ||
      !ids.every(items.containsKey)) {
    throw const FormatException('Invalid group item order');
  }
  return order.map((id) => items[id]!);
}

({List<P> upsert, List<String> remove, pb.StringList? order}) _diffItems<T, P>(
  List<T> before,
  List<T> after,
  String Function(T) idOf,
  P Function(T) encode,
) {
  final previous = {for (final item in before) idOf(item): item};
  final next = {for (final item in after) idOf(item): item};
  final upsert = <P>[];
  for (final item in next.entries) {
    final old = previous[item.key];
    if (identical(old, item.value)) continue;
    final data = encode(item.value);
    if (old == null || encode(old) != data) upsert.add(data);
  }
  final remove = previous.keys.where((id) => !next.containsKey(id)).toList();
  final usualOrder = [
    ...previous.keys.where(next.containsKey),
    ...next.keys.where((id) => !previous.containsKey(id)),
  ];
  final order = next.keys.toList();
  return (
    upsert: upsert,
    remove: remove,
    order: listEquals(usualOrder, order) ? null : pb.StringList(values: order),
  );
}

pb.GroupPatch groupPatch(ExpenseGroup before, ExpenseGroup after) {
  final members = _diffItems(
    before.members,
    after.members,
    (m) => m.id,
    encodeMember,
  );
  final entries = _diffItems(
    before.entries,
    after.entries,
    (e) => e.id,
    encodeEntry,
  );
  final receiptImagesUpsert = <pb.ReceiptImage>[];
  for (final item in after.receiptImages.entries) {
    if (before.receiptImages[item.key] != item.value) {
      receiptImagesUpsert.add(encodeReceiptImage(item.key, item.value));
    }
  }
  final receiptImagesRemove = before.receiptImages.keys
      .where((id) => !after.receiptImages.containsKey(id))
      .toList();
  return pb.GroupPatch(
    name: before.name != after.name ? after.name : null,
    currency: before.currency != after.currency ? after.currency : null,
    photoPng: before.photo != after.photo && after.photo != null
        ? encodePhoto(after.photo!)
        : null,
    removePhoto: before.photo != null && after.photo == null ? true : null,
    categories: listEquals(before.categories, after.categories)
        ? null
        : pb.StringList(values: after.categories),
    members:
        members.upsert.isEmpty &&
            members.remove.isEmpty &&
            members.order == null
        ? null
        : pb.MemberChanges(
            upsert: members.upsert,
            remove: members.remove,
            order: members.order,
          ),
    entries:
        entries.upsert.isEmpty &&
            entries.remove.isEmpty &&
            entries.order == null
        ? null
        : pb.EntryChanges(
            upsert: entries.upsert,
            remove: entries.remove,
            order: entries.order,
          ),
    receiptImages:
        receiptImagesUpsert.isEmpty && receiptImagesRemove.isEmpty
        ? null
        : pb.ReceiptImageChanges(
            upsert: receiptImagesUpsert,
            remove: receiptImagesRemove,
          ),
  );
}

({String title, List<String> details, bool payments}) describeGroupPatch(
  ExpenseGroup before,
  ExpenseGroup after,
  pb.GroupPatch patch,
) {
  final entryIds = {
    ...patch.entries.remove,
    ...patch.entries.upsert.map((entry) => entry.id),
  };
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
  if (patch.hasCurrency()) {
    title = 'Group currency changed';
    details = ['${before.currency} → ${after.currency}'];
  } else if (patch.hasName()) {
    title = 'Group renamed';
    details = ['${before.name} → ${after.name}'];
  } else if (patch.hasPhotoPng() || patch.removePhoto) {
    title = after.photo == null ? 'Group photo removed' : 'Group photo saved';
    details = [];
  } else if (patch.hasMembers()) {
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
  } else if (patch.hasCategories()) {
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
