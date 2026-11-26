import 'package:fixnum/fixnum.dart';

import 'ledger.dart';
import 'proto/ledger.pb.dart' as pb;

pb.Person encodeMember(Member member) =>
    pb.Person(id: member.id, name: member.name);

Member decodeMember(pb.Person member) => Member(member.id, member.name);

Iterable<pb.Allocation> _encodeAllocations(Map<String, int> values) =>
    values.entries.map(
      (entry) => pb.Allocation(personId: entry.key, value: Int64(entry.value)),
    );

Map<String, int> _decodeAllocations(Iterable<pb.Allocation> values) => {
  for (final allocation in values)
    allocation.personId: allocation.value.toInt(),
};

pb.Entry encodeEntry(LedgerEntry entry) => pb.Entry(
  id: entry.id,
  kind: entry.kind == EntryKind.payment
      ? pb.Entry_Kind.PAYMENT
      : pb.Entry_Kind.EXPENSE,
  title: entry.title,
  date: entry.date.toIso8601String(),
  currency: entry.currency,
  amount: Int64(entry.amount),
  baseAmount: Int64(entry.baseAmount),
  paidBy: _encodeAllocations(entry.paidBy),
  beneficiaries: _encodeAllocations(entry.beneficiaries),
  split: entry.splitMode == SplitMode.amounts
      ? pb.Entry_Split.AMOUNTS
      : pb.Entry_Split.SHARES,
  exchangeRate: entry.exchangeRate,
  category: entry.category,
  note: entry.note,
  createdAt: entry.createdAt?.toIso8601String(),
);

LedgerEntry decodeEntry(pb.Entry entry) => LedgerEntry(
  id: entry.id,
  kind: entry.kind == pb.Entry_Kind.PAYMENT
      ? EntryKind.payment
      : EntryKind.expense,
  title: entry.title,
  date: DateTime.parse(entry.date),
  currency: entry.currency,
  amount: entry.amount.toInt(),
  baseAmount: entry.baseAmount.toInt(),
  paidBy: _decodeAllocations(entry.paidBy),
  beneficiaries: _decodeAllocations(entry.beneficiaries),
  splitMode: entry.split == pb.Entry_Split.AMOUNTS
      ? SplitMode.amounts
      : SplitMode.shares,
  exchangeRate: entry.exchangeRate,
  category: entry.category,
  note: entry.note,
  createdAt: entry.hasCreatedAt() ? DateTime.parse(entry.createdAt) : null,
);

List<int> encodePhoto(String dataUrl) =>
    Uri.parse(dataUrl).data!.contentAsBytes();

String decodePhoto(List<int> bytes) =>
    Uri.dataFromBytes(bytes, mimeType: 'image/png').toString();

pb.Group encodeGroup(ExpenseGroup group) => pb.Group(
  name: group.name,
  currency: group.currency,
  members: group.members.map(encodeMember),
  entries: group.entries.map(encodeEntry),
  categories: group.categories,
  isExample: group.isExample,
  photoPng: group.photo == null ? null : encodePhoto(group.photo!),
);

ExpenseGroup decodeGroup(String id, pb.Group group) => ExpenseGroup(
  id: id,
  name: group.name,
  currency: group.currency,
  members: group.members.map(decodeMember),
  entries: group.entries.map(decodeEntry),
  categories: group.categories,
  isExample: group.isExample,
  photo: group.hasPhotoPng() ? decodePhoto(group.photoPng) : null,
);
