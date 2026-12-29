import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'ledger.dart';
import 'receipt_model.dart';

Future<void> showReceiptHighlightEditor(
  BuildContext context, {
  required ReceiptHighlight highlight,
  required List<Member> members,
  required String currency,
  required ValueChanged<ReceiptHighlight> onUpdate,
  required VoidCallback onDelete,
  bool readOnly = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (sheetContext) => _HighlightEditorSheet(
    initial: highlight,
    members: members,
    currency: currency,
    readOnly: readOnly,
    onUpdate: onUpdate,
    onDelete: () {
      onDelete();
      Navigator.of(sheetContext).pop();
    },
  ),
);

class _HighlightEditorSheet extends StatefulWidget {
  const _HighlightEditorSheet({
    required this.initial,
    required this.members,
    required this.currency,
    required this.onUpdate,
    required this.onDelete,
    this.readOnly = false,
  });

  final ReceiptHighlight initial;
  final List<Member> members;
  final String currency;
  final ValueChanged<ReceiptHighlight> onUpdate;
  final VoidCallback onDelete;
  final bool readOnly;

  @override
  State<_HighlightEditorSheet> createState() => _HighlightEditorSheetState();
}

class _HighlightEditorSheetState extends State<_HighlightEditorSheet> {
  late ReceiptHighlight _h;
  late final TextEditingController _amountController;
  final Map<String, TextEditingController> _exactControllers = {};

  @override
  void initState() {
    super.initState();
    _h = widget.initial;
    _amountController = TextEditingController(
      text: _h.amount != null ? _h.amount!.toStringAsFixed(2) : '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    for (final c in _exactControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _emit(ReceiptHighlight next) {
    setState(() => _h = next);
    widget.onUpdate(next);
  }

  Color _memberColor(String memberId) {
    final idx = widget.members.indexWhere((m) => m.id == memberId);
    return receiptMemberColor(idx < 0 ? 0 : idx);
  }

  void _commitAmount(String raw) {
    final cleaned = raw.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) {
      _emit(_h.copyWith(clearAmount: true, ocrStatus: HighlightOcrStatus.manual));
      return;
    }
    final parsed = double.tryParse(cleaned);
    if (parsed != null && parsed >= 0) {
      _emit(
        _h.copyWith(
          amount: (parsed * 100).round() / 100,
          ocrStatus: HighlightOcrStatus.manual,
        ),
      );
    }
  }

  void _changeRole(HighlightRole role) {
    _emit(
      _h.copyWith(
        role: role,
        assignees: role == HighlightRole.item
            ? (_h.assignees.isNotEmpty
                  ? _h.assignees
                  : [if (widget.members.isNotEmpty) widget.members.first.id])
            : const [],
      ),
    );
  }

  void _toggleMember(String memberId) {
    final exists = _h.assignees.contains(memberId);
    final nextAssignees = exists
        ? _h.assignees.where((id) => id != memberId).toList()
        : [..._h.assignees, memberId];
    final nextShares = Map<String, double>.of(_h.shares);
    if (!exists && !nextShares.containsKey(memberId)) {
      nextShares[memberId] = _h.splitMode == ItemSplitMode.exact ? 0 : 1;
    }
    final nextStrokes =
        nextAssignees.length == 1 && _h.strokes.length == 1
        ? [_h.strokes.first.copyWith(color: _memberColor(nextAssignees.first))]
        : _h.strokes;
    _emit(
      _h.copyWith(
        assignees: nextAssignees,
        shares: nextShares,
        strokes: nextStrokes,
      ),
    );
  }

  void _changeSplitMode(ItemSplitMode mode) {
    final nextShares = <String, double>{};
    final amt = _h.amount ?? 0;
    final count = max(1, _h.assignees.length);

    if (mode == ItemSplitMode.ratio) {
      for (final pid in _h.assignees) {
        nextShares[pid] = _h.splitMode == ItemSplitMode.ratio
            ? (_h.shares[pid] ?? 1)
            : 1;
      }
    } else if (mode == ItemSplitMode.exact) {
      final equalShare = ((amt / count) * 100).round() / 100;
      for (var i = 0; i < _h.assignees.length; i++) {
        final pid = _h.assignees[i];
        if (i == _h.assignees.length - 1) {
          final prevSum = equalShare * (_h.assignees.length - 1);
          nextShares[pid] = max(0, ((amt - prevSum) * 100).round() / 100);
        } else {
          nextShares[pid] = equalShare;
        }
        _exactControllers[pid]?.text = nextShares[pid]!.toStringAsFixed(2);
      }
    }
    _emit(_h.copyWith(splitMode: mode, shares: nextShares));
  }

  void _updateShare(String memberId, double value) {
    final next = Map<String, double>.of(_h.shares);
    next[memberId] = max(0, value);
    _emit(_h.copyWith(shares: next));
  }

  TextEditingController _exactControllerFor(String memberId) =>
      _exactControllers.putIfAbsent(
        memberId,
        () => TextEditingController(
          text: (_h.shares[memberId] ?? 0).toStringAsFixed(2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final computedShares = getHighlightMemberAmounts(_h);
    final exactSum = _h.splitMode == ItemSplitMode.exact
        ? _h.assignees.fold<double>(0, (a, pid) => a + (_h.shares[pid] ?? 0))
        : 0.0;
    final exactRemainder =
        _h.splitMode == ItemSplitMode.exact && _h.amount != null
        ? ((_h.amount! - exactSum) * 100).round() / 100
        : 0.0;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        decoration: const BoxDecoration(
          color: chipPaper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _h.label?.isNotEmpty == true
                              ? _h.label!
                              : (widget.readOnly
                                    ? 'Highlight details'
                                    : 'Edit highlight'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: chipInk,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _h.ocrStatus == HighlightOcrStatus.manual
                                    ? const Color(0xFFFEF3C7)
                                    : const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                _h.ocrStatus == HighlightOcrStatus.manual
                                    ? 'Manually edited'
                                    : 'OCR detected',
                                style: TextStyle(
                                  color:
                                      _h.ocrStatus == HighlightOcrStatus.manual
                                      ? const Color(0xFFB45309)
                                      : const Color(0xFF15803D),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (_h.ocrRawText?.isNotEmpty == true)
                              Text(
                                'Raw: ${_h.ocrRawText}',
                                style: const TextStyle(
                                  color: chipMuted,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: chipMuted),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE5E0EB)),

            // Scrollable body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Amount input
                    const Text(
                      'AMOUNT',
                      style: TextStyle(
                        color: chipMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: chipBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD8D0E4)),
                      ),
                      child: Row(
                        children: [
                          Text(
                            currencySymbol(widget.currency),
                            style: const TextStyle(
                              color: chipMuted,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _amountController,
                              readOnly: widget.readOnly,
                              autofocus: !widget.readOnly && _h.amount == null,
                              cursorColor: chipAccent,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              textInputAction: TextInputAction.done,
                              style: const TextStyle(
                                color: chipInk,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                              decoration: const InputDecoration(
                                hintText: '0.00',
                                hintStyle: TextStyle(color: Color(0xFF9E9E9E)),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              onChanged: _commitAmount,
                              onSubmitted: (_) => Navigator.of(context).pop(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Role selector
                    const Text(
                      'TYPE',
                      style: TextStyle(
                        color: chipMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (final (role, label) in const [
                          (HighlightRole.item, 'Item'),
                          (HighlightRole.subtotal, 'Subtotal'),
                          (HighlightRole.tip, 'Tip'),
                          (HighlightRole.total, 'Total'),
                        ])
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              child: _RoleButton(
                                label: label,
                                selected: _h.role == role,
                                activeColor: switch (role) {
                                  HighlightRole.total => receiptTotalColor,
                                  HighlightRole.tip => receiptTipColor,
                                  _ => chipAccent,
                                },
                                onTap: widget.readOnly
                                    ? () {}
                                    : () => _changeRole(role),
                              ),
                            ),
                          ),
                      ],
                    ),

                    if (_h.role == HighlightRole.item) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'ASSIGNED TO',
                        style: TextStyle(
                          color: chipMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (index, member) in widget.members.indexed)
                            _AssigneeChip(
                              name: member.name,
                              color: receiptMemberColor(index),
                              selected: _h.assignees.contains(member.id),
                              onTap: widget.readOnly
                                  ? () {}
                                  : () => _toggleMember(member.id),
                            ),
                        ],
                      ),

                      if (_h.assignees.length > 1) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: chipBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5E0EB)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Split method',
                                    style: TextStyle(
                                      color: chipInk,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: chipPaper,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFE5E0EB),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        for (final (mode, label) in const [
                                          (ItemSplitMode.equal, 'Equal'),
                                          (ItemSplitMode.ratio, 'Ratio'),
                                          (ItemSplitMode.exact, 'Exact'),
                                        ])
                                          GestureDetector(
                                            onTap: widget.readOnly
                                                ? null
                                                : () => _changeSplitMode(mode),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 5,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: _h.splitMode == mode
                                                    ? chipAccent
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                label,
                                                style: TextStyle(
                                                  color: _h.splitMode == mode
                                                      ? Colors.white
                                                      : chipMuted,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              for (final pid in _h.assignees)
                                _buildSplitRow(pid, computedShares[pid] ?? 0),
                              if (_h.splitMode == ItemSplitMode.exact &&
                                  exactRemainder.abs() > 0.009)
                                Container(
                                  margin: const EdgeInsets.only(top: 10),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7ED),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFFED7AA),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        exactRemainder > 0
                                            ? 'Unassigned: ${formatReceiptCurrency(exactRemainder, widget.currency)}'
                                            : 'Over by: ${formatReceiptCurrency(exactRemainder.abs(), widget.currency)}',
                                        style: const TextStyle(
                                          color: Color(0xFFB45309),
                                          fontSize: 12,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          final lastId = _h.assignees.last;
                                          final nextVal = max(
                                            0.0,
                                            (((_h.shares[lastId] ?? 0) +
                                                        exactRemainder) *
                                                    100)
                                                .round() /
                                                100,
                                          );
                                          _exactControllers[lastId]?.text =
                                              nextVal.toStringAsFixed(2);
                                          _updateShare(lastId, nextVal);
                                        },
                                        child: const Text(
                                          'Auto-balance',
                                          style: TextStyle(
                                            color: chipAccent,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),

            // Footer
            const Divider(height: 1, color: Color(0xFFE5E0EB)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!widget.readOnly)
                    TextButton.icon(
                      onPressed: widget.onDelete,
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Color(0xFFE00000),
                      ),
                      label: const Text(
                        'Delete',
                        style: TextStyle(
                          color: Color(0xFFE00000),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: chipAccent,
                      foregroundColor: Colors.white,
                      elevation: 1,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      widget.readOnly ? 'Close' : 'Done',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSplitRow(String memberId, double computedAmount) {
    final member = widget.members.where((m) => m.id == memberId).firstOrNull;
    if (member == null) return const SizedBox.shrink();
    final ratioVal = _h.shares[memberId] ?? 1;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _memberColor(memberId),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              member.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: chipInk, fontSize: 13),
            ),
          ),
          if (_h.splitMode == ItemSplitMode.ratio && !widget.readOnly) ...[
            _StepperButton(
              label: '−',
              onTap: () => _updateShare(memberId, max(0, ratioVal - 1)),
            ),
            SizedBox(
              width: 36,
              child: Text(
                ratioVal == ratioVal.roundToDouble()
                    ? ratioVal.toInt().toString()
                    : ratioVal.toStringAsFixed(1),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: chipInk,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _StepperButton(
              label: '+',
              onTap: () => _updateShare(memberId, ratioVal + 1),
            ),
            const SizedBox(width: 8),
          ] else if (_h.splitMode == ItemSplitMode.exact &&
              !widget.readOnly) ...[
            SizedBox(
              width: 72,
              child: TextField(
                controller: _exactControllerFor(memberId),
                cursorColor: chipAccent,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textAlign: TextAlign.right,
                style: const TextStyle(color: chipInk, fontSize: 12),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  filled: true,
                  fillColor: chipPaper,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFD8D0E4)),
                  ),
                ),
                onChanged: (v) {
                  final parsed = double.tryParse(v.replaceAll(',', '.')) ?? 0;
                  _updateShare(memberId, parsed);
                },
              ),
            ),
            const SizedBox(width: 8),
          ],
          SizedBox(
            width: 64,
            child: Text(
              formatReceiptCurrency(computedAmount, widget.currency),
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: chipAccent,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  const _RoleButton({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? activeColor.withValues(alpha: 0.14) : chipBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? activeColor : const Color(0xFFE5E0EB),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? activeColor : chipMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _AssigneeChip extends StatelessWidget {
  const _AssigneeChip({
    required this.name,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? chipTint : chipBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: selected ? chipAccent : const Color(0xFFE5E0EB),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            name,
            style: TextStyle(
              color: selected ? chipAccentDark : chipMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: chipPaper,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD8D0E4)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: chipAccent,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
