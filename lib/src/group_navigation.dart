import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'group_store.dart';
import 'group_workspace.dart';
import 'ledger.dart';

class GroupsDrawer extends StatefulWidget {
  const GroupsDrawer({
    super.key,
    required this.store,
    required this.onSelect,
    required this.onReorder,
    required this.onArchive,
    required this.onArchived,
    required this.onNew,
  });

  final GroupStore store;
  final ValueChanged<String> onSelect;
  final void Function(int, int) onReorder;
  final ValueChanged<ExpenseGroup> onArchive;
  final VoidCallback onArchived;
  final VoidCallback onNew;

  @override
  State<GroupsDrawer> createState() => _GroupsDrawerState();
}

class _GroupsDrawerState extends State<GroupsDrawer> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return Drawer(
      width: 264,
      elevation: 16,
      backgroundColor: chipPaper,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Stack(
                  children: [
                    Material(
                      color: chipAccent,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 92,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                left: 24,
                                right: 8,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Groups',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (_editing)
                                    ChipHeaderAction(
                                      'DONE',
                                      () => setState(() => _editing = false),
                                    )
                                  else
                                    IconButton(
                                      tooltip: 'Edit groups',
                                      onPressed: () =>
                                          setState(() => _editing = true),
                                      color: Colors.white,
                                      icon: const Icon(Icons.edit, size: 18),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          ReorderableListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            buildDefaultDragHandles: false,
                            itemCount: store.groups.length,
                            onReorderItem: widget.onReorder,
                            itemBuilder: (context, index) {
                              final group = store.groups[index];
                              return Material(
                                key: ValueKey(group.id),
                                color: group.id == store.active?.id && !_editing
                                    ? chipAccentSelected
                                    : chipAccent,
                                child: InkWell(
                                  onTap: _editing
                                      ? null
                                      : () => widget.onSelect(group.id),
                                  child: SizedBox(
                                    height: 51,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        left: 24,
                                        right: 12,
                                      ),
                                      child: Row(
                                        children: [
                                          if (group.photo != null) ...[
                                            ClipOval(
                                              child: Image.memory(
                                                Uri.parse(
                                                  group.photo!,
                                                ).data!.contentAsBytes(),
                                                width: 29,
                                                height: 29,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                          ],
                                          Expanded(
                                            child: Text(
                                              group.name,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          if (_editing) ...[
                                            IconButton(
                                              tooltip: 'Archive ${group.name}',
                                              icon: const Icon(
                                                Icons.archive_outlined,
                                                size: 19,
                                                color: Colors.white,
                                              ),
                                              onPressed: () =>
                                                  widget.onArchive(group),
                                            ),
                                            ReorderableDragStartListener(
                                              index: index,
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                ),
                                                child: Icon(
                                                  Icons.drag_handle,
                                                  color: Colors.white,
                                                  size: 19,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 57),
                        ],
                      ),
                    ),
                  ],
                ),
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: FloatingActionButton(
                            heroTag: null,
                            tooltip: 'New or import group',
                            onPressed: widget.onNew,
                            elevation: 3,
                            backgroundColor: chipPaper,
                            foregroundColor: chipAccent,
                            child: const Icon(Icons.add, size: 24),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (store.archivedGroups.isNotEmpty)
                        _DrawerLink(
                          icon: Icons.archive_outlined,
                          label: 'Archived groups',
                          onTap: () {
                            Navigator.pop(context);
                            widget.onArchived();
                          },
                        ),
                      _DrawerLink(
                        icon: Icons.send,
                        label: 'Feedback',
                        onTap: () => chipNotice(
                          context,
                          'Feedback will be available in a future version.',
                          title: 'Feedback',
                        ),
                      ),
                      _DrawerLink(
                        icon: Icons.info,
                        label: 'About ChipIn',
                        onTap: () => chipNotice(
                          context,
                          'ChipIn · 0.1.0',
                          title: 'About ChipIn',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => chipNotice(
              context,
              'ChipIn stores your groups, people, photos, expenses and payments in this browser.',
              title: 'Privacy Policy',
            ),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF9E9E9E),
            ),
            child: const Text(
              '0.1.0 – Privacy Policy',
              style: TextStyle(fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerLink extends StatelessWidget {
  const _DrawerLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox(
      height: 44,
      child: Row(
        children: [
          const SizedBox(width: 24),
          Icon(icon, size: 20, color: const Color(0xFFABABAB)),
          const SizedBox(width: 34),
          Text(label, style: const TextStyle(fontSize: 14)),
        ],
      ),
    ),
  );
}

Future<T?> showActions<T>(
  BuildContext context,
  List<({T value, IconData icon, String label})> actions,
) => showModalBottomSheet<T>(
  context: context,
  backgroundColor: chipPaper,
  barrierColor: const Color(0x99000000),
  constraints: const BoxConstraints(maxWidth: 540),
  builder: (context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final action in actions)
          InkWell(
            onTap: () => Navigator.pop(context, action.value),
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Icon(action.icon, color: chipMuted, size: 23),
                  const SizedBox(width: 34),
                  Text(action.label, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
      ],
    ),
  ),
);

Future<void> openSuggestedPayments(
  BuildContext context, {
  required GroupStore store,
  required String groupId,
  required Future<bool> Function(ExpenseGroup) save,
}) async {
  await chipPush<void>(
    context,
    _SuggestedPayments(store: store, groupId: groupId, save: save),
  );
}

class _SuggestedPayments extends StatefulWidget {
  const _SuggestedPayments({
    required this.store,
    required this.groupId,
    required this.save,
  });
  final GroupStore store;
  final String groupId;
  final Future<bool> Function(ExpenseGroup) save;

  @override
  State<_SuggestedPayments> createState() => _SuggestedPaymentsState();
}

class _SuggestedPaymentsState extends State<_SuggestedPayments> {
  final _checked = <(String, String)>{};

  Future<void> _save(ExpenseGroup group, List<Settlement> payments) async {
    final date = DateTime.now();
    final entries = [
      ...group.entries,
      for (final payment in payments)
        if (_checked.contains((payment.from, payment.to)))
          LedgerEntry(
            id: newId(),
            kind: EntryKind.payment,
            title: '',
            date: date,
            createdAt: date,
            currency: group.currency,
            amount: payment.amount,
            baseAmount: payment.amount,
            paidBy: {payment.from: payment.amount},
            beneficiaries: {payment.to: payment.amount},
          ),
    ];
    if (await widget.save(group.copyWith(entries: entries)) && mounted) {
      setState(_checked.clear);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const ChipHeader(back: true),
    body: ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final group = widget.store.byId(widget.groupId);
        if (group == null) return const SizedBox.shrink();
        final payments = GroupTotals(group).settlements
          ..sort(
            (a, b) => group.nameOf(a.from).compareTo(group.nameOf(b.from)),
          );
        if (payments.isEmpty) {
          return Center(
            child: Transform.translate(
              offset: const Offset(0, -28),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 34,
                    foregroundColor: chipAccent,
                    backgroundColor: chipPaper,
                    child: ChipLineIcon(ChipLineGlyph.arrow),
                  ),
                  SizedBox(height: 17),
                  Text(
                    'No payments',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(8),
          children: [
            for (final payment in payments)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                child: Material(
                  elevation: 1.4,
                  color: chipPaper,
                  borderRadius: BorderRadius.circular(2),
                  child: InkWell(
                    onTap: () => setState(() {
                      final key = (payment.from, payment.to);
                      if (!_checked.add(key)) _checked.remove(key);
                    }),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
                      child: Row(
                        children: [
                          IgnorePointer(
                            child: Checkbox(
                              activeColor: chipAccent,
                              side: const BorderSide(
                                color: chipAccent,
                                width: 2,
                              ),
                              value: _checked.contains((
                                payment.from,
                                payment.to,
                              )),
                              onChanged: (_) {},
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: _NameText(
                                        'From',
                                        group.nameOf(payment.from),
                                      ),
                                    ),
                                    Text(
                                      formatMoney(
                                        payment.amount,
                                        group.currency,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                _NameText('To', group.nameOf(payment.to)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (payments.any(
              (payment) => _checked.contains((payment.from, payment.to)),
            ))
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Center(
                  child: ChipPill(
                    'Save payments',
                    () => _save(group, payments),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _NameText extends StatelessWidget {
  const _NameText(this.prefix, this.name);
  final String prefix;
  final String name;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: '$prefix '),
        TextSpan(
          text: name,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    ),
    style: const TextStyle(fontSize: 16),
    overflow: TextOverflow.ellipsis,
  );
}

Future<void> openPerson(
  BuildContext context, {
  required GroupStore store,
  required String groupId,
  required String memberId,
  required Future<bool> Function(ExpenseGroup) save,
  required void Function(BuildContext, LedgerEntry) onEntry,
}) async {
  await chipPush<void>(
    context,
    _PersonPage(
      store: store,
      groupId: groupId,
      memberId: memberId,
      save: save,
      onEntry: onEntry,
    ),
  );
}

class _PersonPage extends StatefulWidget {
  const _PersonPage({
    required this.store,
    required this.groupId,
    required this.memberId,
    required this.save,
    required this.onEntry,
  });

  final GroupStore store;
  final String groupId;
  final String memberId;
  final Future<bool> Function(ExpenseGroup) save;
  final void Function(BuildContext, LedgerEntry) onEntry;

  @override
  State<_PersonPage> createState() => _PersonPageState();
}

class _PersonPageState extends State<_PersonPage> {
  final _name = TextEditingController();
  bool _editing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _delete(ExpenseGroup group) async {
    final accepted = await chipConfirm(
      context,
      title: 'Delete person?',
      message: '',
      action: 'DELETE',
    );
    if (!accepted || !mounted) return;
    final current = widget.store.byId(group.id);
    if (current == null) return;
    if (current.usesMember(widget.memberId)) {
      await chipNotice(
        context,
        'Remove this person from those entries to proceed',
        title: 'Person connected with entries',
      );
      return;
    }
    if (await widget.save(
      current.copyWith(
        members: current.members.where(
          (member) => member.id != widget.memberId,
        ),
      ),
    )) {
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _edit(ExpenseGroup group, Member member) async {
    if (!_editing) {
      setState(() {
        _name.text = member.name;
        _editing = true;
      });
      return;
    }
    final updated = _name.text.trim();
    if (updated.isEmpty) return;
    if (group.members.any(
      (person) =>
          person.id != member.id &&
          person.name.toLowerCase() == updated.toLowerCase(),
    )) {
      chipNotice(
        context,
        'Another person with this name already exists in this group',
        title: 'Duplicate name',
      );
      return;
    }
    final members = group.members.map(
      (person) => person.id == member.id ? Member(member.id, updated) : person,
    );
    if (await widget.save(group.copyWith(members: members)) && mounted) {
      setState(() => _editing = false);
    }
  }

  void _showEntries(ExpenseGroup group, Iterable<LedgerEntry> entries) {
    chipPush<void>(
      context,
      ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final current = widget.store.byId(group.id) ?? group;
          final ids = entries.map((entry) => entry.id).toSet();
          return Scaffold(
            appBar: const ChipHeader(back: true),
            body: EntryList(
              group: current,
              filtered: current.entries.where(
                (entry) => ids.contains(entry.id),
              ),
              onTap: (entry) => widget.onEntry(context, entry),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) {
      final group = widget.store.byId(widget.groupId);
      final member = group?.members
          .where((person) => person.id == widget.memberId)
          .firstOrNull;
      if (group == null || member == null) {
        return const Scaffold(appBar: ChipHeader(back: true));
      }
      final balance = GroupTotals(group).balances[member.id]!;
      final expenses = group.entries.where(
        (entry) =>
            entry.kind == EntryKind.expense &&
            entry.paidBy.containsKey(member.id),
      );
      final payments = group.entries.where(
        (entry) =>
            entry.kind == EntryKind.payment &&
            entry.paidBy.containsKey(member.id),
      );
      final benefits = group.entries.where(
        (entry) => entry.beneficiaries.containsKey(member.id),
      );
      return Scaffold(
        appBar: ChipHeader(
          back: true,
          trailing: ChipHeaderAction(
            _editing ? 'DONE' : 'EDIT',
            () => _edit(group, member),
          ),
        ),
        body: ListView(
          children: [
            Container(
              height: 77,
              color: chipAccent,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: chipPaper,
                    foregroundColor: chipAccent,
                    child: ChipLineIcon(ChipLineGlyph.person),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _editing
                        ? TextField(
                            controller: _name,
                            autofocus: true,
                            cursorColor: Colors.white,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                            ),
                            decoration: const InputDecoration(hintText: 'Name'),
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _edit(group, member),
                          )
                        : Text(
                            member.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            if (_editing)
              Center(
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: chipPaper,
                    foregroundColor: const Color(0xFFE53935),
                    elevation: 1,
                    minimumSize: const Size(88, 42),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => _delete(group),
                  child: const Text('Delete'),
                ),
              )
            else ...[
              _PersonRow('Balance', formatMoney(balance, group.currency)),
              const SizedBox(height: 22),
              _PersonRow(
                'Expenses',
                '${expenses.length}',
                onTap: () => _showEntries(group, expenses),
              ),
              _PersonRow(
                'Payments',
                '${payments.length}',
                onTap: () => _showEntries(group, payments),
              ),
              const SizedBox(height: 22),
              _PersonRow(
                'Benefits from',
                '${benefits.length}',
                onTap: () => _showEntries(group, benefits),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class _PersonRow extends StatelessWidget {
  const _PersonRow(this.label, this.value, {this.onTap});
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: chipPaper,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF0EDF4))),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 16)),
            Text(value, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    ),
  );
}
