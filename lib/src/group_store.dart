import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'group_journal.dart';
import 'group_revision.dart';
import 'ledger.dart';
import 'local_storage.dart';

final class GroupStore extends ChangeNotifier {
  GroupStore({
    GroupJournal? journal,
    String? Function(String) readLegacy = readLocal,
    bool watch = true,
  }) {
    ready = _open(journal, readLegacy, watch);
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

  Future<void> _open(
    GroupJournal? provided,
    String? Function(String) readLegacy,
    bool watch,
  ) async {
    try {
      final journal = provided ?? await GroupJournal.open();
      if (_disposed) {
        journal.close();
        return;
      }
      _journal = journal;
      if (watch) _stopWatching = journal.watch(_scheduleRefresh);
      await _readNewEvents();
      if (_sequence == 0 && !_disposed) {
        final legacy = readLegacyGroups(readLegacy);
        if (legacy != null) {
          await journal.append(0, jsonEncode({'type': 'import', ...legacy}));
          await _readNewEvents();
        }
      }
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
      _apply(row.sequence, jsonDecode(row.data) as RecordData);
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

  void _apply(int sequence, RecordData data) {
    switch (data['type']) {
      case 'import':
        for (final group
            in (data['groups'] as List? ?? []).cast<RecordData>()) {
          _addGroup(sequence, group['id'] as String, {
            'group': group,
            'title': 'Imported group',
            'imported': true,
          });
        }
        _hasStarted = data['hasStarted'] as bool? ?? _states.isNotEmpty;
        _activeId = data['activeId'] as String?;
      case 'group':
        final id = data['id'] as String;
        final state = _states[id];
        if (state == null) {
          _addGroup(sequence, id, data);
          _order.insert(0, _order.removeLast());
          _activeId = id;
          _hasStarted = true;
        } else {
          final revision = GroupRevision(sequence, data);
          revision.applyTo(state);
          _revisions[id]!.add(revision);
          if (state.archived && id == _activeId) _activeId = null;
          if (data['archived'] == false) _activeId = id;
        }
      case 'navigation':
        _activeId = data['activeId'] as String?;
        if (data['order'] case final List order) _order = order.cast<String>();
      default:
        throw const FormatException('Unknown group journal record');
    }
    _sequence = sequence;
  }

  void _addGroup(int sequence, String id, RecordData data) {
    final revision = GroupRevision(sequence, data);
    _states[id] = revision.startGroup();
    _revisions[id] = [revision];
    _order.add(id);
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
      await _record(group.id, 'Group created', {'group': group.toJson()});
      return;
    }
    final patch = groupPatch(current, group);
    if (patch.isEmpty) return;
    final description = describeGroupPatch(current, group, patch);
    await _record(group.id, description.title, {
      'patch': patch,
      'details': description.details,
      if (description.payments) 'payments': true,
    });
  }

  Future<void> archive(String id) async {
    if (byId(id) != null) {
      await _record(id, 'Group archived', {'archived': true});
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
    if (index < 0 || target.isImport) {
      throw StateError('That version is unavailable.');
    }
    final state = _states[id]!;
    final restored = revisions.first.startGroup();
    if (index == 0) {
      restored.archived = true;
    } else {
      for (var i = 1; i < index; i++) {
        revisions[i].applyTo(restored);
      }
    }
    final patch = index == 0
        ? <String, dynamic>{}
        : groupPatch(state.group, restored.group);
    final archived = restored.archived;
    if (patch.isEmpty && state.archived == archived) return;
    await _record(id, 'Group restored', {
      'restoreBefore': target.sequence,
      'details': ['Before ${target.title.toLowerCase()}'],
      if (patch.isNotEmpty) 'patch': patch,
      if (state.archived != archived) 'archived': archived,
      if (describeGroupPatch(state.group, restored.group, patch).payments &&
          patch.isNotEmpty)
        'payments': true,
    });
  }

  Future<void> select(String id) async {
    if (byId(id) != null && _activeId != id) {
      await _append({'type': 'navigation', 'activeId': id});
    }
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return;
    final visible = groups.map((group) => group.id).toList();
    visible.insert(newIndex, visible.removeAt(oldIndex));
    var index = 0;
    await _append({
      'type': 'navigation',
      'activeId': active?.id,
      'order': [
        for (final id in _order) _states[id]!.archived ? id : visible[index++],
      ],
    });
  }

  Future<void> _record(String id, String title, RecordData fields) => _append({
    'type': 'group',
    'id': id,
    'title': title,
    'recordedAt': DateTime.now().toUtc().toIso8601String(),
    ...fields,
  });

  Future<void> _append(RecordData event) async {
    if (loadError != null) throw StateError(loadError!);
    if (_busy || _disposed) {
      throw StateError('ChipIn is updating your groups. Please try again.');
    }
    _busy = true;
    try {
      final data = jsonEncode(event);
      final sequence = await _journal!.append(_sequence, data);
      if (sequence == null) {
        await _readNewEvents();
        throw StateError(
          'Your groups changed in another tab. Please try again.',
        );
      }
      if (!_disposed) _apply(sequence, jsonDecode(data) as RecordData);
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
