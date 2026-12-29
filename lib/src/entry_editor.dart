import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'app_ui.dart'
    show
        chipAccent,
        chipBackground,
        chipInk,
        chipMuted,
        chipNotice,
        chipPaper,
        chipTint,
        pickCurrency;
import 'exchange_rates.dart';
import 'group_store.dart';
import 'ledger.dart';
import 'receipt_model.dart';
import 'receipt_scanner.dart';

part 'entry_controls.dart';
part 'entry_split.dart';
part 'entry_options.dart';

const _paper = Color(0xFFF5F3F8);
const _line = Color(0xFFECECEC);
const _ink = Colors.black;

Future<LedgerEntry?> openEntryEditor(
  BuildContext context, {
  required ExpenseGroup group,
  required EntryKind kind,
  LedgerEntry? existing,
  Settlement? settlement,
  FutureOr<bool> Function()? onDelete,
  FutureOr<bool> Function(LedgerEntry)? onUpdate,
  GroupStore? store,
  Future<bool> Function(ExpenseGroup)? saveGroup,
}) => Navigator.of(context).push<LedgerEntry>(
  MaterialPageRoute(
    builder: (context) => _EntryEditor(
      group: group,
      kind: kind,
      existing: existing,
      settlement: settlement,
      onDelete: onDelete,
      onUpdate: onUpdate,
      store: store,
      saveGroup: saveGroup,
    ),
  ),
);

class _EntryEditor extends StatefulWidget {
  const _EntryEditor({
    required this.group,
    required this.kind,
    this.existing,
    this.settlement,
    this.onDelete,
    this.onUpdate,
    this.store,
    this.saveGroup,
  });

  final ExpenseGroup group;
  final EntryKind kind;
  final LedgerEntry? existing;
  final Settlement? settlement;
  final FutureOr<bool> Function()? onDelete;
  final FutureOr<bool> Function(LedgerEntry)? onUpdate;
  final GroupStore? store;
  final Future<bool> Function(ExpenseGroup)? saveGroup;

  @override
  State<_EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<_EntryEditor> {
  final _titleFocus = FocusNode();
  final _amountFocus = FocusNode();
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late final List<Member> _people;
  late DateTime _date;
  late String _currency;
  late String _rate;
  late String _category;
  late String _note;
  late ReceiptRecord? _receipt;
  String? _pendingReceiptImage;
  List<Member>? _pendingReceiptMembers;
  late Map<String, int> _contributions;
  late Map<String, int> _recipients;
  late SplitMode _splitMode;
  late bool _expanded;
  late bool _showRawAmount;
  bool _detailEditing = false;
  bool _saving = false;

  ExpenseGroup get _group => widget.group;
  bool get _isPayment => widget.kind == EntryKind.payment;
  bool get _editing => widget.existing != null;
  bool get _canChange => !_editing || _detailEditing;
  bool get _usesGroupCurrency => _currency == _group.currency;
  int get _minorAmount => parseAmount(_amount.text, _currency) ?? 0;
  String get _label => _isPayment ? 'payment' : 'expense';

  @override
  void initState() {
    super.initState();
    final entry = widget.existing;
    final settlement = widget.settlement;
    _people = [..._group.members]
      ..sort(
        (first, second) =>
            first.name.toLowerCase().compareTo(second.name.toLowerCase()),
      );
    _date = entry?.date ?? DateUtils.dateOnly(DateTime.now());
    final lastExpense = _group.entries.reversed
        .where((entry) => entry.kind == EntryKind.expense)
        .firstOrNull;
    _currency =
        entry?.currency ??
        (_isPayment ? null : lastExpense?.currency) ??
        _group.currency;
    _rate =
        entry?.exchangeRate ??
        (_usesGroupCurrency ? '1' : _knownRate(_currency) ?? '');
    _category = entry?.category ?? '';
    _note = entry?.note ?? '';
    _receipt = entry?.receipt;
    _splitMode = entry?.splitMode ?? SplitMode.shares;
    _title = TextEditingController(text: entry?.title);
    _amount = TextEditingController(
      text: entry != null || settlement != null
          ? amountInput(entry?.amount ?? settlement!.amount, _currency)
          : '',
    );
    _contributions = {
      ...?entry?.paidBy,
      if (settlement != null) settlement.from: settlement.amount,
    };
    _recipients = entry != null
        ? {...entry.beneficiaries}
        : settlement != null
        ? {settlement.to: 1}
        : {
            if (!_isPayment)
              for (final person in _people) person.id: 1,
          };
    _expanded = false;
    _showRawAmount = _isPayment && !_editing && settlement == null;
    _amountFocus.addListener(_updateAmountStyle);
  }

  void _updateAmountStyle() {
    if (!_amountFocus.hasFocus && _showRawAmount) {
      setState(() => _showRawAmount = false);
    }
  }

  @override
  void dispose() {
    _titleFocus.dispose();
    _amountFocus.removeListener(_updateAmountStyle);
    _amountFocus.dispose();
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _focusAmount() {
    if (_showRawAmount) return;
    setState(() => _showRawAmount = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _amountFocus.requestFocus();
      _amount.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _amount.text.length,
      );
    });
  }

  Map<String, int> _ordered(Map<String, int> values) => {
    for (final person in _people)
      if ((values[person.id] ?? 0) > 0) person.id: values[person.id]!,
  };

  Future<void> _save() async {
    if (_saving) return;
    if (_contributions.isEmpty) {
      _alert('Select who paid');
      return;
    }
    final amount = parseAmount(_amount.text, _currency);
    if (amount == null || amount == 0) {
      _alert('Enter an amount');
      return;
    }
    if (_recipients.isEmpty) {
      _alert(
        _isPayment
            ? 'Select who received the payment'
            : 'Select who the expense was for',
      );
      return;
    }
    final contributions = Map<String, int>.of(_contributions);
    final firstPayer = _contributions.keys.first;
    final contributed = _sumExceptFirst(contributions);
    if (contributed > amount) {
      _alert('The amounts paid exceed the total amount.');
      return;
    }
    contributions[firstPayer] = amount - contributed;
    if (_splitMode == SplitMode.amounts && _sum(_recipients.values) != amount) {
      _alert('The split amounts must add up to the total amount.');
      return;
    }
    if (_isPayment && _recipients.keys.any(contributions.containsKey)) {
      _alert('Choose different people for the sender and recipient.');
      return;
    }
    final baseAmount = _usesGroupCurrency
        ? amount
        : convertAmount(amount, _currency, _group.currency, _rate);
    if (baseAmount == null) {
      _alert('Please enter a valid exchange rate.');
      return;
    }
    FocusScope.of(context).unfocus();
    final result = LedgerEntry(
      id: widget.existing?.id ?? newId(),
      kind: widget.kind,
      title: _title.text.trim(),
      date: _date,
      createdAt:
          widget.existing?.createdAt ?? widget.existing?.date ?? DateTime.now(),
      currency: _currency,
      amount: amount,
      baseAmount: baseAmount,
      paidBy: {
        for (final contribution in contributions.entries)
          if (contribution.value > 0) contribution.key: contribution.value,
      },
      beneficiaries: _ordered(_recipients),
      splitMode: _splitMode,
      exchangeRate: _rate,
      category: _category,
      note: _note,
      receipt: _receipt,
    );
    final update = widget.onUpdate;
    if (update == null) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() => _saving = true);
    if ((_pendingReceiptImage != null || _pendingReceiptMembers != null) &&
        widget.saveGroup != null) {
      var current = widget.store?.byId(_group.id) ?? _group;
      var changed = false;
      if (_pendingReceiptMembers != null) {
        final existingIds = {for (final m in current.members) m.id};
        final extras = [
          for (final m in _pendingReceiptMembers!)
            if (!existingIds.contains(m.id)) m,
        ];
        if (extras.isNotEmpty) {
          current = current.copyWith(members: [...current.members, ...extras]);
          changed = true;
        }
        _pendingReceiptMembers = null;
      }
      if (_pendingReceiptImage != null && _receipt?.imageId != null) {
        current = current.withReceiptImage(
          _receipt!.imageId!,
          _pendingReceiptImage!,
        );
        _pendingReceiptImage = null;
        changed = true;
      }
      if (changed) await widget.saveGroup!(current);
    }
    final saved = await update(result);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (saved) _detailEditing = false;
    });
    if (saved && !_editing) {
      Navigator.of(context).pop(result);
    }
  }

  void _alert(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: const TextStyle(fontSize: 14)),
          behavior: SnackBarBehavior.fixed,
          backgroundColor: const Color(0xFF323232),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _pickPayers() async {
    FocusScope.of(context).unfocus();
    final candidates = _isPayment
        ? _people
              .where((person) => !_recipients.containsKey(person.id))
              .toList()
        : _people;
    final selection = await _pickPerson(
      context,
      candidates,
      allowMultiple: !_isPayment,
      wide: _isPayment,
    );
    if (!mounted || selection == null) return;
    if (selection != _multiple) {
      setState(() {
        _contributions = {selection: _minorAmount};
        if (_isPayment) _recipients.remove(selection);
      });
      return;
    }
    final payers = await _pickContributions(
      context,
      people: _people,
      existing: _contributions,
      currency: _currency,
      total: _minorAmount,
    );
    if (mounted && payers != null) setState(() => _contributions = payers);
  }

  Future<void> _pickRecipients() async {
    FocusScope.of(context).unfocus();
    if (_isPayment) {
      final person = await _pickPerson(
        context,
        _people.where((person) => !_contributions.containsKey(person.id)),
        wide: true,
      );
      if (mounted && person != null) setState(() => _recipients = {person: 1});
    } else {
      final result = await _pickSplit(
        context,
        people: _people,
        selected: _recipients,
        mode: _splitMode,
        currency: _currency,
        total: _minorAmount,
        readOnly: !_canChange,
      );
      if (!mounted || result == null) return;
      setState(() {
        _recipients = result.values;
        _splitMode = result.mode;
      });
    }
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final result = await _chooseDate(context, _date);
    if (mounted && result != null) setState(() => _date = result);
  }

  Future<void> _changeCurrency() async {
    FocusScope.of(context).unfocus();
    final currency = await pickCurrency(
      context,
      _currency,
      baseCurrency: _group.currency,
      recent: _group.entries.reversed.map((entry) => entry.currency),
    );
    if (!mounted || currency == null || currency == _currency) return;
    final previous = parseAmount(_amount.text, _currency) ?? 0;
    final newAmount = convertAmount(previous, _currency, currency, '1') ?? 0;
    setState(() {
      // Changing the currency keeps the numbers the user entered.
      if (_contributions.length > 1) {
        _contributions.updateAll(
          (_, amount) => convertAmount(amount, _currency, currency, '1') ?? 0,
        );
      }
      if (_splitMode == SplitMode.amounts) {
        _recipients = allocate(newAmount, _recipients);
      }
      _amount.text = amountInput(newAmount, currency);
      _currency = currency;
      _rate = currency == _group.currency ? '1' : _knownRate(currency) ?? '';
    });
  }

  String? _knownRate(String currency) =>
      _group.entries.reversed
          .where(
            (entry) =>
                entry.currency == currency && entry.exchangeRate.isNotEmpty,
          )
          .firstOrNull
          ?.exchangeRate ??
      defaultRate(currency, _group.currency);

  Future<void> _editRate() async {
    FocusScope.of(context).unfocus();
    final result = await _exchangeRate(
      context,
      source: _currency,
      group: _group.currency,
      initial: _rate,
    );
    if (mounted && result != null) setState(() => _rate = result);
  }

  Future<void> _scanReceipt({bool audit = false}) async {
    FocusScope.of(context).unfocus();
    final currentGroup = widget.store?.byId(_group.id) ?? _group;
    final imageId = _receipt?.imageId;
    final existingImage =
        _pendingReceiptImage ??
        (imageId != null ? currentGroup.receiptImages[imageId] : null);
    final result = await openReceiptScanner(
      context,
      group: currentGroup,
      currency: _currency,
      initialTitle: _title.text.trim(),
      initialPaidById: _contributions.keys.firstOrNull,
      initialReceipt: _receipt,
      initialImageDataUrl: existingImage,
      readOnly: audit,
    );
    if (!mounted || result == null) return;
    setState(() {
      if (_title.text.trim().isEmpty || result.title != 'Receipt') {
        _title.text = result.title;
      }
      _amount.text = amountInput(result.amount, _currency);
      _contributions = {result.paidByMemberId: result.amount};
      _recipients = {...result.beneficiaries};
      _splitMode = SplitMode.amounts;
      _note = result.note;
      _receipt = result.receipt;
      _pendingReceiptMembers = result.members;
      if (result.imageDataUrl != null) {
        _pendingReceiptImage = result.imageDataUrl;
      }
    });
    if (audit && _editing && !_detailEditing) {
      await _save();
    }
  }

  Future<void> _pickCategory() async {
    FocusScope.of(context).unfocus();
    final result = await _chooseCategory(
      context,
      _group,
      _category,
      store: widget.store,
      save: widget.saveGroup,
    );
    if (mounted && result != null) setState(() => _category = result);
  }

  Future<void> _delete() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .6),
      builder: (context) => _EditorDialog(
        width: 340,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Delete $_label?', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _DialogAction(
                    'CANCEL',
                    onPressed: () => Navigator.pop(context),
                  ),
                  _DialogAction(
                    'DELETE',
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirm != true || !mounted || _saving) return;
    setState(() => _saving = true);
    final deleted = await widget.onDelete!.call();
    if (!mounted) return;
    setState(() => _saving = false);
    if (deleted) Navigator.of(context).pop();
  }

  String _peopleLabel(Map<String, int> values) => switch (values.length) {
    0 => '',
    1 => _group.nameOf(values.keys.first),
    final count => '$count persons',
  };

  @override
  Widget build(BuildContext context) {
    final body = ListView(
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: 28),
        _EditorBlock(
          children: [
            _EditorRow(
              label: 'Amount',
              onTap: _canChange ? _focusAmount : null,
              trailing: _buildAmountInput(),
            ),
            if (_expanded)
              _EditorRow(
                label: 'Currency',
                value: '${currencySymbol(_currency)} ($_currency)',
                onTap: _canChange ? _changeCurrency : null,
                emphasized: true,
              ),
            if (_expanded &&
                !_usesGroupCurrency &&
                _knownRate(_currency) == null &&
                _canChange)
              _EditorRow(
                label: 'Exchange rate',
                value: _rate.isEmpty ? '' : _rate,
                onTap: _canChange ? _editRate : null,
              ),
          ],
        ),
        const SizedBox(height: 22),
        _EditorBlock(
          children: [
            _EditorRow(
              label: _isPayment ? 'From' : 'By',
              value: _peopleLabel(_contributions),
              onTap: _canChange ? _pickPayers : null,
            ),
            _EditorRow(
              label: _isPayment ? 'To' : 'For',
              value: _peopleLabel(_recipients),
              onTap: !_isPayment || _canChange ? _pickRecipients : null,
            ),
          ],
        ),
        if (!_isPayment && _receipt != null) ...[
          const SizedBox(height: 22),
          _EditorBlock(
            children: [
              _EditorRow(
                label: 'Receipt',
                value: _receipt!.itemCount > 0
                    ? '${_receipt!.itemCount} ${_receipt!.itemCount == 1 ? 'item' : 'items'} · View'
                    : 'View split',
                emphasized: true,
                onTap: () => _scanReceipt(audit: !_canChange),
              ),
            ],
          ),
        ],
        if (_expanded) ...[
          const SizedBox(height: 22),
          _EditorBlock(
            children: [
              _EditorRow(
                label: !_editing
                    ? 'Date'
                    : (_isPayment ? 'Paid on' : 'Purchased on'),
                value: DateUtils.isSameDay(_date, DateTime.now())
                    ? ''
                    : DateFormat.yMMMd('en_US').format(_date),
                onTap: _canChange ? _pickDate : null,
              ),
              if (_editing && !_detailEditing)
                _EditorRow(
                  label: 'Created on',
                  value: DateFormat.yMMMd(
                    'en_US',
                  ).format(widget.existing!.createdAt ?? widget.existing!.date),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        if (_detailEditing && widget.onDelete != null) ...[
          Center(
            child: _MoreButton(
              label: 'Delete',
              foreground: const Color(0xFFE00000),
              onPressed: _saving ? null : _delete,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (!_expanded)
          Center(
            child: _MoreButton(
              onPressed: () {
                FocusScope.of(context).unfocus();
                setState(() => _expanded = true);
              },
            ),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: _paper,
      body: Column(
        children: [
          ColoredBox(
            color: chipAccent,
            child: Column(
              children: [
                SizedBox(
                  height: _editing ? 50 : 56,
                  child: Row(
                    children: [
                      IconButton(
                        color: Colors.white,
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back),
                        padding: const EdgeInsets.all(16),
                      ),
                      const Spacer(),
                      if (!_isPayment && _canChange)
                        IconButton(
                          tooltip: 'Scan receipt',
                          color: Colors.white,
                          icon: const Icon(Icons.receipt_long_outlined),
                          onPressed: _saving ? null : _scanReceipt,
                        ),
                      _DialogAction(
                        !_editing ? 'SAVE' : (_detailEditing ? 'DONE' : 'EDIT'),
                        color: Colors.white,
                        onPressed: _saving
                            ? null
                            : _canChange
                            ? _save
                            : () => setState(() => _detailEditing = true),
                      ),
                      const SizedBox(width: 5),
                    ],
                  ),
                ),
                if (_editing)
                  _buildDetailHeading()
                else if (!_isPayment)
                  SizedBox(
                    height: _category.isEmpty ? 52 : 74,
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildTitleInput(),
                              if (_category.isNotEmpty) _categoryLabel(),
                            ],
                          ),
                        ),
                        _buildCategoryButton(),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  Widget _buildDetailHeading() {
    final label = _isPayment
        ? 'Payment'
        : _title.text.trim().isEmpty
        ? 'Expense'
        : _title.text;
    return SizedBox(
      height: 78,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 14),
        child: Row(
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: Material(
                color: Colors.white,
                elevation: 8,
                shape: const CircleBorder(),
                child: Icon(
                  _isPayment
                      ? Icons.arrow_forward
                      : _category.isEmpty
                      ? Icons.shopping_basket_outlined
                      : _categoryIcon(_category),
                  size: _isPayment ? 23 : 27,
                  color: chipAccent,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_detailEditing && !_isPayment)
                    _buildTitleInput(weight: FontWeight.w500)
                  else
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (_category.isNotEmpty) _categoryLabel(),
                ],
              ),
            ),
            if (_detailEditing && !_isPayment) _buildCategoryButton(),
          ],
        ),
      ),
    );
  }

  Widget _categoryLabel() => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text(
      _category,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: chipTint,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  Widget _buildCategoryButton() => IconButton(
    tooltip: 'Category',
    color: Colors.white,
    icon: const Icon(Icons.sell),
    onPressed: _pickCategory,
  );

  Widget _buildTitleInput({FontWeight? weight}) => TextField(
    key: const Key('entry-title'),
    controller: _title,
    focusNode: _titleFocus,
    autofocus: !_editing && widget.settlement == null,
    textCapitalization: TextCapitalization.sentences,
    textInputAction: TextInputAction.next,
    cursorColor: Colors.white,
    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: weight),
    decoration: const InputDecoration(
      hintText: 'Title',
      hintStyle: TextStyle(color: chipTint, fontSize: 20),
      isDense: true,
      border: InputBorder.none,
      contentPadding: EdgeInsets.zero,
    ),
    onEditingComplete: _focusAmount,
  );

  Widget _buildAmountInput() {
    if (!_showRawAmount) {
      return Text(
        formatMoney(_minorAmount, _currency),
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: _ink,
        ),
      );
    }
    const style = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: _ink,
    );
    return SizedBox(
      width: 160,
      child: TextField(
        key: const Key('entry-amount'),
        controller: _amount,
        focusNode: _amountFocus,
        autofocus: true,
        textAlign: TextAlign.right,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.done,
        inputFormatters: [_decimalFormatter(currencyDecimals(_currency))],
        cursorColor: chipAccent,
        style: style,
        decoration: const InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
        onSubmitted: (_) => _amountFocus.unfocus(),
        onTapOutside: (_) => _amountFocus.unfocus(),
      ),
    );
  }
}
