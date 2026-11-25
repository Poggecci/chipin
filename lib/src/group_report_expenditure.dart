part of 'group_reports.dart';

class _ExpenditurePage extends StatefulWidget {
  const _ExpenditurePage({required this.group});

  final ExpenseGroup group;

  @override
  State<_ExpenditurePage> createState() => _ExpenditurePageState();
}

typedef _SpendFilter = ({Set<String> members, DateTime from, DateTime to});

class _ExpenditurePageState extends State<_ExpenditurePage> {
  late _SpendFilter _filter;

  @override
  void initState() {
    super.initState();
    final dates =
        widget.group.entries
            .where((entry) => entry.kind == EntryKind.expense)
            .map((entry) => DateUtils.dateOnly(entry.date))
            .toList()
          ..sort();
    final today = DateUtils.dateOnly(DateTime.now());
    _filter = (
      members: widget.group.members.map((member) => member.id).toSet(),
      from: dates.firstOrNull ?? today,
      to: dates.lastOrNull ?? today,
    );
  }

  Future<void> _editFilter() async {
    final updated = await chipPush<_SpendFilter>(
      context,
      _ExpenditureFilterPage(group: widget.group, initial: _filter),
    );
    if (mounted && updated != null) setState(() => _filter = updated);
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final filtered = group.copyWith(
      entries: group.entries.where((entry) {
        final date = DateUtils.dateOnly(entry.date);
        return !date.isBefore(_filter.from) && !date.isAfter(_filter.to);
      }),
    );
    final totals = GroupTotals(filtered);
    final spending = totals.spending;
    final members = group.members
        .where((member) => _filter.members.contains(member.id))
        .toList();
    final figures = [
      for (final member in members) (member.name, spending[member.id]!),
    ];
    final visibleTotal = members.length == group.members.length
        ? totals.total
        : totals.spendingFor(members.map((member) => member.id));

    return Scaffold(
      appBar: _ReportHeader(
        labels: const ['Persons', 'Categories'],
        selected: 0,
        onSelected: (index) {
          if (index == 1) {
            _reportUnavailable(context, 'Expenditure by category');
          }
        },
        action: ChipHeaderIcon(
          icon: Icons.help_outline,
          label: 'Help',
          onPressed: () => chipNotice(
            context,
            'This chart shows how much your group has spent in total, and '
            'the cost incurred by each person.\n\n'
            'The calculation takes into account any pending payments to settle up.',
            title: 'Total expenditure',
          ),
        ),
      ),
      body: ListView(
        children: [
          ColoredBox(
            color: chipPaper,
            child: _SpendChart(
              figures: figures,
              formattedTotal: formatMoney(visibleTotal, group.currency),
            ),
          ),
          if (members.isNotEmpty) ...[
            const SizedBox(height: 28),
            Material(
              elevation: 1,
              color: chipPaper,
              child: Column(
                children: [
                  for (final (index, person) in figures.indexed) ...[
                    if (index != 0) const Divider(height: 1, thickness: .5),
                    _SpendRow(
                      person.$1,
                      trailing: Text(
                        formatMoney(person.$2, group.currency),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Center(
            child: ChipPill('Filter', _editFilter, width: 88, fontSize: 16),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class _SpendChart extends StatelessWidget {
  const _SpendChart({required this.figures, required this.formattedTotal});

  final List<(String, int)> figures;
  final String formattedTotal;

  @override
  Widget build(BuildContext context) {
    final visible = figures.where((figure) => figure.$2 > 0).toList();
    final total = visible.fold(0, (sum, figure) => sum + figure.$2);
    final slices = <({String label, double start, double sweep})>[];
    var start = -math.pi / 2;
    for (final figure in visible) {
      final sweep = 2 * math.pi * figure.$2 / total;
      slices.add((label: figure.$1, start: start, sweep: sweep));
      start += sweep;
    }

    return SizedBox(
      height: 214,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final area = Size(constraints.maxWidth, constraints.maxHeight);
          final center = area.center(Offset.zero);
          final radius = (area.width / 2 - 38).clamp(32.0, 83.0).toDouble();
          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _SpendRings(
                    radius: radius,
                    slices: slices
                        .map((slice) => (slice.start, slice.sweep))
                        .toList(),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      color: Color(0xFF999999),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    formattedTotal,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              for (final slice in slices.where((arc) => arc.sweep >= .48))
                Positioned(
                  left:
                      center.dx +
                      radius * math.cos(slice.start + slice.sweep / 2),
                  top:
                      center.dy +
                      radius * math.sin(slice.start + slice.sweep / 2),
                  child: FractionalTranslation(
                    translation: const Offset(-.5, -.5),
                    child: Material(
                      elevation: 3,
                      shadowColor: Colors.black38,
                      color: chipPaper,
                      borderRadius: BorderRadius.circular(3),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 88),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 5,
                          ),
                          child: Text(
                            slice.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SpendRings extends CustomPainter {
  const _SpendRings({required this.radius, required this.slices});

  final double radius;
  final List<(double, double)> slices;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = Rect.fromCircle(center: center, radius: radius);
    final thickness = radius * .36;
    final arcs = Rect.fromCircle(
      center: center,
      radius: radius - thickness / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFA636), Color(0xFFFF8A00)],
      ).createShader(outer);
    final gap = slices.length > 1 ? .035 : 0.0;
    for (final (start, sweep) in slices) {
      if (sweep > gap) {
        canvas.drawArc(arcs, start + gap / 2, sweep - gap, false, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SpendRings oldDelegate) =>
      radius != oldDelegate.radius || slices != oldDelegate.slices;
}

class _ExpenditureFilterPage extends StatefulWidget {
  const _ExpenditureFilterPage({required this.group, required this.initial});

  final ExpenseGroup group;
  final _SpendFilter initial;

  @override
  State<_ExpenditureFilterPage> createState() => _ExpenditureFilterPageState();
}

class _ExpenditureFilterPageState extends State<_ExpenditureFilterPage> {
  late final Set<String> _members = {...widget.initial.members};
  late DateTime _from = widget.initial.from;
  late DateTime _to = widget.initial.to;

  Future<void> _pickDate({required bool start}) async {
    final value = await showDatePicker(
      context: context,
      initialDate: start ? _from : _to,
      firstDate: start ? DateTime(1) : _from,
      lastDate: start ? _to : DateTime(9999, 12, 31),
    );
    if (value != null && mounted) {
      setState(() {
        if (start) {
          _from = value;
        } else {
          _to = value;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final members = widget.group.members;
    final dateFormat = DateFormat.yMMMd('en_US');
    return Scaffold(
      appBar: ChipHeader(
        back: true,
        trailing: ChipHeaderAction(
          'DONE',
          () =>
              Navigator.pop(context, (members: _members, from: _from, to: _to)),
        ),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 28),
          if (members.isNotEmpty) ...[
            Material(
              elevation: 1,
              color: chipPaper,
              child: Column(
                children: [
                  for (final (index, member) in members.indexed) ...[
                    if (index != 0) const Divider(height: 1, thickness: .5),
                    Semantics(
                      checked: _members.contains(member.id),
                      child: _SpendRow(
                        member.name,
                        muted: !_members.contains(member.id),
                        trailing: _members.contains(member.id)
                            ? const Icon(
                                Icons.check,
                                color: chipOrange,
                                size: 24,
                              )
                            : null,
                        onTap: () => setState(() {
                          if (!_members.remove(member.id)) {
                            _members.add(member.id);
                          }
                        }),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
          ],
          Material(
            elevation: 1,
            color: chipPaper,
            child: Column(
              children: [
                _SpendRow(
                  'From',
                  trailing: Text(dateFormat.format(_from)),
                  onTap: () => _pickDate(start: true),
                ),
                const Divider(height: 1, thickness: .5),
                _SpendRow(
                  'To',
                  trailing: Text(dateFormat.format(_to)),
                  onTap: () => _pickDate(start: false),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: ChipPill(
              'Last 30 days',
              () => setState(() {
                final now = DateTime.now();
                _to = DateUtils.dateOnly(now);
                _from = DateTime(now.year, now.month, now.day - 30);
              }),
              width: 118,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SpendRow extends StatelessWidget {
  const _SpendRow(this.label, {this.trailing, this.onTap, this.muted = false});

  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final row = SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: DefaultTextStyle(
          style: TextStyle(
            color: muted ? chipMuted : Colors.black,
            fontSize: 16,
            fontFamily: 'Roboto',
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}
