import 'dart:collection';

/// A write acknowledges only the journal revision captured at admission.
/// The workspace serializes the actual writes. Completions may arrive after
/// another owner has changed the journal or a newer write has succeeded.
final class HistoryJournalChanges {
  int _revision = 0;
  int _persisted = 0;
  Future<bool>? _inFlight;
  Future<bool> Function()? write;

  bool get isDirty => _revision != _persisted;

  void changed() {
    _revision++;
    _inFlight = null;
  }

  /// Copy already persisted entries synchronously, before any reconciliation.
  /// Loading them must not acknowledge outstanding changes or a failed write.
  void restore(void Function() load) {
    final clean = !isDirty;
    load();
    if (clean) _persisted = _revision;
  }

  void detachedChanged(String owner) {
    if (isDetachedHistoryOwner(owner)) changed();
  }

  /// Explicit barriers also checkpoint workspace data, even on a clean journal.
  /// A failed or declined barrier must be retried by the next settlement.
  Future<bool> persist({bool force = false}) {
    if (force) changed();
    final callback = write;
    if (!isDirty || callback == null) return Future.value(true);
    if (_inFlight case final pending?) return pending;
    final intended = _revision;
    final pending = _save(intended, callback);
    if (intended == _revision) _inFlight = pending;
    return pending;
  }

  Future<bool> _save(int intended, Future<bool> Function() callback) async {
    try {
      final saved = await Future<bool>.sync(callback);
      if (saved && intended > _persisted) _persisted = intended;
      return saved;
    } finally {
      if (intended == _revision) _inFlight = null;
    }
  }
}

bool isDetachedHistoryOwner(String id) =>
    id.startsWith('history-capture:') || id.startsWith('history-promotion:');

/// Values in the journal are immutable. Observe replacements and removals at
/// the collection boundary, including bulk edits made through MapBase.
final class JournalMap<V extends Object> extends MapBase<String, V> {
  JournalMap(this._changed);

  final void Function(String key) _changed;
  final _entries = <String, V>{};

  @override
  Iterable<String> get keys => _entries.keys;

  @override
  V? operator [](Object? key) => _entries[key];

  @override
  bool containsKey(Object? key) => _entries.containsKey(key);

  @override
  void operator []=(String key, V value) {
    if (_entries[key] == value) return;
    _entries[key] = value;
    _changed(key);
  }

  @override
  V? remove(Object? key) {
    final removed = _entries.remove(key);
    if (removed != null) _changed(key as String);
    return removed;
  }

  @override
  void clear() {
    for (final key in _entries.keys) {
      _changed(key);
    }
    _entries.clear();
  }
}

/// Membership changes are durable. Repeated retirements are no-ops.
final class JournalSet extends SetBase<String> {
  JournalSet(this._changed);

  final void Function(String key) _changed;
  final _entries = <String>{};

  @override
  bool add(String value) {
    if (!_entries.add(value)) return false;
    _changed(value);
    return true;
  }

  @override
  bool remove(Object? value) {
    if (!_entries.remove(value)) return false;
    _changed(value as String);
    return true;
  }

  @override
  bool contains(Object? element) => _entries.contains(element);

  @override
  String? lookup(Object? element) => _entries.lookup(element);

  @override
  Iterator<String> get iterator => _entries.iterator;

  @override
  int get length => _entries.length;

  @override
  Set<String> toSet() => _entries.toSet();
}
