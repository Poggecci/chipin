part of 'entry_editor.dart';

typedef _SplitResult = ({Map<String, int> values, SplitMode mode});

Future<_SplitResult?> _pickSplit(
  BuildContext context, {
  required List<Member> people,
  required Map<String, int> selected,
  required SplitMode mode,
  required String currency,
  required int total,
  bool readOnly = false,
}) => showDialog<_SplitResult>(
  context: context,
  barrierColor: _dialogScrim,
  builder: (context) => _SplitDialog(
    people: people,
    selected: selected,
    mode: mode,
    currency: currency,
    total: total,
    readOnly: readOnly,
  ),
);

class _SplitDialog extends StatefulWidget {
  const _SplitDialog({
    required this.people,
    required this.selected,
    required this.mode,
    required this.currency,
    required this.total,
    required this.readOnly,
  });
  final List<Member> people;
  final Map<String, int> selected;
  final SplitMode mode;
  final String currency;
  final int total;
  final bool readOnly;

  @override
  State<_SplitDialog> createState() => _SplitDialogState();
}

class _SplitDialogState extends State<_SplitDialog> {
  late final _weights = {
    for (final record in widget.selected.entries)
      record.key: widget.mode == SplitMode.shares ? record.value : 1,
  };
  late final Map<String, int> _exact = widget.mode == SplitMode.amounts
      ? Map.of(widget.selected)
      : {};
  final _percentages = <String, int>{};
  late bool _equal =
      widget.mode == SplitMode.shares &&
      widget.selected.length == widget.people.length &&
      widget.selected.values.toSet().length <= 1;
  late bool _percentageMode =
      widget.mode != SplitMode.shares ||
      widget.selected.values.toSet().length < 2;
  late final _shareWeights = Map<String, int>.of(_weights);
  String? _error;

  bool get _hasOverrides =>
      _exact.isNotEmpty || (_percentageMode && _percentages.isNotEmpty);

  int _percentageAmount(int percent) =>
      ((BigInt.from(widget.total) * BigInt.from(percent) + BigInt.from(5000)) ~/
              BigInt.from(10000))
          .toInt();

  int _defaultShare(int count) =>
      count > 0 ? (widget.total / count).round() : 0;

  Map<String, int> _amountOverrides() => {
    ..._exact,
    if (_percentageMode)
      ..._percentages.map(
        (id, value) => MapEntry(id, _percentageAmount(value)),
      ),
  };

  Map<String, int> _percentOverrides() => {
    ..._percentages,
    for (final exact in _exact.entries)
      exact.key: widget.total == 0
          ? 0
          : (exact.value * 10000 / widget.total).round(),
  };

  Map<String, int> _amounts() {
    final overrides = _amountOverrides();
    final remaining = widget.total - _sum(overrides.values);
    return {
      ...allocate(remaining < 0 ? 0 : remaining, {
        for (final weight in _weights.entries)
          if (!overrides.containsKey(weight.key)) weight.key: weight.value,
      }),
      ...overrides,
    };
  }

  Map<String, int> _percentageShares() {
    final remaining = 10000 - _sum(_percentages.values);
    final weights = {
      ...allocate(remaining, {
        for (final entry in _weights.entries)
          if (!_percentages.containsKey(entry.key)) entry.key: entry.value,
      }),
      ..._percentages,
    };
    if (_sum(weights.values) != 10000) return {};
    final divisor = weights.values.fold<int>(
      0,
      (factor, value) => factor.gcd(value),
    );
    return weights.map((key, value) => MapEntry(key, value ~/ divisor));
  }

  double _shareOf(String id, Map<String, int> overrides, int total) {
    final weights = _weights.entries.where(
      (entry) => !overrides.containsKey(entry.key),
    );
    final sum = _sum(weights.map((entry) => entry.value));
    if (sum == 0) return 0;
    return (total - _sum(overrides.values)).clamp(0, total) *
        _weights[id]! /
        sum;
  }

  void _select(Member person) {
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      if (_equal) {
        _weights.clear();
        _shareWeights.clear();
        _equal = false;
      }
      if (_weights.containsKey(person.id)) {
        _weights.remove(person.id);
        _shareWeights.remove(person.id);
        _exact.remove(person.id);
        _percentages.remove(person.id);
      } else {
        _weights[person.id] = 1;
      }
      if (_weights.isEmpty) {
        _equal = true;
        _weights.addEntries(
          widget.people.map((person) => MapEntry(person.id, 1)),
        );
      }
    });
  }

  void _setShare(String id, String text) {
    setState(() {
      _error = null;
      if (_percentageMode) {
        _exact.remove(id);
        _percentages[id] = _parsePercent(text) ?? 0;
      } else {
        _weights[id] = int.tryParse(text) ?? 0;
        _shareWeights[id] = _weights[id]!;
        _exact.remove(id);
      }
    });
  }

  static int? _parsePercent(String value) {
    final parts = value.replaceAll(',', '.').split('.');
    final whole = parts.first.isEmpty ? 0 : int.tryParse(parts.first);
    final decimal = parts.length == 1 || parts.last.isEmpty
        ? 0
        : int.tryParse(parts.last.padRight(2, '0'));
    if (whole == null || decimal == null) return null;
    return whole > 100 ? 10001 : whole * 100 + decimal;
  }

  void _setAmount(String id, String text) {
    setState(() {
      _error = null;
      _percentages.remove(id);
      if (text.isEmpty) {
        _exact.remove(id);
      } else {
        _exact[id] = parseAmount(text, widget.currency) ?? 0;
      }
    });
  }

  void _submit() {
    if (_percentageMode && _sum(_percentages.values) > 10000) {
      setState(() => _error = 'Percentages must add up to 100% or less.');
      return;
    }
    final percentOnly =
        _percentageMode && _percentages.isNotEmpty && _exact.isEmpty;
    final usesExactAmounts = _hasOverrides && !percentOnly;
    final allRows = percentOnly
        ? _percentageShares()
        : usesExactAmounts
        ? _amounts()
        : _weights;
    if (percentOnly && allRows.isEmpty) {
      setState(() => _error = 'Percentages must add up to 100%.');
      return;
    }
    final result = {
      for (final person in widget.people)
        if ((allRows[person.id] ?? 0) > 0) person.id: allRows[person.id]!,
    };
    if (result.isEmpty) {
      setState(() => _error = 'Select who the expense was for.');
      return;
    }
    if (usesExactAmounts && _sum(result.values) != widget.total) {
      setState(
        () => _error = 'The split amounts must add up to the total amount.',
      );
      return;
    }
    Navigator.of(context).pop((
      values: result,
      mode: usesExactAmounts ? SplitMode.amounts : SplitMode.shares,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final currency = widget.currency;
    final amounts = _amountOverrides();
    final percentages = _percentOverrides();
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return PopScope<_SplitResult>(
      canPop: widget.readOnly,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !widget.readOnly) _submit();
      },
      child: AnimatedPadding(
        key: const Key('entry-split-dialog'),
        duration: const Duration(milliseconds: 120),
        padding: EdgeInsets.only(bottom: keyboard),
        child: Stack(
          children: [
            Positioned.fill(
              bottom: widget.readOnly ? 0 : 124,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Material(
                    color: Colors.white,
                    surfaceTintColor: Colors.white,
                    elevation: 24,
                    borderRadius: BorderRadius.circular(2),
                    child: SizedBox(
                      width: 280,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 7),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 110),
                              child: _equal
                                  ? Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            formatMoney(
                                              _defaultShare(
                                                widget.people.length,
                                              ),
                                              currency,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              color: _ink,
                                            ),
                                          ),
                                          const Text(
                                            'for each',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Color(0xFF9E9E9E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : Column(
                                      children: [
                                        for (final person in widget.people)
                                          if (_weights.containsKey(person.id))
                                            _splitRow(
                                              person,
                                              amounts,
                                              percentages,
                                            ),
                                      ],
                                    ),
                            ),
                            if (_error != null)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  8,
                                  12,
                                  0,
                                ),
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: Color(0xFFB3261E),
                                  ),
                                ),
                              ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: _DialogAction(
                                'DONE',
                                onPressed: widget.readOnly
                                    ? () => Navigator.of(context).pop()
                                    : _submit,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!widget.readOnly)
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(
                    bottom: 24,
                    left: 12,
                    right: 12,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final person in widget.people)
                          _SplitChip(
                            title: person.name,
                            content:
                                person.name.characters.firstOrNull
                                    ?.toUpperCase() ??
                                '?',
                            selected:
                                !_equal && _weights.containsKey(person.id),
                            onPressed: () => _select(person),
                          ),
                        _SplitChip(
                          title: _percentageMode ? 'Share' : 'Percent',
                          content: _percentageMode ? '123' : '%',
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            setState(() {
                              _percentageMode = !_percentageMode;
                              _error = null;
                              _weights.updateAll(
                                (id, weight) => _percentageMode
                                    ? 1
                                    : _shareWeights[id] ?? 1,
                              );
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _splitRow(
    Member person,
    Map<String, int> amounts,
    Map<String, int> percentages,
  ) {
    final id = person.id;
    final amount = amounts[id] ?? _shareOf(id, amounts, widget.total).round();
    final percentage =
        percentages[id] ?? _shareOf(id, percentages, 10000).round();
    final weight = _percentageMode
        ? (percentage / 100).toStringAsFixed(percentage % 100 == 0 ? 0 : 2)
        : _weights[id]!.toString();
    if (widget.readOnly) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: _EditorRow(
          label: person.name,
          value: formatMoney(amount, widget.currency),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        height: 42,
        child: Row(
          children: [
            Expanded(
              child: Text(
                person.name,
                style: const TextStyle(fontSize: 16, color: _ink),
              ),
            ),
            _InlineNumber(
              key: ValueKey('share-$id-$_percentageMode'),
              width: _percentageMode ? 46 : 26,
              amount: weight,
              suffix: _percentageMode ? '%' : '',
              digits: _percentageMode ? 2 : 0,
              bold: false,
              onChanged: (text) => _setShare(id, text),
            ),
            const SizedBox(width: 8),
            _InlineNumber(
              key: ValueKey('split-amount-$id'),
              width: 57,
              amount: amountInput(amount, widget.currency),
              prefix: currencySymbol(widget.currency),
              digits: currencyDecimals(widget.currency),
              onChanged: (text) => _setAmount(id, text),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplitChip extends StatelessWidget {
  const _SplitChip({
    required this.title,
    required this.content,
    this.selected = false,
    required this.onPressed,
  });
  final String title;
  final String content;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: SizedBox(
      width: 64,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Color(0xFFD1D1D1)),
          ),
          const SizedBox(height: 6),
          Semantics(
            button: true,
            label: title,
            selected: selected,
            child: Material(
              color: Colors.white,
              clipBehavior: Clip.antiAlias,
              shape: CircleBorder(
                side: selected
                    ? const BorderSide(width: 3, color: chipAccent)
                    : BorderSide.none,
              ),
              child: InkWell(
                onTap: onPressed,
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: Center(
                    child: Text(
                      content,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
