part of 'entry_editor.dart';

const _baseCategories = [
  'Accommodation',
  'Entertainment',
  'Groceries',
  'Restaurants',
  'Transport',
];

IconData _categoryIcon(String category) => switch (category) {
  'Accommodation' => Icons.hotel,
  'Entertainment' => Icons.local_activity,
  'Groceries' => Icons.shopping_basket_outlined,
  'Restaurants' => Icons.restaurant,
  'Transport' => Icons.directions_car,
  _ => Icons.shopping_basket_outlined,
};

Future<String?> _chooseCategory(
  BuildContext context,
  ExpenseGroup group,
  String selected, {
  GroupStore? store,
  Future<bool> Function(ExpenseGroup)? save,
}) => Navigator.of(context).push<String>(
  MaterialPageRoute(
    builder: (context) => _CategoryPicker(
      group: group,
      selected: selected,
      store: store,
      save: save,
    ),
  ),
);

class _CategoryPicker extends StatefulWidget {
  const _CategoryPicker({
    required this.group,
    required this.selected,
    this.store,
    this.save,
  });
  final ExpenseGroup group;
  final String selected;
  final GroupStore? store;
  final Future<bool> Function(ExpenseGroup)? save;

  @override
  State<_CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<_CategoryPicker> {
  bool _editing = false;
  late ExpenseGroup _draft = widget.group;

  ExpenseGroup? get _current =>
      widget.store == null ? _draft : widget.store!.byId(widget.group.id);
  List<String> get _custom => _current?.categories ?? const [];

  Future<void> _persist(ExpenseGroup group, Iterable<String> categories) async {
    final updated = group.copyWith(categories: categories);
    final save = widget.save;
    if (save == null) {
      setState(() => _draft = updated);
    } else {
      await save(updated);
    }
  }

  Future<void> _add() async {
    final result = await showDialog<String>(
      context: context,
      barrierColor: _dialogScrim,
      builder: (context) =>
          _CategoryNameDialog(names: [..._baseCategories, ..._custom]),
    );
    if (!mounted || result == null) return;
    final group = _current;
    if (group == null ||
        group.categories.any(
          (name) => name.toLowerCase() == result.toLowerCase(),
        )) {
      return;
    }
    await _persist(group, [...group.categories, result]);
  }

  Future<void> _remove(String category) async {
    if (_current?.entries.any((entry) => entry.category == category) == true) {
      await chipNotice(
        context,
        'There still exist expenses which are assigned to this category',
        title: 'Category In Use',
      );
      return;
    }
    final result = await showDialog<bool>(
      context: context,
      barrierColor: _dialogScrim,
      builder: (context) => _EditorDialog(
        width: 340,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 12, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Delete $category?',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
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
    if (mounted && result == true) {
      final group = _current;
      if (group == null) return;
      if (group.entries.any((entry) => entry.category == category)) {
        await chipNotice(
          context,
          'There still exist expenses which are assigned to this category',
          title: 'Category In Use',
        );
        return;
      }
      await _persist(
        group,
        group.categories.where((value) => value != category),
      );
    }
  }

  @override
  Widget build(BuildContext context) => switch (widget.store) {
    final store? => ListenableBuilder(
      listenable: store,
      builder: (context, _) => _buildPicker(),
    ),
    _ => _buildPicker(),
  };

  Widget _buildPicker() {
    final items =
        [
          if (!_editing) ..._baseCategories,
          ..._custom,
          if (!_editing &&
              widget.selected.isNotEmpty &&
              !_baseCategories.contains(widget.selected) &&
              !_custom.contains(widget.selected))
            widget.selected,
        ]..sort(
          (first, second) =>
              first.toLowerCase().compareTo(second.toLowerCase()),
        );
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: chipAccent,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
        actions: [
          _DialogAction(
            _editing ? 'DONE' : 'EDIT',
            color: Colors.white,
            onPressed: () => setState(() => _editing = !_editing),
          ),
          const SizedBox(width: 5),
        ],
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.only(top: items.isEmpty ? 0 : 28, bottom: 20),
        children: [
          if (items.isNotEmpty)
            _EditorBlock(
              children: [
                for (final category in items)
                  _EditorRow(
                    label: category,
                    trailing: _editing
                        ? IconButton(
                            tooltip: 'Delete $category',
                            onPressed: () => _remove(category),
                            icon: const Icon(
                              Icons.delete,
                              color: Color(0xFF9E9E9E),
                              size: 20,
                            ),
                          )
                        : category == widget.selected
                        ? const Icon(Icons.check, color: chipAccent)
                        : null,
                    onTap: _editing
                        ? null
                        : () => Navigator.of(context).pop(category),
                  ),
              ],
            ),
          if (!_editing && widget.selected.isNotEmpty) ...[
            const SizedBox(height: 22),
            _EditorBlock(
              children: [
                _EditorRow(
                  label: 'None',
                  onTap: () => Navigator.of(context).pop(''),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Center(
            child: _MoreButton(label: 'Add category', onPressed: _add),
          ),
        ],
      ),
    );
  }
}

class _CategoryNameDialog extends StatefulWidget {
  const _CategoryNameDialog({required this.names});
  final List<String> names;

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a category name.');
    } else if (widget.names.any(
      (value) => value.toLowerCase() == name.toLowerCase(),
    )) {
      setState(() => _error = 'This category already exists.');
    } else {
      Navigator.of(context).pop(name);
    }
  }

  @override
  Widget build(BuildContext context) => _EditorDialog(
    width: 340,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 12, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add category',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: _ink,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 14, right: 16, bottom: 8),
            child: TextField(
              controller: _name,
              cursorColor: chipAccent,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              autofocus: true,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                errorText: _error,
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: chipAccent, width: 2),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _DialogAction(
                'CANCEL',
                onPressed: () => Navigator.of(context).pop(),
              ),
              _DialogAction('ADD', onPressed: _submit),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<DateTime?> _chooseDate(BuildContext context, DateTime selected) =>
    showDialog<DateTime>(
      context: context,
      barrierColor: _dialogScrim,
      builder: (context) => _EntryCalendar(initial: selected),
    );

class _EntryCalendar extends StatefulWidget {
  const _EntryCalendar({required this.initial});
  final DateTime initial;

  @override
  State<_EntryCalendar> createState() => _EntryCalendarState();
}

class _EntryCalendarState extends State<_EntryCalendar> {
  late var _selected = widget.initial;
  late var _month = DateTime(widget.initial.year, widget.initial.month);
  bool _pickYear = false;
  final _first = DateTime(1900);
  final _last = DateTime(DateTime.now().year + 100, 12, 31);

  void _shiftMonth(int direction) {
    setState(() => _month = DateTime(_month.year, _month.month + direction));
  }

  @override
  Widget build(BuildContext context) => _EditorDialog(
    width: 288,
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            height: 93,
            color: chipAccent,
            padding: const EdgeInsets.fromLTRB(24, 12, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => setState(() => _pickYear = true),
                  child: Text(
                    '${_selected.year}',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 16,
                      color: _pickYear ? Colors.white : chipTint,
                    ),
                  ),
                ),
                Flexible(
                  child: InkWell(
                    onTap: () => setState(() => _pickYear = false),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: Text(
                        DateFormat('EEE, MMM d', 'en_US').format(_selected),
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w500,
                          color: _pickYear ? chipTint : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 344,
            child: _pickYear
                ? YearPicker(
                    firstDate: _first,
                    lastDate: _last,
                    selectedDate: _selected,
                    onChanged: (year) => setState(() {
                      final days = DateUtils.getDaysInMonth(
                        year.year,
                        _selected.month,
                      );
                      _selected = DateTime(
                        year.year,
                        _selected.month,
                        _selected.day.clamp(1, days),
                      );
                      _month = DateTime(_selected.year, _selected.month);
                      _pickYear = false;
                    }),
                  )
                : _buildMonth(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                alignment: WrapAlignment.end,
                children: [
                  _DialogAction(
                    'CANCEL',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  _DialogAction(
                    'OK',
                    onPressed: () => Navigator.of(context).pop(_selected),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildMonth() {
    final offset = _month.weekday % 7;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: [
          SizedBox(
            height: 63,
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: _month.isAfter(_first)
                      ? () => _shiftMonth(-1)
                      : null,
                  icon: const Icon(Icons.chevron_left, size: 22),
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM('en_US').format(_month),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      color: _ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: _month.isBefore(DateTime(_last.year, _last.month))
                      ? () => _shiftMonth(1)
                      : null,
                  icon: const Icon(Icons.chevron_right, size: 22),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 34,
            child: Row(
              children: [
                for (final text in ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
                  Expanded(
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (var week = 0; week < 6; week++)
            SizedBox(
              height: 40,
              child: Row(
                children: [
                  for (var weekday = 0; weekday < 7; weekday++)
                    Expanded(
                      child: _buildDay(week * 7 + weekday - offset + 1, days),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDay(int day, int days) {
    if (day < 1 || day > days) return const SizedBox.shrink();
    final date = DateTime(_month.year, _month.month, day);
    final selected = DateUtils.isSameDay(date, _selected);
    final today = DateUtils.isSameDay(date, DateTime.now());
    return Semantics(
      label: DateFormat.yMMMMEEEEd('en_US').format(date),
      selected: selected,
      button: true,
      child: Material(
        color: selected ? chipAccent : Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => setState(() => _selected = date),
          child: Center(
            child: Text(
              '$day',
              style: TextStyle(
                fontSize: 12,
                color: selected ? Colors.white : (today ? chipAccent : _ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<String?> _exchangeRate(
  BuildContext context, {
  required String source,
  required String group,
  required String initial,
}) => showDialog<String>(
  context: context,
  barrierColor: _dialogScrim,
  builder: (context) =>
      _RateDialog(source: source, group: group, initial: initial),
);

class _RateDialog extends StatefulWidget {
  const _RateDialog({
    required this.source,
    required this.group,
    required this.initial,
  });
  final String source;
  final String group;
  final String initial;

  @override
  State<_RateDialog> createState() => _RateDialogState();
}

class _RateDialogState extends State<_RateDialog> {
  late final _rate = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  void _save() {
    final rate = _rate.text.trim().replaceAll(',', '.');
    if (convertAmount(1, widget.source, widget.group, rate) == null) {
      setState(() => _error = 'Enter a valid exchange rate.');
    } else {
      Navigator.of(context).pop(rate);
    }
  }

  @override
  Widget build(BuildContext context) => _EditorDialog(
    width: 340,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 12, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Exchange rate',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: _ink,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 14, right: 16, bottom: 8),
            child: TextField(
              controller: _rate,
              autofocus: true,
              cursorColor: chipAccent,
              inputFormatters: [_decimalFormatter(12)],
              textInputAction: TextInputAction.done,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                prefixText: '1 ${widget.source} = ',
                suffixText: ' ${widget.group}',
                errorText: _error,
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: chipAccent, width: 2),
                ),
              ),
              onSubmitted: (_) => _save(),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _DialogAction(
                'CANCEL',
                onPressed: () => Navigator.of(context).pop(),
              ),
              _DialogAction('OK', onPressed: _save),
            ],
          ),
        ],
      ),
    ),
  );
}
