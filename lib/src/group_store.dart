import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:protobuf/protobuf.dart';

import 'group_journal.dart';
import 'group_revision.dart';
import 'group_transfer.dart';
import 'ledger.dart';
import 'ledger_codec.dart';
import 'proto/ledger.pb.dart' as pb;

final class GroupStore extends ChangeNotifier {
  GroupStore({GroupJournal? journal, bool watch = true}) {
    ready = _open(journal, watch);
  }

  late final Future<void> ready;
  GroupJournal? _journal;
  VoidCallback? _stopWatching;
  bool _disposed = false;
  bool _busy = true;
  bool _refreshPending = false;
  int _sequence = 0;
  final _states = <String, GroupProjection>{};
  final _revisions = <String, List<GroupRevision>>{};
  final _groupFields = <String, UnknownFieldSet>{};
  List<String> _order = [];
  String? _activeId;
  bool _hasStarted = false;

  bool loading = true;
  String? loadError;
  bool get hasStarted => _hasStarted;
  List<ExpenseGroup> get groups => [
    for (final id in _order)
      if (!_states[id]!.archived) _states[id]!.group,
  ];
  List<ExpenseGroup> get archivedGroups => [
    for (final id in _order)
      if (_states[id]!.archived) _states[id]!.group,
  ];
  ExpenseGroup? get active => byId(_activeId ?? '') ?? groups.firstOrNull;
  ExpenseGroup? byId(String id) =>
      _states[id]?.archived == false ? _states[id]!.group : null;
  ExpenseGroup? includingArchived(String id) => _states[id]?.group;
  List<GroupRevision> history(String id) =>
      List.unmodifiable(_revisions[id]?.reversed ?? const <GroupRevision>[]);

  Future<void> _open(GroupJournal? provided, bool watch) async {
    try {
      final journal = provided ?? await GroupJournal.open();
      if (_disposed) {
        journal.close();
        return;
      }
      _journal = journal;
      if (watch) _stopWatching = journal.watch(_scheduleRefresh);
      await _readNewEvents();
    } catch (_) {
      loadError = 'ChipIn could not open your saved groups.';
    } finally {
      loading = false;
      _finish();
    }
  }

  Future<void> _readNewEvents() async {
    final updates = await _journal!.readAfter(_sequence);
    if (_disposed) return;
    for (final row in updates) {
      _apply(row.sequence, pb.JournalEvent.fromBuffer(row.data));
    }
  }

  void _scheduleRefresh() {
    if (_disposed || loadError != null) return;
    if (_busy) {
      _refreshPending = true;
      return;
    }
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    _busy = true;
    try {
      await _readNewEvents();
    } catch (_) {
      loadError = 'ChipIn could not open your saved groups.';
    } finally {
      _finish();
    }
  }

  void _finish() {
    _busy = false;
    if (_disposed) return;
    notifyListeners();
    if (_refreshPending) {
      _refreshPending = false;
      _scheduleRefresh();
    }
  }

  void _apply(int sequence, pb.JournalEvent event) {
    if (event.hasGroup()) {
      final history = event.group;
      final id = history.id;
      final previousActive = _activeId;
      final isNewGroup = !_states.containsKey(id);
      if (history.unknownFields.isNotEmpty) {
        _groupFields
            .putIfAbsent(id, UnknownFieldSet.new)
            .mergeFromUnknownFieldSet(history.unknownFields);
      }
      for (final data in history.revisions) {
        final revisions = _revisions.putIfAbsent(id, () => []);
        final revision = GroupRevision(revisions.length + 1, data);
        if (revisions.isEmpty) {
          _states[id] = revision.startGroup(id);
          _order.insert(0, id);
          _activeId = id;
          _hasStarted = true;
        } else {
          revision.applyTo(_states[id]!);
          if (data.hasArchived() && !data.archived) _activeId = id;
        }
        revisions.add(revision);
      }
      if (_states[id]?.archived == true && id == _activeId) {
        _activeId = isNewGroup ? previousActive : null;
      }
    }
    if (event.hasNavigation()) {
      final navigation = event.navigation;
      if (navigation.hasActiveId()) _activeId = navigation.activeId;
      if (navigation.hasOrder()) _order = navigation.order.values.toList();
    }
    _sequence = sequence;
  }

  pb.GroupHistory exportGroup(String id) {
    final history = pb.GroupHistory(
      id: id,
      revisions: _revisions[id]!.map((revision) => revision.data),
    );
    if (_groupFields[id] case final fields?) {
      history.unknownFields.mergeFromUnknownFieldSet(fields);
    }
    return history;
  }

  Future<void> importGroup(pb.GroupHistory history) async {
    validateGroupHistory(history);
    var id = history.id;
    while (_states.containsKey(id)) {
      id = newId();
    }
    final copy = history.deepCopy()..id = id;
    await _append(pb.JournalEvent(group: copy));
  }

  Future<void> put(ExpenseGroup group, {ExpenseGroup? expected}) async {
    final current = byId(group.id);
    if (expected != null && !identical(current, expected)) {
      throw StateError('This group changed. Reopen it and try again.');
    }
    if (current == null) {
      if (_states.containsKey(group.id)) {
        throw StateError('This group is archived.');
      }
      await _record(
        group.id,
        pb.Revision(title: 'Group created', start: encodeGroup(group)),
      );
      return;
    }
    final patch = groupPatch(current, group);
    if (patch == pb.GroupPatch()) return;
    final description = describeGroupPatch(current, group, patch);
    await _record(
      group.id,
      pb.Revision(
        title: description.title,
        patch: patch,
        details: description.details,
        payments: description.payments,
      ),
    );
  }

  Future<void> archive(String id) async {
    if (byId(id) != null) {
      await _record(id, pb.Revision(title: 'Group archived', archived: true));
    }
  }

  Future<void> restoreBefore(
    String id,
    GroupRevision target, {
    required GroupRevision expectedLatest,
  }) async {
    final revisions = _revisions[id];
    if (revisions == null || !identical(revisions.last, expectedLatest)) {
      throw StateError(
        'History changed. Review the latest changes and try again.',
      );
    }
    final index = revisions.indexOf(target);
    if (index < 0) {
      throw StateError('That version is unavailable.');
    }
    final state = _states[id]!;
    final restored = revisions.first.startGroup(id);
    if (index == 0) {
      restored.archived = true;
    } else {
      for (var i = 1; i < index; i++) {
        revisions[i].applyTo(restored);
      }
    }
    final patch = index == 0
        ? pb.GroupPatch()
        : groupPatch(state.group, restored.group);
    final hasPatch = patch != pb.GroupPatch();
    final archived = restored.archived;
    if (!hasPatch && state.archived == archived) return;
    await _record(
      id,
      pb.Revision(
        title: 'Group restored',
        restoreBefore: target.sequence,
        details: ['Before ${target.title.toLowerCase()}'],
        patch: hasPatch ? patch : null,
        archived: state.archived != archived ? archived : null,
        payments:
            hasPatch &&
            describeGroupPatch(state.group, restored.group, patch).payments,
      ),
    );
  }

  Future<void> select(String id) async {
    if (byId(id) != null && _activeId != id) {
      await _append(pb.JournalEvent(navigation: pb.Navigation(activeId: id)));
    }
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return;
    final visible = groups.map((group) => group.id).toList();
    visible.insert(newIndex, visible.removeAt(oldIndex));
    var index = 0;
    await _append(
      pb.JournalEvent(
        navigation: pb.Navigation(
          activeId: active?.id,
          order: pb.StringList(
            values: [
              for (final id in _order)
                _states[id]!.archived ? id : visible[index++],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _record(String id, pb.Revision revision) {
    revision.recordedAt = DateTime.now().toUtc().toIso8601String();
    return _append(
      pb.JournalEvent(
        group: pb.GroupHistory(id: id, revisions: [revision]),
      ),
    );
  }

  Future<void> _append(pb.JournalEvent event) async {
    if (loadError != null) throw StateError(loadError!);
    if (_busy || _disposed) {
      throw StateError('ChipIn is updating your groups. Please try again.');
    }
    _busy = true;
    try {
      final data = event.writeToBuffer();
      final sequence = await _journal!.append(_sequence, data);
      if (sequence == null) {
        await _readNewEvents();
        throw StateError(
          'Your groups changed in another tab. Please try again.',
        );
      }
      if (!_disposed) _apply(sequence, event);
    } finally {
      _finish();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _stopWatching?.call();
    _journal?.close();
    super.dispose();
  }
}
