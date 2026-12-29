import 'package:feedback_plus/feedback_plus.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'device_picker.dart';
import 'entry_editor.dart';
import 'feedback_email.dart';
import 'group_navigation.dart';
import 'group_history.dart';
import 'group_photo.dart';
import 'group_reports.dart' deferred as reports;
import 'group_setup.dart';
import 'group_store.dart';
import 'group_transfer_ui.dart';
import 'group_workspace.dart';
import 'ledger.dart';
import 'receipt_scanner.dart';

class ChipIn extends StatelessWidget {
  const ChipIn({super.key, this.store});

  final GroupStore? store;

  @override
  Widget build(BuildContext context) => BetterFeedback(
    mode: FeedbackMode.navigate,
    pixelRatio: 1.5,
    theme: FeedbackThemeData(
      activeFeedbackModeColor: chipAccent,
      background: chipBackground,
      feedbackSheetColor: chipPaper,
      feedbackSheetHeight: .32,
      sheetIsDraggable: false,
    ),
    child: MaterialApp(
      title: 'ChipIn',
      debugShowCheckedModeBanner: false,
      theme: chipTheme(),
      builder: (context, child) => ColoredBox(
        color: chipBackground,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: child,
          ),
        ),
      ),
      home: _Home(store: store),
    ),
  );
}

enum _GroupChoice { scanReceipt, create, importFile }

enum _SettleChoice { suggested, summary }

enum _PhotoChoice { gallery, camera, delete }

class _Home extends StatefulWidget {
  const _Home({this.store});
  final GroupStore? store;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  late final GroupStore _store = widget.store ?? GroupStore();

  @override
  void dispose() {
    if (widget.store == null) _store.dispose();
    super.dispose();
  }

  Future<bool> _change(Future<void> Function() update) async {
    try {
      await update();
      return true;
    } on StateError catch (error) {
      if (mounted) chipNotice(context, error.message);
      return false;
    } catch (_) {
      if (mounted) {
        chipNotice(
          context,
          'ChipIn could not save your changes. Check that this browser allows local storage.',
        );
      }
      return false;
    }
  }

  Future<bool> _save(ExpenseGroup group, {ExpenseGroup? expected}) =>
      _change(() => _store.put(group, expected: expected));

  String _defaultCurrency() {
    final locale = Localizations.localeOf(context).toString();
    return _store.active?.currency ??
        NumberFormat.simpleCurrency(locale: locale).currencyName ??
        'USD';
  }

  Future<void> _newGroup() async {
    final group = await createGroup(context, _defaultCurrency());
    if (group != null && mounted) await _save(group);
  }

  Future<void> _newGroupFromReceipt() async {
    final currency = _defaultCurrency();
    final result = await openReceiptScanner(
      context,
      currency: currency,
    );
    if (result == null || !mounted) return;
    final entry = LedgerEntry(
      id: newId(),
      kind: EntryKind.expense,
      title: result.title,
      date: DateUtils.dateOnly(DateTime.now()),
      createdAt: DateTime.now(),
      currency: result.currency,
      amount: result.amount,
      baseAmount: result.amount,
      paidBy: {result.paidByMemberId: result.amount},
      beneficiaries: result.beneficiaries,
      splitMode: SplitMode.amounts,
      exchangeRate: '1',
      note: result.note,
      receipt: result.receipt,
    );
    final group = ExpenseGroup(
      id: newId(),
      name: result.title,
      currency: result.currency,
      members: result.members,
      entries: [entry],
      receiptImages: {
        if (result.receipt.imageId != null && result.imageDataUrl != null)
          result.receipt.imageId!: result.imageDataUrl!,
      },
    );
    await _save(group);
  }

  Future<void> _importGroup() async {
    await importGroupFile(context, _store);
  }

  Future<void> _chooseGroupAction() async {
    final choice = await showActions<_GroupChoice>(context, const [
      (
        value: _GroupChoice.scanReceipt,
        icon: Icons.receipt_long_outlined,
        label: 'Scan receipt',
      ),
      (
        value: _GroupChoice.create,
        icon: Icons.add_circle_outline,
        label: 'New group',
      ),
      (
        value: _GroupChoice.importFile,
        icon: Icons.file_upload_outlined,
        label: 'Import group',
      ),
    ]);
    if (!mounted) return;
    if (choice == _GroupChoice.scanReceipt) await _newGroupFromReceipt();
    if (choice == _GroupChoice.create) await _newGroup();
    if (choice == _GroupChoice.importFile) await _importGroup();
  }

  Future<void> _archiveGroup(ExpenseGroup group) async {
    final accepted = await chipConfirm(
      context,
      title: 'Archive group?',
      message: 'You can find and restore this group from Archived groups.',
      action: 'ARCHIVE',
    );
    if (accepted && mounted) await _change(() => _store.archive(group.id));
  }

  Future<void> _openReport(
    String groupId,
    Future<void> Function(BuildContext, ExpenseGroup) open,
  ) async {
    try {
      await reports.loadLibrary();
    } catch (_) {
      if (mounted) chipNotice(context, 'ChipIn could not load this report.');
      return;
    }
    if (!mounted) return;
    if (_store.byId(groupId) case final group?) await open(context, group);
  }

  Future<void> _dispatch(ExpenseGroup group, GroupAction action) async {
    switch (action) {
      case GroupAction.expense:
        await _entry(context, group.id, EntryKind.expense);
      case GroupAction.scanReceipt:
        await _scanReceipt(context, group.id);
      case GroupAction.payment:
        await _entry(context, group.id, EntryKind.payment);
      case GroupAction.person:
        final people = await chipPush<List<Member>>(
          context,
          PeoplePage(existing: group.members),
        );
        if (people == null || !mounted) return;
        final current = _store.byId(group.id);
        if (current != null) {
          await _save(
            current.copyWith(members: [...current.members, ...people]),
          );
        }
      case GroupAction.settle:
        await _settle(group);
      case GroupAction.share:
        await exportGroupFile(context, _store, group.id);
      case GroupAction.expenditure:
        await _openReport(
          group.id,
          (context, current) => reports.openExpenditure(context, current),
        );
      case GroupAction.history:
        await openGroupHistory(context, _store, group.id, _change);
      case GroupAction.photo:
        final choice = await showActions<_PhotoChoice>(context, [
          const (
            value: _PhotoChoice.gallery,
            icon: Icons.photo_outlined,
            label: 'Choose from gallery',
          ),
          const (
            value: _PhotoChoice.camera,
            icon: Icons.camera_alt_outlined,
            label: 'Take a photo',
          ),
          if (group.photo != null)
            const (
              value: _PhotoChoice.delete,
              icon: Icons.cancel_outlined,
              label: 'Delete photo',
            ),
        ]);
        if (choice == null || !mounted) return;
        if (choice == _PhotoChoice.delete) {
          if (_store.byId(group.id) case final current?) {
            await _save(current.copyWith(removePhoto: true));
          }
          return;
        }
        try {
          final file = await pickGroupPhoto(
            camera: choice == _PhotoChoice.camera,
          );
          if (file == null || !mounted) return;
          final photo = await cropGroupPhoto(context, file);
          if (photo == null || !mounted) return;
          final current = _store.byId(group.id);
          if (current != null) await _save(current.copyWith(photo: photo));
        } catch (_) {
          if (mounted) await chipNotice(context, 'Could not open the image.');
        }
      case GroupAction.rename:
        final name = await editGroupName(context, group.name);
        if (name == null || !mounted) return;
        final current = _store.byId(group.id);
        if (current != null) await _save(current.copyWith(name: name));
      case GroupAction.currency:
        final currency = await pickCurrency(
          context,
          group.currency,
          recent: group.entries.reversed.map((entry) => entry.currency),
        );
        if (currency == null || currency == group.currency || !mounted) return;
        final current = _store.byId(group.id);
        if (current == null) return;
        final updated = await convertGroupCurrency(context, current, currency);
        if (updated != null && mounted) await _save(updated, expected: current);
      case GroupAction.archive:
        await _archiveGroup(group);
    }
  }

  Future<void> _scanReceipt(BuildContext routeContext, String groupId) async {
    final group = _store.byId(groupId);
    if (group == null || !routeContext.mounted) return;
    if (group.members.isEmpty) {
      chipNotice(routeContext, 'Add at least one person to the group first.');
      return;
    }
    final result = await openReceiptScanner(routeContext, group: group);
    if (result == null || !mounted) return;
    final current = _store.byId(groupId);
    if (current == null) return;
    final existingById = {for (final m in current.members) m.id: m};
    final mergedMembers = [
      ...current.members,
      for (final m in result.members)
        if (!existingById.containsKey(m.id)) m,
    ];
    final ids = mergedMembers.map((member) => member.id).toSet();
    if (!ids.contains(result.paidByMemberId) ||
        !ids.containsAll(result.beneficiaries.keys)) {
      chipNotice(
        context,
        'The group members changed. Reopen the receipt and try again.',
      );
      return;
    }
    final entry = LedgerEntry(
      id: newId(),
      kind: EntryKind.expense,
      title: result.title,
      date: DateUtils.dateOnly(DateTime.now()),
      createdAt: DateTime.now(),
      currency: result.currency,
      amount: result.amount,
      baseAmount: result.amount,
      paidBy: {result.paidByMemberId: result.amount},
      beneficiaries: result.beneficiaries,
      splitMode: SplitMode.amounts,
      exchangeRate: '1',
      note: result.note,
      receipt: result.receipt,
    );
    var updated = current.copyWith(members: mergedMembers).withEntry(entry);
    if (result.receipt.imageId != null && result.imageDataUrl != null) {
      updated = updated.withReceiptImage(
        result.receipt.imageId!,
        result.imageDataUrl!,
      );
    }
    await _save(updated);
  }

  Future<void> _entry(
    BuildContext routeContext,
    String groupId,
    EntryKind kind, {
    LedgerEntry? entry,
  }) async {
    final group = _store.byId(groupId);
    if (group == null || !routeContext.mounted) return;
    var expected = entry;
    Future<bool> update(LedgerEntry updated) async {
      final current = _store.byId(groupId);
      if (current == null) return false;
      if (expected != null &&
          !identical(
            current.entries.where((item) => item.id == updated.id).firstOrNull,
            expected,
          )) {
        chipNotice(context, 'This entry changed. Reopen it and try again.');
        return false;
      }
      if (current.currency != group.currency) {
        chipNotice(
          context,
          'The group currency changed. Reopen the expense and try again.',
        );
        return false;
      }
      final ids = current.members.map((member) => member.id).toSet();
      if (!ids.containsAll(updated.paidBy.keys) ||
          !ids.containsAll(updated.beneficiaries.keys)) {
        chipNotice(
          context,
          'The group members changed. Reopen the expense and try again.',
        );
        return false;
      }
      final saved = await _save(current.withEntry(updated));
      if (saved && expected != null) {
        expected = _store
            .byId(groupId)
            ?.entries
            .where((item) => item.id == updated.id)
            .firstOrNull;
      }
      return saved;
    }

    await openEntryEditor(
      routeContext,
      group: group,
      kind: kind,
      existing: entry,
      onUpdate: update,
      store: _store,
      saveGroup: _save,
      onDelete: entry == null
          ? null
          : () async {
              if (_store.byId(groupId) case final current?) {
                if (identical(
                  current.entries
                      .where((item) => item.id == entry.id)
                      .firstOrNull,
                  expected,
                )) {
                  return _save(current.withoutEntry(entry.id));
                }
                chipNotice(
                  context,
                  'This entry changed. Reopen it and try again.',
                );
              }
              return false;
            },
    );
  }

  Future<void> _settle(ExpenseGroup group) async {
    final choice = await showActions<_SettleChoice>(context, const [
      (
        value: _SettleChoice.suggested,
        icon: Icons.compare_arrows,
        label: 'Suggested payments',
      ),
      (
        value: _SettleChoice.summary,
        icon: Icons.description_outlined,
        label: 'Summary',
      ),
    ]);
    if (!mounted) return;
    switch (choice) {
      case _SettleChoice.suggested:
        await openSuggestedPayments(
          context,
          store: _store,
          groupId: group.id,
          save: _save,
        );
      case _SettleChoice.summary:
        await _openReport(
          group.id,
          (context, current) => reports.openGroupSummary(context, current),
        );
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _store,
    builder: (context, _) {
      final group = _store.active;
      if (_store.loading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (_store.loadError case final error?) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(error, textAlign: TextAlign.center),
            ),
          ),
        );
      }
      if (group == null) {
        return WelcomePage(
          onScanReceipt: _newGroupFromReceipt,
          onCreate: _newGroup,
          onImport: _importGroup,
          onArchived: _store.archivedGroups.isEmpty
              ? null
              : () => openArchivedGroups(context, _store, _change),
        );
      }
      return GroupWorkspace(
        key: ValueKey(group.id),
        group: group,
        drawer: GroupsDrawer(
          store: _store,
          onSelect: (id) {
            Navigator.pop(context);
            _change(() => _store.select(id));
          },
          onArchive: _archiveGroup,
          onArchived: () => openArchivedGroups(context, _store, _change),
          onReorder: (from, to) => _change(() => _store.reorder(from, to)),
          onNew: _chooseGroupAction,
          onFeedback: () => openFeedback(context),
        ),
        onAction: (action) => _dispatch(group, action),
        onEntry: (entry) => _entry(context, group.id, entry.kind, entry: entry),
        onPerson: (person) => openPerson(
          context,
          store: _store,
          groupId: group.id,
          memberId: person.id,
          save: _save,
          onEntry: (context, entry) =>
              _entry(context, group.id, entry.kind, entry: entry),
        ),
      );
    },
  );
}
