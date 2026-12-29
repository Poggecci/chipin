import 'dart:math';
import 'dart:ui';

import 'ledger.dart';

enum HighlightRole { item, subtotal, tip, total }

enum ItemSplitMode { equal, ratio, exact }

enum HighlightOcrStatus { pending, done, failed, manual }

enum ReceiptSplitMode { itemized, even }

const receiptPersonPalette = <Color>[
  Color(0xFFFACC15), // Amber / Yellow
  Color(0xFF38BDF8), // Sky Blue
  Color(0xFF4ADE80), // Emerald Green
  Color(0xFFF472B6), // Pink
  Color(0xFFC084FC), // Purple
  Color(0xFFFB923C), // Orange
  Color(0xFF2DD4BF), // Teal
  Color(0xFFF87171), // Coral Red
];

const receiptTotalColor = Color(0xFFF43F5E);
const receiptTipColor = Color(0xFFA855F7);
const receiptSubtotalColor = Color(0xFF94A3B8);

Color receiptMemberColor(int index) =>
    receiptPersonPalette[index % receiptPersonPalette.length];

final class NormalizedPoint {
  const NormalizedPoint(this.x, this.y);

  final double x;
  final double y;
}

final class NormalizedBox {
  const NormalizedBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  final double x;
  final double y;
  final double width;
  final double height;

  double get right => x + width;
  double get bottom => y + height;
  double get centerX => x + width / 2;
  double get centerY => y + height / 2;
  double get area => width * height;

  bool contains(NormalizedPoint pt) =>
      pt.x >= x && pt.x <= right && pt.y >= y && pt.y <= bottom;
}

final class HighlightStroke {
  const HighlightStroke({
    required this.color,
    required this.points,
    required this.widthRatio,
  });

  final Color color;
  final List<NormalizedPoint> points;
  final double widthRatio;

  HighlightStroke copyWith({
    Color? color,
    List<NormalizedPoint>? points,
    double? widthRatio,
  }) => HighlightStroke(
    color: color ?? this.color,
    points: points ?? this.points,
    widthRatio: widthRatio ?? this.widthRatio,
  );
}

final class DetectedPrice {
  const DetectedPrice({
    required this.id,
    required this.amount,
    required this.rawText,
    required this.confidence,
    required this.box,
    this.label,
  });

  final String id;
  final double amount;
  final String rawText;
  final double confidence;
  final NormalizedBox box;
  final String? label;

  factory DetectedPrice.fromJson(Map<String, dynamic> json) {
    final boxJson = json['box'] as Map<String, dynamic>;
    return DetectedPrice(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      rawText: json['rawText'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      box: NormalizedBox(
        x: (boxJson['x'] as num).toDouble(),
        y: (boxJson['y'] as num).toDouble(),
        width: (boxJson['width'] as num).toDouble(),
        height: (boxJson['height'] as num).toDouble(),
      ),
      label: json['label'] as String?,
    );
  }
}

final class ReceiptHighlight {
  ReceiptHighlight({
    required this.id,
    required this.role,
    required List<HighlightStroke> strokes,
    required this.box,
    this.amount,
    required this.ocrStatus,
    this.ocrRawText,
    this.label,
    required List<String> assignees,
    this.splitMode = ItemSplitMode.equal,
    Map<String, double> shares = const {},
  }) : strokes = List.unmodifiable(strokes),
       assignees = List.unmodifiable(assignees),
       shares = Map.unmodifiable(shares);

  final String id;
  final HighlightRole role;
  final List<HighlightStroke> strokes;
  final NormalizedBox box;
  final double? amount;
  final HighlightOcrStatus ocrStatus;
  final String? ocrRawText;
  final String? label;
  final List<String> assignees;
  final ItemSplitMode splitMode;
  final Map<String, double> shares;

  ReceiptHighlight copyWith({
    HighlightRole? role,
    List<HighlightStroke>? strokes,
    NormalizedBox? box,
    double? amount,
    bool clearAmount = false,
    HighlightOcrStatus? ocrStatus,
    String? ocrRawText,
    String? label,
    List<String>? assignees,
    ItemSplitMode? splitMode,
    Map<String, double>? shares,
  }) => ReceiptHighlight(
    id: id,
    role: role ?? this.role,
    strokes: strokes ?? this.strokes,
    box: box ?? this.box,
    amount: clearAmount ? null : amount ?? this.amount,
    ocrStatus: ocrStatus ?? this.ocrStatus,
    ocrRawText: ocrRawText ?? this.ocrRawText,
    label: label ?? this.label,
    assignees: assignees ?? this.assignees,
    splitMode: splitMode ?? this.splitMode,
    shares: shares ?? this.shares,
  );
}

sealed class ReceiptTool {
  const ReceiptTool();
}

final class PersonTool extends ReceiptTool {
  const PersonTool(this.memberId);
  final String memberId;

  @override
  bool operator ==(Object other) =>
      other is PersonTool && other.memberId == memberId;

  @override
  int get hashCode => memberId.hashCode;
}

final class TotalTool extends ReceiptTool {
  const TotalTool();
}

final class TipTool extends ReceiptTool {
  const TipTool();
}

final class SubtotalTool extends ReceiptTool {
  const SubtotalTool();
}

final class PanTool extends ReceiptTool {
  const PanTool();
}

final class EraseTool extends ReceiptTool {
  const EraseTool();
}

final class PersonBreakdown {
  const PersonBreakdown({
    required this.member,
    required this.color,
    required this.itemsSubtotal,
    required this.multiplierExtra,
    required this.finalTotal,
    required this.itemCount,
  });

  final Member member;
  final Color color;
  final double itemsSubtotal;
  final double multiplierExtra;
  final double finalTotal;
  final int itemCount;
}

final class ReceiptSummary {
  const ReceiptSummary({
    required this.itemsSum,
    required this.highlightedSubtotal,
    required this.subtotalDiff,
    required this.billTotal,
    required this.tipAmount,
    required this.effectiveTotal,
    required this.multiplier,
    required this.extraPercent,
    required this.perPerson,
    required this.unassignedItemsSum,
  });

  final double itemsSum;
  final double? highlightedSubtotal;
  final double? subtotalDiff;
  final double? billTotal;
  final double tipAmount;
  final double effectiveTotal;
  final double multiplier;
  final double extraPercent;
  final List<PersonBreakdown> perPerson;
  final double unassignedItemsSum;
}

/// Persistent audit record of a receipt's highlights, OCR provenance, and split settings.
final class ReceiptRecord {
  ReceiptRecord({
    this.imageId,
    this.splitMode = ReceiptSplitMode.itemized,
    Iterable<ReceiptHighlight> highlights = const [],
    this.manualTotal,
    this.manualTip,
    Iterable<String> evenMemberIds = const [],
  }) : highlights = List.unmodifiable(highlights),
       evenMemberIds = Set.unmodifiable(evenMemberIds);

  final String? imageId;
  final ReceiptSplitMode splitMode;
  final List<ReceiptHighlight> highlights;
  final double? manualTotal;
  final double? manualTip;
  final Set<String> evenMemberIds;

  int get itemCount =>
      highlights.where((h) => h.role == HighlightRole.item).length;
}

final class ReceiptSplitResult {
  const ReceiptSplitResult({
    required this.title,
    required this.currency,
    required this.amount,
    required this.paidByMemberId,
    required this.beneficiaries,
    required this.members,
    required this.note,
    required this.receipt,
    this.imageDataUrl,
  });

  final String title;
  final String currency;

  /// Total in minor units for [currency].
  final int amount;
  final String paidByMemberId;

  /// Exact minor units per member (for [SplitMode.amounts]).
  final Map<String, int> beneficiaries;

  /// Full list of members (including any added or renamed during scanning).
  final List<Member> members;
  final String note;

  /// Structured annotations and OCR metadata to persist on the [LedgerEntry].
  final ReceiptRecord receipt;

  /// Compressed receipt photo data URL if a new or updated photo was attached.
  final String? imageDataUrl;
}

/// Computes how much of a single item highlight each member owes (before multiplier).
Map<String, double> getHighlightMemberAmounts(ReceiptHighlight h) {
  final result = <String, double>{};
  if (h.role != HighlightRole.item || h.amount == null || h.assignees.isEmpty) {
    return result;
  }

  final amount = h.amount!;
  final assignees = h.assignees;

  if (h.splitMode == ItemSplitMode.equal || assignees.length == 1) {
    final share = amount / assignees.length;
    for (final pid in assignees) {
      result[pid] = share;
    }
    return result;
  }

  if (h.splitMode == ItemSplitMode.ratio) {
    final totalWeight = assignees.fold<double>(
      0,
      (acc, pid) => acc + max(0, h.shares[pid] ?? 1),
    );
    if (totalWeight <= 0) {
      final share = amount / assignees.length;
      for (final pid in assignees) {
        result[pid] = share;
      }
      return result;
    }
    for (final pid in assignees) {
      final w = max(0.0, h.shares[pid] ?? 1);
      result[pid] = (amount * w) / totalWeight;
    }
    return result;
  }

  // Exact mode
  for (final pid in assignees) {
    result[pid] = max(0.0, h.shares[pid] ?? 0);
  }
  return result;
}

/// Computes the complete receipt split summary, matching BillSplitter's multiplier math.
ReceiptSummary computeReceiptSummary({
  required List<ReceiptHighlight> highlights,
  required List<Member> members,
  double? manualBillTotal,
  double? manualTip,
  ReceiptSplitMode splitMode = ReceiptSplitMode.itemized,
  Set<String>? evenSplitMemberIds,
}) {
  final itemHighlights = highlights
      .where((h) => h.role == HighlightRole.item && h.amount != null)
      .toList();
  final subtotalHighlights = highlights
      .where((h) => h.role == HighlightRole.subtotal && h.amount != null)
      .toList();
  final tipHighlights = highlights
      .where((h) => h.role == HighlightRole.tip && h.amount != null)
      .toList();
  final totalHighlights = highlights
      .where((h) => h.role == HighlightRole.total && h.amount != null)
      .toList();

  final itemsSum = itemHighlights.fold<double>(
    0,
    (sum, h) => sum + (h.amount ?? 0),
  );
  final highlightedSubtotal = subtotalHighlights.isNotEmpty
      ? subtotalHighlights.last.amount
      : null;
  final subtotalDiff = highlightedSubtotal != null
      ? itemsSum - highlightedSubtotal
      : null;

  final detectedTip = tipHighlights.isNotEmpty
      ? (tipHighlights.last.amount ?? 0)
      : 0.0;
  final tipAmount = manualTip ?? detectedTip;

  final detectedTotal = totalHighlights.isNotEmpty
      ? totalHighlights.last.amount
      : null;
  final billTotal = manualBillTotal ?? detectedTotal;

  final baseTotal = billTotal ?? itemsSum;
  final effectiveTotal = baseTotal + tipAmount;

  if (splitMode == ReceiptSplitMode.even) {
    final selected =
        (evenSplitMemberIds != null && evenSplitMemberIds.isNotEmpty)
        ? evenSplitMemberIds
        : members.map((m) => m.id).toSet();
    final included = members.where((m) => selected.contains(m.id)).toList();
    final divisor = included.length;
    final perBase = divisor > 0 ? baseTotal / divisor : 0.0;
    final perFinal = divisor > 0 ? effectiveTotal / divisor : 0.0;
    final multiplier = baseTotal > 0 ? effectiveTotal / baseTotal : 1.0;

    final perPerson = [
      for (final (index, member) in members.indexed)
        PersonBreakdown(
          member: member,
          color: receiptMemberColor(index),
          itemsSubtotal: selected.contains(member.id) ? perBase : 0,
          multiplierExtra: selected.contains(member.id)
              ? perFinal - perBase
              : 0,
          finalTotal: selected.contains(member.id) ? perFinal : 0,
          itemCount: selected.contains(member.id) && effectiveTotal > 0 ? 1 : 0,
        ),
    ];

    return ReceiptSummary(
      itemsSum: baseTotal,
      highlightedSubtotal: highlightedSubtotal,
      subtotalDiff: null,
      billTotal: billTotal,
      tipAmount: tipAmount,
      effectiveTotal: effectiveTotal,
      multiplier: multiplier,
      extraPercent: (multiplier - 1) * 100,
      perPerson: perPerson,
      unassignedItemsSum: 0,
    );
  }

  final multiplier = itemsSum > 0 && effectiveTotal > 0
      ? effectiveTotal / itemsSum
      : 1.0;
  final extraPercent = (multiplier - 1) * 100;

  final subtotalByMember = {for (final m in members) m.id: 0.0};
  final countByMember = {for (final m in members) m.id: 0};

  var unassignedItemsSum = 0.0;
  for (final h in itemHighlights) {
    if (h.assignees.isEmpty) {
      unassignedItemsSum += h.amount ?? 0;
      continue;
    }
    final split = getHighlightMemberAmounts(h);
    for (final entry in split.entries) {
      if (subtotalByMember.containsKey(entry.key)) {
        subtotalByMember[entry.key] = subtotalByMember[entry.key]! + entry.value;
        if (entry.value > 0) {
          countByMember[entry.key] = countByMember[entry.key]! + 1;
        }
      }
    }
  }

  final perPerson = [
    for (final (index, member) in members.indexed)
      () {
        final sub = subtotalByMember[member.id] ?? 0;
        final finalTotal = sub * multiplier;
        return PersonBreakdown(
          member: member,
          color: receiptMemberColor(index),
          itemsSubtotal: sub,
          multiplierExtra: finalTotal - sub,
          finalTotal: finalTotal,
          itemCount: countByMember[member.id] ?? 0,
        );
      }(),
  ];

  return ReceiptSummary(
    itemsSum: itemsSum,
    highlightedSubtotal: highlightedSubtotal,
    subtotalDiff: subtotalDiff,
    billTotal: billTotal,
    tipAmount: tipAmount,
    effectiveTotal: effectiveTotal,
    multiplier: multiplier,
    extraPercent: extraPercent,
    perPerson: perPerson,
    unassignedItemsSum: unassignedItemsSum,
  );
}

/// Computes overlap ratio relative to the smaller box (for merging multi-person strokes).
double boxOverlapRatio(NormalizedBox a, NormalizedBox b) {
  final x1 = max(a.x, b.x);
  final y1 = max(a.y, b.y);
  final x2 = min(a.right, b.right);
  final y2 = min(a.bottom, b.bottom);
  if (x2 <= x1 || y2 <= y1) return 0;
  final inter = (x2 - x1) * (y2 - y1);
  final minArea = min(a.area, b.area);
  return minArea > 0 ? inter / minArea : 0;
}

/// Finds the best pre-detected price genuinely overlapping a user's highlighter stroke box.
DetectedPrice? matchBoxToDetectedPrice(
  NormalizedBox strokeBox,
  List<DetectedPrice> detectedPrices,
) {
  if (detectedPrices.isEmpty) return null;

  const padX = 0.006;
  final sx1 = strokeBox.x - padX;
  final sy1 = strokeBox.y;
  final sx2 = strokeBox.right + padX;
  final sy2 = strokeBox.bottom;

  DetectedPrice? best;
  var bestScore = double.negativeInfinity;

  final strokeCenterX = strokeBox.centerX;
  final strokeCenterY = strokeBox.centerY;
  final strokeArea = max(1e-6, strokeBox.area);

  for (final p in detectedPrices) {
    final ix1 = max(sx1, p.box.x);
    final iy1 = max(sy1, p.box.y);
    final ix2 = min(sx2, p.box.right);
    final iy2 = min(sy2, p.box.bottom);
    if (ix2 <= ix1 || iy2 <= iy1) continue;

    final verticalOffset = (strokeCenterY - p.box.centerY).abs();
    final maxAllowedVerticalOffset = max(p.box.height * 0.7, 0.008);
    if (verticalOffset > maxAllowedVerticalOffset) continue;

    final interArea = (ix2 - ix1) * (iy2 - iy1);
    final priceArea = max(1e-6, p.box.area);
    final overlapPrice = interArea / priceArea;
    final overlapStroke = interArea / strokeArea;
    if (max(overlapPrice, overlapStroke) < 0.25) continue;

    final dist = sqrt(
      pow((strokeCenterX - p.box.centerX) * 0.5, 2) +
          pow(verticalOffset * 2.5, 2),
    );
    final score = overlapPrice - dist;
    if (score > bestScore) {
      bestScore = score;
      best = p;
    }
  }

  return best;
}

int toMinorUnits(double amount, String currency) {
  final factor = pow(10, currencyDecimals(currency));
  return (amount * factor).round();
}

String formatReceiptCurrency(double? value, String currency) {
  if (value == null || value.isNaN) return '—';
  return formatMoney(toMinorUnits(value, currency), currency);
}

/// Converts a [ReceiptSummary] into ChipIn's exact minor-unit beneficiaries map,
/// using largest-remainder allocation so per-person amounts sum to [totalMinor].
({int totalMinor, Map<String, int> beneficiaries}) toLedgerSplit(
  ReceiptSummary summary,
  String currency,
) {
  final totalMinor = toMinorUnits(summary.effectiveTotal, currency);
  if (totalMinor <= 0) {
    return (totalMinor: 0, beneficiaries: const {});
  }
  const precision = 10000;
  final weights = <String, int>{};
  for (final row in summary.perPerson) {
    final w = (row.finalTotal * precision).round();
    if (w > 0) weights[row.member.id] = w;
  }
  if (weights.isEmpty) {
    return (totalMinor: totalMinor, beneficiaries: const {});
  }
  return (totalMinor: totalMinor, beneficiaries: allocate(totalMinor, weights));
}

String formatShareSummaryText(
  ReceiptSummary summary,
  String currency, {
  String? payerName,
}) {
  final lines = <String>[
    'Receipt Split Summary',
    'Items Total: ${formatReceiptCurrency(summary.itemsSum, currency)}',
    if (summary.tipAmount > 0)
      'Tip: ${formatReceiptCurrency(summary.tipAmount, currency)}',
    'Grand Total: ${formatReceiptCurrency(summary.effectiveTotal, currency)} '
        '(×${summary.multiplier.toStringAsFixed(3)} / '
        '${summary.extraPercent >= 0 ? '+' : ''}${summary.extraPercent.toStringAsFixed(1)}%)',
    if (payerName != null && payerName.isNotEmpty) 'Paid by: $payerName',
    '---',
  ];
  for (final row in summary.perPerson) {
    if (row.itemCount == 0 && row.finalTotal <= 0) continue;
    lines.add(
      '${row.member.name}: ${formatReceiptCurrency(row.finalTotal, currency)} '
      '(items ${formatReceiptCurrency(row.itemsSubtotal, currency)})',
    );
  }
  return lines.join('\n');
}
