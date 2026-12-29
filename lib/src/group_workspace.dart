import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'ledger.dart';

enum GroupTab { overview, expenses }

enum GroupAction {
  expense,
  scanReceipt,
  payment,
  person,
  settle,
  share,
  expenditure,
  history,
  photo,
  rename,
  currency,
  archive,
}

class GroupWorkspace extends StatefulWidget {
  const GroupWorkspace({
    super.key,
    required this.group,
    required this.drawer,
    required this.onAction,
    required this.onEntry,
    required this.onPerson,
  });

  final ExpenseGroup group;
  final Widget drawer;
  final ValueChanged<GroupAction> onAction;
  final ValueChanged<LedgerEntry> onEntry;
  final ValueChanged<Member> onPerson;

  @override
  State<GroupWorkspace> createState() => _GroupWorkspaceState();
}

class _GroupWorkspaceState extends State<GroupWorkspace> {
  final _scaffold = GlobalKey<ScaffoldState>();
  GroupTab _tab = GroupTab.overview;
  bool _showAdd = false;
  double _drag = 0;

  void _select(GroupTab tab) => setState(() => _tab = tab);

  void _start(GroupAction action) {
    setState(() => _showAdd = false);
    widget.onAction(action);
  }

  void _finishSwipe() {
    if (_drag.abs() <= 48) return;
    switch ((_tab, _drag > 0)) {
      case (GroupTab.overview, true):
        _scaffold.currentState?.openDrawer();
      case (GroupTab.expenses, false):
        _scaffold.currentState?.openEndDrawer();
      case (GroupTab.overview, false):
        _select(GroupTab.expenses);
      case (GroupTab.expenses, true):
        _select(GroupTab.overview);
    }
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final settings = [
      (GroupAction.expenditure, Icons.bar_chart, 'Total expenditure'),
      (
        GroupAction.photo,
        Icons.photo_outlined,
        group.photo == null ? 'Add group photo' : 'Change photo',
      ),
      (GroupAction.history, Icons.history, 'Group history'),
      (GroupAction.rename, Icons.edit_outlined, 'Change name'),
      (GroupAction.currency, Icons.currency_exchange, 'Change currency'),
      (GroupAction.share, Icons.ios_share, 'Export group'),
      (GroupAction.archive, Icons.archive_outlined, 'Archive group'),
    ];
    return Scaffold(
      key: _scaffold,
      drawer: widget.drawer,
      drawerEnableOpenDragGesture: false,
      endDrawerEnableOpenDragGesture: false,
      endDrawer: Drawer(
        backgroundColor: chipPaper,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              ListTile(
                title: Text(
                  'Group settings',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                trailing: IconButton(
                  tooltip: 'Close group settings',
                  onPressed: () => _scaffold.currentState?.closeEndDrawer(),
                  icon: const Icon(Icons.close),
                ),
              ),
              const Divider(),
              for (final (action, icon, label) in settings)
                ListTile(
                  leading: Icon(icon, color: chipAccent),
                  title: Text(label),
                  onTap: () {
                    _scaffold.currentState?.closeEndDrawer();
                    _start(action);
                  },
                ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              ChipHeader(
                title: group.name,
                leading: ChipHeaderIcon(
                  icon: Icons.menu,
                  label: 'Groups',
                  onPressed: () => _scaffold.currentState?.openDrawer(),
                ),
                trailing: PopupMenuButton<GroupAction>(
                  tooltip: 'More options',
                  icon: const Icon(Icons.more_vert, size: 22),
                  iconColor: Colors.white,
                  position: PopupMenuPosition.under,
                  offset: const Offset(-4, -52),
                  onSelected: _start,
                  itemBuilder: (_) => [
                    for (final (action, _, label) in settings)
                      PopupMenuItem(value: action, child: Text(label)),
                  ],
                ),
              ),
              Material(
                color: chipAccent,
                child: SizedBox(
                  height: 49,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _GroupTab(
                        label: 'Overview',
                        selected: _tab == GroupTab.overview,
                        onPressed: () => _select(GroupTab.overview),
                      ),
                      _GroupTab(
                        label: 'Expenses',
                        selected: _tab == GroupTab.expenses,
                        onPressed: () => _select(GroupTab.expenses),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (_) => _drag = 0,
                  onHorizontalDragUpdate: (details) =>
                      _drag += details.delta.dx,
                  onHorizontalDragEnd: (_) => _finishSwipe(),
                  child: _tab == GroupTab.overview
                      ? _Overview(
                          group: group,
                          onAction: widget.onAction,
                          onPerson: widget.onPerson,
                        )
                      : EntryList(group: group, onTap: widget.onEntry),
                ),
              ),
            ],
          ),
          if (_showAdd)
            Positioned.fill(
              child: Semantics(
                label: 'Close add menu',
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _showAdd = false),
                  child: const ColoredBox(color: Color(0xF1F5F3F8)),
                ),
              ),
            ),
          if (_showAdd)
            Positioned(
              right: 16,
              bottom: 94,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _AddAction(
                    label: 'Scan receipt',
                    subtitle: 'Highlight items from a photo',
                    icon: ChipLineGlyph.receipt,
                    onPressed: () => _start(GroupAction.scanReceipt),
                  ),
                  const SizedBox(height: 18),
                  _AddAction(
                    label: 'New expense',
                    subtitle: 'A purchase made for the group',
                    icon: ChipLineGlyph.basket,
                    onPressed: () => _start(GroupAction.expense),
                  ),
                  const SizedBox(height: 18),
                  _AddAction(
                    label: 'New payment',
                    subtitle: 'A payment within the group',
                    icon: ChipLineGlyph.arrow,
                    onPressed: () => _start(GroupAction.payment),
                  ),
                  const SizedBox(height: 18),
                  _AddAction(
                    label: 'New person',
                    subtitle: 'Somebody to split costs with',
                    icon: ChipLineGlyph.person,
                    onPressed: () => _start(GroupAction.person),
                  ),
                ],
              ),
            ),
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton(
              heroTag: null,
              backgroundColor: chipAccent,
              foregroundColor: Colors.white,
              tooltip: _showAdd ? 'Close add menu' : 'Add',
              onPressed: () => setState(() => _showAdd = !_showAdd),
              child: const Icon(Icons.add, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupTab extends StatelessWidget {
  const _GroupTab({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? chipAccentSelected : Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            height: 38,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Center(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _AddAction extends StatelessWidget {
  const _AddAction({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String subtitle;
  final ChipLineGlyph icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(28),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Material(
            shape: const CircleBorder(),
            color: chipPaper,
            elevation: 5,
            child: SizedBox.square(
              dimension: 56,
              child: Center(child: ChipLineIcon(icon)),
            ),
          ),
        ],
      ),
    ),
  );
}

class EntryList extends StatelessWidget {
  const EntryList({
    super.key,
    required this.group,
    required this.onTap,
    this.filtered,
  });
  final ExpenseGroup group;
  final ValueChanged<LedgerEntry> onTap;
  final Iterable<LedgerEntry>? filtered;

  @override
  Widget build(BuildContext context) {
    final source = filtered ?? group.entries;
    if (source.isEmpty) {
      return const _EmptyState(
        icon: ChipLineGlyph.basket,
        title: 'No expenses',
        description: 'Add an expense by pressing the button below',
      );
    }
    final entries = source.indexed.toList()
      ..sort((a, b) {
        final date = DateUtils.dateOnly(b.$2.date)
            .compareTo(DateUtils.dateOnly(a.$2.date));
        return date == 0 ? b.$1.compareTo(a.$1) : date;
      });
    return Material(
      color: chipPaper,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 82),
        itemCount: entries.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, color: Color(0xFFF0EDF4)),
        itemBuilder: (context, index) {
          final entry = entries[index].$2;
          final isPayment = entry.kind == EntryKind.payment;
          final payers = entry.paidBy.keys.map(group.nameOf).join(', ');
          final receivers = entry.beneficiaries.keys
              .map(group.nameOf)
              .join(', ');
          return InkWell(
            onTap: () => onTap(entry),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 71),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 9, 16, 9),
                child: Row(
                  children: [
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: Center(
                        child: isPayment
                            ? const ChipLineIcon(ChipLineGlyph.arrow)
                            : entry.receipt != null && entry.category.isEmpty
                            ? const ChipLineIcon(ChipLineGlyph.receipt)
                            : entry.category.isEmpty ||
                                  entry.category == 'Groceries'
                            ? const ChipLineIcon(ChipLineGlyph.basket)
                            : Icon(
                                categoryIcon(entry.category),
                                color: chipAccent,
                                size: 20,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  isPayment
                                      ? 'From $payers'
                                      : entry.title.isEmpty
                                      ? 'Expense'
                                      : entry.title,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                              Text(
                                formatMoney(entry.amount, entry.currency),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  isPayment ? 'To $receivers' : payers,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isPayment
                                        ? FontWeight.w400
                                        : FontWeight.w500,
                                  ),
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
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.description,
  });
  final ChipLineGlyph icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Center(
    child: Transform.translate(
      offset: const Offset(0, -31),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 34,
            foregroundColor: chipAccent,
            backgroundColor: chipPaper,
            child: ChipLineIcon(icon),
          ),
          const SizedBox(height: 17),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 3),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: chipMuted),
          ),
        ],
      ),
    ),
  );
}

class _Overview extends StatelessWidget {
  const _Overview({
    required this.group,
    required this.onAction,
    required this.onPerson,
  });
  final ExpenseGroup group;
  final ValueChanged<GroupAction> onAction;
  final ValueChanged<Member> onPerson;

  @override
  Widget build(BuildContext context) {
    final balances = GroupTotals(group).balances;
    final members = group.members.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return ListView(
      padding: EdgeInsets.only(top: group.photo == null ? 28 : 0, bottom: 84),
      children: [
        if (group.photo case final photo?)
          Image.memory(
            Uri.parse(photo).data!.contentAsBytes(),
            height: 218,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        for (final member in members)
          _OverviewRow(
            label: member.name,
            value: formatMoney(balances[member.id]!, group.currency),
            onTap: () => onPerson(member),
          ),
        const SizedBox(height: 24),
        Center(
          child: ChipPill('Settle up', () => onAction(GroupAction.settle)),
        ),
        const SizedBox(height: 12),
        Center(child: ChipPill('Share', () => onAction(GroupAction.share))),
      ],
    );
  }
}

class _OverviewRow extends StatelessWidget {
  const _OverviewRow({required this.label, this.value, this.onTap});
  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: chipPaper,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF0EDF4))),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 16)),
            if (value != null)
              Text(
                value!,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

IconData categoryIcon(String category) => switch (category.toLowerCase()) {
  'groceries' => Icons.shopping_basket_outlined,
  'transport' || 'transportation' => Icons.directions_bus_outlined,
  'accommodation' => Icons.bed_outlined,
  'eating out' || 'restaurant' || 'restaurants' => Icons.restaurant,
  'entertainment' => Icons.local_activity_outlined,
  'fuel' => Icons.local_gas_station_outlined,
  'drinks' => Icons.local_bar_outlined,
  '' => Icons.shopping_basket_outlined,
  _ => Icons.sell_outlined,
};
