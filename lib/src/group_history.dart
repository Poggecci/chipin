import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'app_ui.dart';
import 'group_revision.dart';
import 'group_store.dart';
import 'group_transfer_ui.dart';

typedef SaveHistoryChange = Future<bool> Function(Future<void> Function());

Future<void> openGroupHistory(
  BuildContext context,
  GroupStore store,
  String groupId,
  SaveHistoryChange save,
) => chipPush<void>(
  context,
  _GroupHistory(store: store, groupId: groupId, save: save),
);

Future<void> openArchivedGroups(
  BuildContext context,
  GroupStore store,
  SaveHistoryChange save,
) => chipPush<void>(
  context,
  Scaffold(
    appBar: const ChipHeader(title: 'Archived groups', back: true),
    body: ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final groups = store.archivedGroups;
        if (groups.isEmpty) {
          return const Center(child: Text('No archived groups'));
        }
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 12),
          itemCount: groups.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final group = groups[index];
            return Material(
              color: chipPaper,
              child: ListTile(
                leading: const Icon(Icons.archive_outlined, color: chipAccent),
                title: Text(group.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openGroupHistory(context, store, group.id, save),
              ),
            );
          },
        );
      },
    ),
  ),
);

class _GroupHistory extends StatefulWidget {
  const _GroupHistory({
    required this.store,
    required this.groupId,
    required this.save,
  });

  final GroupStore store;
  final String groupId;
  final SaveHistoryChange save;

  @override
  State<_GroupHistory> createState() => _GroupHistoryState();
}

class _GroupHistoryState extends State<_GroupHistory> {
  bool _onlyPayments = false;
  bool _restoring = false;

  Future<void> _restore(GroupRevision target, GroupRevision latest) async {
    setState(() => _restoring = true);
    final confirmed = await chipConfirm(
      context,
      title: 'Restore earlier version?',
      message:
          'The group will return to its state before “${target.title}”. '
          'Later changes will be rolled back. The full history will still be available.',
      action: 'RESTORE',
    );
    if (!mounted) return;
    if (confirmed) {
      await widget.save(
        () => widget.store.restoreBefore(
          widget.groupId,
          target,
          expectedLatest: latest,
        ),
      );
    }
    if (mounted) setState(() => _restoring = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const ChipHeader(title: 'Group history', back: true),
    body: ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final group = widget.store.includingArchived(widget.groupId);
        final history = widget.store.history(widget.groupId);
        final revisions = _onlyPayments
            ? history.where((item) => item.includesPayments).toList()
            : history;
        final archived = widget.store.byId(widget.groupId) == null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group?.name ?? '',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (archived) ...[
                    const Text('Archived'),
                    TextButton(
                      onPressed: () => exportGroupFile(
                        context,
                        widget.store,
                        widget.groupId,
                      ),
                      child: const Text('Export group'),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All changes'),
                        selected: !_onlyPayments,
                        onSelected: (_) =>
                            setState(() => _onlyPayments = false),
                        selectedColor: chipTint,
                      ),
                      ChoiceChip(
                        label: const Text('Payments'),
                        selected: _onlyPayments,
                        onSelected: (_) => setState(() => _onlyPayments = true),
                        selectedColor: chipTint,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (revisions.isEmpty)
              const Expanded(
                child: Center(child: Text('No payment changes yet')),
              )
            else
              Expanded(
                child: ListView.separated(
                  itemCount: revisions.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final revision = revisions[index];
                    return _HistoryRow(
                      revision: revision,
                      onRestore: _restoring
                          ? null
                          : () => _restore(revision, history.first),
                    );
                  },
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.revision, required this.onRestore});

  final GroupRevision revision;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: chipPaper,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 12),
            child: Icon(
              revision.includesPayments ? Icons.swap_horiz : Icons.history,
              color: chipAccent,
              size: 20,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  revision.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                for (final detail in revision.details)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(detail),
                  ),
                if (revision.recordedAt case final recordedAt?)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      DateFormat.yMMMd().add_jm().format(recordedAt.toLocal()),
                      style: const TextStyle(color: chipMuted, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          TextButton(onPressed: onRestore, child: const Text('Restore before')),
        ],
      ),
    ),
  );
}
