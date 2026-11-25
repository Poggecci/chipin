import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'ledger.dart';
import 'local_storage.dart';

typedef ReadStore = String? Function(String key);
typedef WriteStore = void Function(String key, String data);

final class GroupStore extends ChangeNotifier {
  GroupStore({
    this._read = readLocal,
    this._write = writeLocal,
    bool watch = true,
  }) {
    _load();
    if (watch) _stopWatching = watchLocal(_key, _updatedElsewhere);
  }

  static const _key = 'chipin.ledger.v1';
  final ReadStore _read;
  final WriteStore _write;
  VoidCallback? _stopWatching;
  String? _loadedValue;
  String? loadError;
  List<ExpenseGroup> _groups = const [];
  bool _hasStarted = false;
  String? _activeId;

  bool get hasStarted => _hasStarted;
  List<ExpenseGroup> get groups => _groups;
  ExpenseGroup? get active => byId(_activeId ?? '') ?? _groups.firstOrNull;

  ExpenseGroup? byId(String id) =>
      _groups.where((group) => group.id == id).firstOrNull;

  void _load() {
    try {
      final data = _read(_key);
      final json = data == null
          ? null
          : jsonDecode(data) as Map<String, dynamic>;
      _groups = List.unmodifiable(
        (json?['groups'] as List? ?? []).cast<Map<String, dynamic>>().map(
          ExpenseGroup.fromJson,
        ),
      );
      _hasStarted = (json?['hasStarted'] as bool?) ?? _groups.isNotEmpty;
      _activeId = json?['activeId'] as String?;
      _loadedValue = data;
      loadError = null;
    } catch (error) {
      loadError = 'ChipIn could not open your saved groups.';
    }
  }

  void _updatedElsewhere() {
    _load();
    notifyListeners();
  }

  void put(ExpenseGroup group) {
    final updated = [..._groups];
    final index = updated.indexWhere((current) => current.id == group.id);
    if (index == -1) {
      updated.insert(0, group);
    } else {
      updated[index] = group;
    }
    _save(
      updated,
      hasStarted: true,
      activeId: index == -1 ? group.id : _activeId,
    );
  }

  void remove(String id) => _save(
    _groups.where((group) => group.id != id),
    hasStarted: _hasStarted,
    activeId: _activeId == id ? null : _activeId,
  );

  void select(String id) {
    if (byId(id) != null && _activeId != id) {
      _save(_groups, hasStarted: _hasStarted, activeId: id);
    }
  }

  void reorder(int oldIndex, int newIndex) {
    final groups = [..._groups];
    final group = groups.removeAt(oldIndex);
    groups.insert(newIndex, group);
    _save(groups, hasStarted: _hasStarted, activeId: active?.id);
  }

  void _save(
    Iterable<ExpenseGroup> groups, {
    required bool hasStarted,
    required String? activeId,
  }) {
    if (loadError != null) throw StateError(loadError!);
    if (_read(_key) != _loadedValue) {
      _updatedElsewhere();
      throw StateError('Your groups changed in another tab. Please try again.');
    }
    final updated = List<ExpenseGroup>.unmodifiable(groups);
    final data = jsonEncode({
      'hasStarted': hasStarted,
      'activeId': activeId,
      'groups': updated.map((group) => group.toJson()).toList(),
    });
    _write(_key, data);
    _loadedValue = data;
    _groups = updated;
    _hasStarted = hasStarted;
    _activeId = activeId;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopWatching?.call();
    super.dispose();
  }
}
