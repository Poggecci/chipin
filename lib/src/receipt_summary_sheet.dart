import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'ledger.dart';
import 'receipt_model.dart';

class ReceiptSummarySheet extends StatefulWidget {
  const ReceiptSummarySheet({
    super.key,
    required this.summary,
    required this.currency,
    required this.payerName,
    required this.manualTotal,
    required this.manualTip,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onChangeManualTotal,
    required this.onChangeManualTip,
    this.readOnly = false,
  });

  final ReceiptSummary summary;
  final String currency;
  final String? payerName;
  final double? manualTotal;
  final double? manualTip;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final ValueChanged<double?> onChangeManualTotal;
  final ValueChanged<double?> onChangeManualTip;
  final bool readOnly;

  @override
  State<ReceiptSummarySheet> createState() => _ReceiptSummarySheetState();
}

class _ReceiptSummarySheetState extends State<ReceiptSummarySheet> {
  late final TextEditingController _totalController;
  late final TextEditingController _tipController;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _totalController = TextEditingController(
      text: widget.manualTotal?.toStringAsFixed(2) ?? '',
    );
    _tipController = TextEditingController(
      text: widget.manualTip?.toStringAsFixed(2) ?? '',
    );
  }

  @override
  void didUpdateWidget(ReceiptSummarySheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.manualTotal != widget.manualTotal) {
      final expected = widget.manualTotal?.toStringAsFixed(2) ?? '';
      if (double.tryParse(_totalController.text) != widget.manualTotal) {
        _totalController.text = expected;
      }
    }
    if (oldWidget.manualTip != widget.manualTip) {
      final expected = widget.manualTip?.toStringAsFixed(2) ?? '';
      if (double.tryParse(_tipController.text) != widget.manualTip) {
        _tipController.text = expected;
      }
    }
  }

  @override
  void dispose() {
    _totalController.dispose();
    _tipController.dispose();
    super.dispose();
  }

  Future<void> _copySummary() async {
    final text = formatShareSummaryText(
      widget.summary,
      widget.currency,
      payerName: widget.payerName,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() => _copied = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final subtotalMatches =
        summary.subtotalDiff != null && summary.subtotalDiff!.abs() < 0.02;
    final nonZero = summary.perPerson
        .where((r) => r.finalTotal > 0)
        .take(3)
        .toList();

    return Container(
      decoration: const BoxDecoration(
        color: chipPaper,
        border: Border(top: BorderSide(color: Color(0xFFE5E0EB))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Collapsed / Toggle Header Bar
          InkWell(
            onTap: widget.onToggleExpanded,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Text(
                    'Split',
                    style: TextStyle(
                      color: chipMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final row in nonZero)
                            Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: chipBackground,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0xFFE5E0EB),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: row.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    formatReceiptCurrency(
                                      row.finalTotal,
                                      widget.currency,
                                    ),
                                    style: const TextStyle(
                                      color: chipInk,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatReceiptCurrency(
                      summary.effectiveTotal,
                      widget.currency,
                    ),
                    style: const TextStyle(
                      color: chipAccent,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    widget.expanded
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_up,
                    color: chipMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          if (widget.expanded)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.48,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Formula Overview Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: chipBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E0EB)),
                      ),
                      child: Column(
                        children: [
                          // Items sum + subtotal check
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Items Sum',
                                style: TextStyle(
                                  color: chipMuted,
                                  fontSize: 12,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    formatReceiptCurrency(
                                      summary.itemsSum,
                                      widget.currency,
                                    ),
                                    style: const TextStyle(
                                      color: chipInk,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (summary.highlightedSubtotal != null) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: subtotalMatches
                                            ? const Color(0xFFDCFCE7)
                                            : const Color(0xFFFEF3C7),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        subtotalMatches
                                            ? 'Match'
                                            : '${summary.subtotalDiff! > 0 ? '+' : ''}${formatReceiptCurrency(summary.subtotalDiff, widget.currency)}',
                                        style: TextStyle(
                                          color: subtotalMatches
                                              ? const Color(0xFF15803D)
                                              : const Color(0xFFB45309),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Bill Total override
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Bill Total',
                                style: TextStyle(
                                  color: chipMuted,
                                  fontSize: 12,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    currencySymbol(widget.currency),
                                    style: const TextStyle(
                                      color: chipMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  SizedBox(
                                    width: 84,
                                    child: TextField(
                                      controller: _totalController,
                                      readOnly: widget.readOnly,
                                      cursorColor: chipAccent,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        color: Color(0xFFBE123C),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        hintText:
                                            (summary.billTotal ??
                                                    summary.itemsSum)
                                                .toStringAsFixed(2),
                                        hintStyle: const TextStyle(
                                          color: Color(0xFF9E9E9E),
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6,
                                            ),
                                        filled: true,
                                        fillColor: chipPaper,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFFD8D0E4),
                                          ),
                                        ),
                                      ),
                                      onChanged: (v) {
                                        final trimmed = v.trim().replaceAll(
                                          ',',
                                          '.',
                                        );
                                        if (trimmed.isEmpty) {
                                          widget.onChangeManualTotal(null);
                                        } else {
                                          final n = double.tryParse(trimmed);
                                          if (n != null && n >= 0) {
                                            widget.onChangeManualTotal(n);
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Tip quick buttons + override
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'Tip',
                                    style: TextStyle(
                                      color: chipMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  if (!widget.readOnly)
                                    for (final pct in const [15, 18, 20, 22])
                                    Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: GestureDetector(
                                        onTap: () {
                                          final base =
                                              summary.highlightedSubtotal ??
                                              summary.itemsSum;
                                          if (base <= 0) return;
                                          final tip =
                                              ((base * (pct / 100)) * 100)
                                                  .round() /
                                              100;
                                          widget.onChangeManualTip(tip);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: chipTint,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            '$pct%',
                                            style: const TextStyle(
                                              color: chipAccentDark,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    currencySymbol(widget.currency),
                                    style: const TextStyle(
                                      color: chipMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  SizedBox(
                                    width: 72,
                                    child: TextField(
                                      controller: _tipController,
                                      readOnly: widget.readOnly,
                                      cursorColor: chipAccent,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        color: chipAccent,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        hintText: summary.tipAmount > 0
                                            ? summary.tipAmount.toStringAsFixed(
                                                2,
                                              )
                                            : '0.00',
                                        hintStyle: const TextStyle(
                                          color: Color(0xFF9E9E9E),
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6,
                                            ),
                                        filled: true,
                                        fillColor: chipPaper,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFFD8D0E4),
                                          ),
                                        ),
                                      ),
                                      onChanged: (v) {
                                        final trimmed = v.trim().replaceAll(
                                          ',',
                                          '.',
                                        );
                                        if (trimmed.isEmpty) {
                                          widget.onChangeManualTip(null);
                                        } else {
                                          final n = double.tryParse(trimmed);
                                          if (n != null && n >= 0) {
                                            widget.onChangeManualTip(n);
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Divider(height: 1, color: Color(0xFFE5E0EB)),
                          const SizedBox(height: 8),

                          // Grand Total + Multiplier
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Grand Total (×${summary.multiplier.toStringAsFixed(3)})',
                                style: const TextStyle(
                                  color: chipMuted,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                '${formatReceiptCurrency(summary.effectiveTotal, widget.currency)} '
                                '(${summary.extraPercent >= 0 ? '+' : ''}${summary.extraPercent.toStringAsFixed(1)}%)',
                                style: const TextStyle(
                                  color: chipAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Per-Person Header + Copy Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'PER PERSON',
                          style: TextStyle(
                            color: chipMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                        GestureDetector(
                          onTap: _copySummary,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: chipBackground,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFE5E0EB),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _copied ? Icons.check : Icons.copy,
                                  size: 13,
                                  color: _copied
                                      ? const Color(0xFF15803D)
                                      : chipAccent,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _copied ? 'Copied' : 'Copy Split',
                                  style: const TextStyle(
                                    color: chipInk,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    for (final row in summary.perPerson)
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: chipPaper,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E0EB)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: row.color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          row.member.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: chipInk,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${row.itemCount} ${row.itemCount == 1 ? 'item' : 'items'}',
                                        style: const TextStyle(
                                          color: chipMuted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${formatReceiptCurrency(row.itemsSubtotal, widget.currency)} × ${summary.multiplier.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: chipMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formatReceiptCurrency(
                                    row.finalTotal,
                                    widget.currency,
                                  ),
                                  style: const TextStyle(
                                    color: chipInk,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (row.multiplierExtra > 0.005)
                                  Text(
                                    '+${formatReceiptCurrency(row.multiplierExtra, widget.currency)} extra',
                                    style: const TextStyle(
                                      color: chipMuted,
                                      fontSize: 10,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
