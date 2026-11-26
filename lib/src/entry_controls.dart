part of 'entry_editor.dart';

const _multiple = '_multiple';
const _dialogScrim = Color(0x99000000);

int _sum(Iterable<int> amounts) => amounts.fold(0, (a, b) => a + b);
int _sumExceptFirst(Map<String, int> amounts) => _sum(amounts.values.skip(1));

TextInputFormatter _decimalFormatter(int digits) =>
    TextInputFormatter.withFunction((previous, next) {
      final pattern = digits == 0
          ? RegExp(r'^\d*$')
          : RegExp('^\\d*(?:[.,]\\d{0,$digits})?\$');
      return pattern.hasMatch(next.text) ? next : previous;
    });

class _EditorBlock extends StatelessWidget {
  const _EditorBlock({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 1,
    shadowColor: const Color(0x26000000),
    child: Column(
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const Divider(height: 0, thickness: .5, color: _line),
          child,
        ],
      ],
    ),
  );
}

class _EditorRow extends StatelessWidget {
  const _EditorRow({
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
    this.emphasized = false,
  });

  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, color: _ink),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child:
                    trailing ??
                    Text(
                      value ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: emphasized ? FontWeight.w500 : null,
                        color: _ink,
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MoreButton extends StatelessWidget {
  const _MoreButton({
    this.label = 'More',
    this.foreground = chipAccent,
    required this.onPressed,
  });
  final String label;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: foreground,
      shadowColor: const Color(0x55000000),
      surfaceTintColor: Colors.white,
      elevation: 2,
      minimumSize: const Size(88, 42),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    ),
    child: Text(label),
  );
}

class _DialogAction extends StatelessWidget {
  const _DialogAction(
    this.label, {
    required this.onPressed,
    this.color = chipAccent,
  });
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: color,
      minimumSize: const Size(60, 48),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: const RoundedRectangleBorder(),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    ),
    child: Text(label),
  );
}

class _EditorDialog extends StatelessWidget {
  const _EditorDialog({required this.child, this.width = 272});
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.white,
    elevation: 24,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
    insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    constraints: BoxConstraints(maxWidth: width),
    child: SizedBox(width: width, child: child),
  );
}

Future<String?> _pickPerson(
  BuildContext context,
  Iterable<Member> people, {
  bool allowMultiple = false,
  bool wide = false,
}) => showDialog<String>(
  context: context,
  barrierColor: _dialogScrim,
  builder: (context) => _EditorDialog(
    width: wide ? 342 : 272,
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final person in people)
            _PersonOption(
              label: person.name,
              height: wide ? 48 : 44,
              onTap: () => Navigator.of(context).pop(person.id),
            ),
          if (allowMultiple)
            _PersonOption(
              label: 'Multiple',
              onTap: () => Navigator.of(context).pop(_multiple),
            ),
        ],
      ),
    ),
  ),
);

class _PersonOption extends StatelessWidget {
  const _PersonOption({
    required this.label,
    required this.onTap,
    this.height = 44,
  });
  final String label;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      height: height,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 16, color: _ink),
      ),
    ),
  );
}

Future<Map<String, int>?> _pickContributions(
  BuildContext context, {
  required List<Member> people,
  required Map<String, int> existing,
  required String currency,
  required int total,
}) => showDialog<Map<String, int>>(
  context: context,
  barrierColor: _dialogScrim,
  builder: (context) => _ContributionsDialog(
    people: people,
    existing: existing,
    currency: currency,
    total: total,
  ),
);

class _ContributionsDialog extends StatefulWidget {
  const _ContributionsDialog({
    required this.people,
    required this.existing,
    required this.currency,
    required this.total,
  });
  final List<Member> people;
  final Map<String, int> existing;
  final String currency;
  final int total;

  @override
  State<_ContributionsDialog> createState() => _ContributionsDialogState();
}

class _ContributionsDialogState extends State<_ContributionsDialog> {
  late final _selected = Map<String, int>.of(widget.existing);
  String? _error;

  void _toggle(Member person) {
    setState(() {
      _error = null;
      if (_selected.containsKey(person.id)) {
        _selected.remove(person.id);
      } else {
        _selected[person.id] = 0;
      }
    });
  }

  void _submit() {
    if (_selected.isEmpty) {
      setState(() => _error = 'Select who paid.');
      return;
    }
    final remaining = widget.total - _sumExceptFirst(_selected);
    if (remaining < 0) {
      setState(() => _error = 'The amounts paid exceed the total amount.');
      return;
    }
    _selected[_selected.keys.first] = remaining;
    Navigator.of(context).pop(Map<String, int>.of(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final inputIds = [
      for (final person in widget.people)
        if (_selected.containsKey(person.id) &&
            _selected.keys.first != person.id)
          person.id,
    ];
    return _EditorDialog(
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final person in widget.people)
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Checkbox(
                          value: _selected.containsKey(person.id),
                          activeColor: chipAccent,
                          side: const BorderSide(color: chipAccent, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2),
                          ),
                          onChanged: (_) => _toggle(person),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: InkWell(
                          onTap: () => _toggle(person),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              person.name,
                              style: const TextStyle(fontSize: 16, color: _ink),
                            ),
                          ),
                        ),
                      ),
                      if (_selected.containsKey(person.id))
                        Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: _selected.keys.first == person.id
                              ? const _UnderlinedText(
                                  'Remainder',
                                  color: Color(0xFFBDBDBD),
                                )
                              : _InlineNumber(
                                  key: ValueKey(person.id),
                                  order: inputIds.indexOf(person.id),
                                  onDone: inputIds.last == person.id
                                      ? _submit
                                      : null,
                                  amount: amountInput(
                                    _selected[person.id]!,
                                    widget.currency,
                                  ),
                                  prefix: currencySymbol(widget.currency),
                                  digits: currencyDecimals(widget.currency),
                                  onChanged: (value) => _selected[person.id] =
                                      parseAmount(value, widget.currency) ?? 0,
                                ),
                        ),
                    ],
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFB3261E)),
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: _DialogAction('DONE', onPressed: _submit),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnderlinedText extends StatelessWidget {
  const _UnderlinedText(this.value, {required this.color});
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(bottom: 2),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0xFF9E9E9E))),
    ),
    child: Text(value, style: TextStyle(fontSize: 16, color: color)),
  );
}

class _InlineNumber extends StatefulWidget {
  const _InlineNumber({
    super.key,
    required this.order,
    this.onDone,
    required this.amount,
    required this.onChanged,
    this.width = 64,
    this.prefix = '',
    this.suffix = '',
    this.digits = 0,
    this.bold = true,
  });

  final String amount;
  final int order;
  final VoidCallback? onDone;
  final ValueChanged<String> onChanged;
  final double width;
  final String prefix;
  final String suffix;
  final int digits;
  final bool bold;

  @override
  State<_InlineNumber> createState() => _InlineNumberState();
}

class _InlineNumberState extends State<_InlineNumber> {
  late final _editor = TextEditingController(text: widget.amount);
  final _focus = FocusNode();

  @override
  void didUpdateWidget(covariant _InlineNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && oldWidget.amount != widget.amount) {
      _editor.text = widget.amount;
    }
  }

  @override
  void dispose() {
    _editor.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FocusTraversalOrder(
    order: NumericFocusOrder(widget.order.toDouble()),
    child: SizedBox(
      width: widget.width,
      child: TextField(
        controller: _editor,
        focusNode: _focus,
        textAlign: TextAlign.right,
        onTap: () => _editor.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _editor.text.length,
        ),
        inputFormatters: [_decimalFormatter(widget.digits)],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: widget.onDone == null
            ? TextInputAction.next
            : TextInputAction.done,
        onEditingComplete: widget.onDone,
        cursorColor: chipAccent,
        style: TextStyle(
          fontSize: 16,
          color: _ink,
          fontWeight: widget.bold ? FontWeight.w500 : null,
        ),
        decoration: InputDecoration(
          prefixText: widget.prefix,
          suffixText: widget.suffix,
          prefixStyle: TextStyle(
            fontSize: 16,
            color: _ink,
            fontWeight: widget.bold ? FontWeight.w500 : null,
          ),
          isDense: true,
          contentPadding: const EdgeInsets.only(bottom: 2),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF9E9E9E)),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: chipAccent, width: 2),
          ),
        ),
        onChanged: widget.onChanged,
      ),
    ),
  );
}
