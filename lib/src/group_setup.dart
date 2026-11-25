import 'package:flutter/material.dart';

import 'app_ui.dart';
import 'device_picker.dart';
import 'exchange_rates.dart';
import 'ledger.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({
    super.key,
    required this.onCreate,
    required this.onJoin,
    this.onArchived,
  });

  final VoidCallback onCreate;
  final VoidCallback onJoin;
  final VoidCallback? onArchived;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: chipAccent,
    body: LayoutBuilder(
      builder: (context, dimensions) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: dimensions.maxHeight),
          child: Center(
            child: Transform.translate(
              offset: const Offset(0, -11),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Let's go!",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 19),
                  const Text(
                    'Do you want to create a new group\nor join an existing one?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: chipTint,
                      fontSize: 16,
                      height: 1.19,
                    ),
                  ),
                  const SizedBox(height: 49),
                  ChipPill(
                    'New group',
                    onCreate,
                    width: 112,
                    height: 44,
                    fontSize: 15,
                    elevation: 0,
                  ),
                  const SizedBox(height: 8),
                  ChipPill(
                    'Join group',
                    onJoin,
                    width: 112,
                    height: 44,
                    fontSize: 15,
                    elevation: 0,
                  ),
                  if (onArchived != null) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: onArchived,
                      style: TextButton.styleFrom(foregroundColor: Colors.white),
                      child: const Text('Archived groups'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<ExpenseGroup?> createGroup(
  BuildContext context,
  String defaultCurrency,
) => chipPush<ExpenseGroup>(
  context,
  _GroupSetupPage(defaultCurrency: defaultCurrency),
);

class _GroupSetupPage extends StatefulWidget {
  const _GroupSetupPage({required this.defaultCurrency});
  final String defaultCurrency;

  @override
  State<_GroupSetupPage> createState() => _GroupSetupPageState();
}

class _GroupSetupPageState extends State<_GroupSetupPage> {
  final _name = TextEditingController();
  late String _currency = widget.defaultCurrency;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a name')));
      return;
    }
    FocusScope.of(context).unfocus();
    final people = await chipPush<List<Member>>(
      context,
      const PeoplePage(creating: true),
    );
    if (people == null || !mounted) return;
    Navigator.pop(
      context,
      ExpenseGroup(
        id: newId(),
        name: name,
        currency: _currency,
        members: people,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: chipAccent,
    appBar: ChipHeader(back: true, trailing: ChipHeaderAction('NEXT', _next)),
    body: SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 254,
                child: Material(
                  color: chipPaper,
                  elevation: 1,
                  borderRadius: BorderRadius.circular(2),
                  child: TextField(
                    controller: _name,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _next(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: chipInk, fontSize: 18),
                    cursorColor: chipAccent,
                    decoration: const InputDecoration(
                      hintText: 'Name',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: 234,
                child: Column(
                  children: [
                    _SetupRow(
                      label: 'Share online',
                      onTap: () => chipNotice(
                        context,
                        'Online sharing will be available in a future version.',
                      ),
                      trailing: Switch(
                        value: false,
                        inactiveTrackColor: const Color(0x80FFFFFF),
                        onChanged: (_) => chipNotice(
                          context,
                          'Online sharing will be available in a future version.',
                        ),
                      ),
                    ),
                    _SetupRow(
                      label: 'Currency',
                      onTap: () async {
                        final picked = await pickCurrency(context, _currency);
                        if (picked != null && mounted) {
                          setState(() => _currency = picked);
                        }
                      },
                      trailing: Text(
                        '${currencySymbol(_currency)} ($_currency)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SetupRow extends StatelessWidget {
  const _SetupRow({
    required this.label,
    required this.trailing,
    required this.onTap,
  });
  final String label;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.white24)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 127),
              child: trailing,
            ),
          ],
        ),
      ),
    ),
  );
}

class PeoplePage extends StatefulWidget {
  const PeoplePage({
    super.key,
    this.creating = false,
    this.existing = const [],
  });

  final bool creating;
  final List<Member> existing;

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  final _name = TextEditingController();
  final _focus = FocusNode();
  final _added = <Member>[];

  void _create() {
    if (_added.isNotEmpty) {
      Navigator.pop(context, _added);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No persons')));
    }
  }

  Future<void> _contacts() async {
    if (!canPickContacts) {
      await chipNotice(
        context,
        'Contact suggestions are unavailable in this browser.',
      );
      return;
    }
    try {
      final name = await pickContactName();
      if (!mounted || name == null) return;
      setState(() => _name.text = name);
      _add();
    } catch (_) {
      if (mounted) await chipNotice(context, 'Could not open contacts.');
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      if (!widget.creating) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This person needs a name')),
        );
      }
      return;
    }
    if ([
      ...widget.existing,
      ..._added,
    ].any((member) => member.name.toLowerCase() == name.toLowerCase())) {
      chipNotice(
        context,
        'Another person with this name already exists in this group',
        title: 'Duplicate name',
      );
      return;
    }
    final person = Member(newId(), name);
    if (!widget.creating) {
      Navigator.pop(context, [person]);
      return;
    }
    setState(() {
      _added.add(person);
      _name.clear();
    });
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.creating) return _newPersonForm();
    final typed = _name.text.trim();
    return Scaffold(
      backgroundColor: chipAccent,
      appBar: ChipHeader(
        back: true,
        trailing: ChipHeaderAction(
          typed.isNotEmpty ? 'ADD' : 'CREATE',
          typed.isNotEmpty ? _add : _create,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        children: [
          Material(
            color: chipPaper,
            elevation: 1,
            borderRadius: BorderRadius.circular(2),
            child: TextField(
              controller: _name,
              focusNode: _focus,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              style: const TextStyle(fontSize: 16),
              cursorColor: chipAccent,
              decoration: const InputDecoration(
                hintText: 'New person',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _add(),
            ),
          ),
          if (typed.isNotEmpty) ...[
            const SizedBox(height: 7),
            Material(
              color: chipPaper,
              elevation: 1,
              borderRadius: BorderRadius.circular(2),
              child: Column(
                children: [
                  InkWell(
                    onTap: _add,
                    child: Container(
                      alignment: Alignment.centerLeft,
                      height: 52,
                      color: const Color(0xFFEBEBEB),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        typed,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: _contacts,
                    child: Container(
                      alignment: Alignment.centerLeft,
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: const Text(
                        'SUGGEST FROM CONTACTS',
                        style: TextStyle(
                          color: chipAccentDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (_added.isNotEmpty)
            for (final member in _added)
              Container(
                alignment: Alignment.centerLeft,
                height: 52,
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.white24)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  member.name,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              )
          else
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Center(
                child: Text(
                  'Add all participating persons',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _newPersonForm() => Scaffold(
    appBar: ChipHeader(back: true, trailing: ChipHeaderAction('SAVE', _add)),
    body: Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Material(
        color: chipPaper,
        elevation: 1,
        child: SizedBox(
          height: 54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const SizedBox(
                  width: 122,
                  child: Text('Name', style: TextStyle(fontSize: 16)),
                ),
                Expanded(
                  child: TextField(
                    controller: _name,
                    focusNode: _focus,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(fontSize: 16),
                    cursorColor: chipAccent,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.zero,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class JoinPage extends StatelessWidget {
  const JoinPage({super.key});

  @override
  Widget build(BuildContext context) {
    void offline() => chipNotice(
      context,
      'Joining a shared group will be available in a future version.',
    );
    return Scaffold(
      backgroundColor: chipAccent,
      appBar: ChipHeader(
        back: true,
        trailing: ChipHeaderAction('JOIN', offline),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 254,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Material(
                color: chipPaper,
                elevation: 1,
                borderRadius: BorderRadius.circular(2),
                child: TextField(
                  autofocus: true,
                  maxLength: 9,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    hintText: 'Group code',
                    counterText: '',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 16,
                    ),
                  ),
                  onSubmitted: (_) => offline(),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Enter the code for your group',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<String?> editGroupName(BuildContext context, String current) =>
    _editText(
      context,
      title: 'Change name',
      initial: current,
      hint: 'Name',
      action: 'OK',
    );

Future<ExpenseGroup?> convertGroupCurrency(
  BuildContext context,
  ExpenseGroup group,
  String currency,
) async {
  if (group.entries.isEmpty) {
    return group.copyWith(currency: currency);
  }
  var baseRate = defaultRate(group.currency, currency);
  if (baseRate == null) {
    baseRate = await _editText(
      context,
      title: 'Change currency',
      initial: '',
      hint: '1 ${group.currency} in $currency',
      numeric: true,
    );
    if (baseRate == null || !context.mounted) return null;
  }
  final multiplier = double.tryParse(baseRate.replaceAll(',', '.'));
  if (multiplier == null || multiplier <= 0 || !multiplier.isFinite) {
    await chipNotice(context, 'Enter an exchange rate.');
    return null;
  }

  final entries = <LedgerEntry>[];
  for (final entry in group.entries) {
    final previousRate = double.tryParse(entry.exchangeRate) ?? 1;
    final rate =
        defaultRate(entry.currency, currency) ??
        (multiplier * previousRate).toStringAsFixed(12);
    final converted = convertAmount(
      entry.amount,
      entry.currency,
      currency,
      rate,
    );
    if (converted == null || converted == 0) {
      await chipNotice(
        context,
        'This rate could not be applied to every entry.',
      );
      return null;
    }
    entries.add(
      LedgerEntry(
        id: entry.id,
        kind: entry.kind,
        title: entry.title,
        date: entry.date,
        createdAt: entry.createdAt,
        currency: entry.currency,
        amount: entry.amount,
        baseAmount: converted,
        paidBy: entry.paidBy,
        beneficiaries: entry.beneficiaries,
        splitMode: entry.splitMode,
        exchangeRate: rate,
        category: entry.category,
        note: entry.note,
      ),
    );
  }
  return group.copyWith(currency: currency, entries: entries);
}

Future<String?> _editText(
  BuildContext context, {
  required String title,
  required String initial,
  required String hint,
  bool numeric = false,
  String action = 'SAVE',
}) => showDialog<String>(
  context: context,
  builder: (context) => _EditTextDialog(
    title: title,
    initial: initial,
    hint: hint,
    numeric: numeric,
    action: action,
  ),
);

class _EditTextDialog extends StatefulWidget {
  const _EditTextDialog({
    required this.title,
    required this.initial,
    required this.hint,
    required this.numeric,
    required this.action,
  });

  final String title;
  final String initial;
  final String hint;
  final bool numeric;
  final String action;

  @override
  State<_EditTextDialog> createState() => _EditTextDialogState();
}

class _EditTextDialogState extends State<_EditTextDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      textInputAction: TextInputAction.done,
      keyboardType: widget.numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        hintText: widget.hint,
        border: const UnderlineInputBorder(),
      ),
      onSubmitted: (_) => _save(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('CANCEL'),
      ),
      TextButton(onPressed: _save, child: Text(widget.action)),
    ],
  );
}
