import 'dart:ui';

import 'package:fixnum/fixnum.dart';

import 'ledger.dart';
import 'proto/ledger.pb.dart' as pb;
import 'receipt_model.dart';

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
  receipt: entry.receipt == null ? null : encodeReceipt(entry.receipt!),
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
  receipt: entry.hasReceipt() ? decodeReceipt(entry.receipt) : null,
);

pb.ReceiptAttachment encodeReceipt(ReceiptRecord receipt) =>
    pb.ReceiptAttachment(
      imageId: receipt.imageId,
      splitMode: receipt.splitMode == ReceiptSplitMode.even
          ? pb.ReceiptAttachment_Mode.EVEN
          : pb.ReceiptAttachment_Mode.ITEMIZED,
      highlights: receipt.highlights.map(_encodeHighlight),
      manualTotal: receipt.manualTotal,
      manualTip: receipt.manualTip,
      evenMemberIds: receipt.evenMemberIds,
    );

ReceiptRecord decodeReceipt(pb.ReceiptAttachment receipt) => ReceiptRecord(
  imageId: receipt.hasImageId() && receipt.imageId.isNotEmpty
      ? receipt.imageId
      : null,
  splitMode: receipt.splitMode == pb.ReceiptAttachment_Mode.EVEN
      ? ReceiptSplitMode.even
      : ReceiptSplitMode.itemized,
  highlights: receipt.highlights.map(_decodeHighlight),
  manualTotal: receipt.hasManualTotal() ? receipt.manualTotal : null,
  manualTip: receipt.hasManualTip() ? receipt.manualTip : null,
  evenMemberIds: receipt.evenMemberIds,
);

pb.ReceiptHighlight _encodeHighlight(ReceiptHighlight h) => pb.ReceiptHighlight(
  id: h.id,
  role: switch (h.role) {
    HighlightRole.item => pb.ReceiptHighlight_Role.ITEM,
    HighlightRole.subtotal => pb.ReceiptHighlight_Role.SUBTOTAL,
    HighlightRole.tip => pb.ReceiptHighlight_Role.TIP,
    HighlightRole.total => pb.ReceiptHighlight_Role.TOTAL,
  },
  strokes: [
    for (final s in h.strokes)
      pb.ReceiptStroke(
        colorArgb: s.color.toARGB32(),
        points: [for (final p in s.points) pb.ReceiptPoint(x: p.x, y: p.y)],
        widthRatio: s.widthRatio,
      ),
  ],
  box: pb.ReceiptBox(
    x: h.box.x,
    y: h.box.y,
    width: h.box.width,
    height: h.box.height,
  ),
  amount: h.amount,
  ocrStatus: switch (h.ocrStatus) {
    HighlightOcrStatus.done ||
    HighlightOcrStatus.pending => pb.ReceiptHighlight_OcrStatus.DONE,
    HighlightOcrStatus.manual => pb.ReceiptHighlight_OcrStatus.MANUAL,
    HighlightOcrStatus.failed => pb.ReceiptHighlight_OcrStatus.FAILED,
  },
  ocrRawText: h.ocrRawText,
  label: h.label,
  assignees: h.assignees,
  splitMode: switch (h.splitMode) {
    ItemSplitMode.equal => pb.ReceiptHighlight_ItemSplit.EQUAL,
    ItemSplitMode.ratio => pb.ReceiptHighlight_ItemSplit.RATIO,
    ItemSplitMode.exact => pb.ReceiptHighlight_ItemSplit.EXACT,
  },
  shares: [
    for (final entry in h.shares.entries)
      pb.ReceiptShare(personId: entry.key, value: entry.value),
  ],
);

ReceiptHighlight _decodeHighlight(pb.ReceiptHighlight h) => ReceiptHighlight(
  id: h.id,
  role: switch (h.role) {
    pb.ReceiptHighlight_Role.SUBTOTAL => HighlightRole.subtotal,
    pb.ReceiptHighlight_Role.TIP => HighlightRole.tip,
    pb.ReceiptHighlight_Role.TOTAL => HighlightRole.total,
    _ => HighlightRole.item,
  },
  strokes: [
    for (final s in h.strokes)
      HighlightStroke(
        color: Color(s.colorArgb),
        points: [for (final p in s.points) NormalizedPoint(p.x, p.y)],
        widthRatio: s.widthRatio,
      ),
  ],
  box: NormalizedBox(
    x: h.box.x,
    y: h.box.y,
    width: h.box.width,
    height: h.box.height,
  ),
  amount: h.hasAmount() ? h.amount : null,
  ocrStatus: switch (h.ocrStatus) {
    pb.ReceiptHighlight_OcrStatus.MANUAL => HighlightOcrStatus.manual,
    pb.ReceiptHighlight_OcrStatus.FAILED => HighlightOcrStatus.failed,
    _ => HighlightOcrStatus.done,
  },
  ocrRawText: h.hasOcrRawText() && h.ocrRawText.isNotEmpty
      ? h.ocrRawText
      : null,
  label: h.hasLabel() && h.label.isNotEmpty ? h.label : null,
  assignees: h.assignees,
  splitMode: switch (h.splitMode) {
    pb.ReceiptHighlight_ItemSplit.RATIO => ItemSplitMode.ratio,
    pb.ReceiptHighlight_ItemSplit.EXACT => ItemSplitMode.exact,
    _ => ItemSplitMode.equal,
  },
  shares: {for (final s in h.shares) s.personId: s.value},
);

pb.ReceiptImage encodeReceiptImage(String id, String dataUrl) {
  final data = Uri.parse(dataUrl).data!;
  return pb.ReceiptImage(
    id: id,
    imageData: data.contentAsBytes(),
    mimeType: data.mimeType.isEmpty ? 'image/jpeg' : data.mimeType,
  );
}

MapEntry<String, String> decodeReceiptImage(pb.ReceiptImage image) {
  final mime = image.hasMimeType() && image.mimeType.isNotEmpty
      ? image.mimeType
      : 'image/jpeg';
  return MapEntry(
    image.id,
    Uri.dataFromBytes(image.imageData, mimeType: mime).toString(),
  );
}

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
  receiptImages: [
    for (final img in group.receiptImages.entries)
      encodeReceiptImage(img.key, img.value),
  ],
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
  receiptImages: Map.fromEntries(group.receiptImages.map(decodeReceiptImage)),
);
