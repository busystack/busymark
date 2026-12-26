import 'dart:async';

import '../domain/notes_models.dart';
import '../domain/notes_write_policy.dart';
import 'notes_repository.dart';

enum NotesSyncTrigger {
  opening,
  localChange,
  manual,
  focus,
  poll,
  retry,
  recovery,
}

abstract interface class NotesScheduledTask {
  void cancel();
}

class _TimerTask implements NotesScheduledTask {
  _TimerTask(Duration delay, void Function() callback)
    : timer = Timer(delay, callback);
  final Timer timer;
  @override
  void cancel() => timer.cancel();
}

typedef NotesSchedule = NotesScheduledTask Function(Duration, void Function());

/// Scheduling only. The repository remains the sole synchronization engine.
class NotesSyncCoordinator {
  NotesSyncCoordinator(
    this.repository, {
    DateTime Function()? clock,
    NotesSchedule? schedule,
    this.onError,
  }) : clock = clock ?? DateTime.now,
       schedule = schedule ?? _TimerTask.new;
  final NotesRepository repository;
  final DateTime Function() clock;
  final NotesSchedule schedule;
  final void Function(Object, StackTrace)? onError;
  static const pollInterval = Duration(seconds: 60);
  static const focusCoalescing = Duration(seconds: 10);
  static const retryIntervals = notesRetryIntervals;
  String? _account;
  bool _visible = true;
  bool _disposed = false;
  int _generation = 0;
  Future<void>? _running;
  int? _runningGeneration;
  bool _followup = false;
  bool _manual = false;
  bool _writes = false;
  bool _capabilities = false;
  bool _readWasOffline = false;
  int _accountRetryCount = 0;
  DateTime? _accountRetryAt;
  DateTime? _completed;
  NotesScheduledTask? _poll;
  NotesScheduledTask? _retry;

  void setActiveAccount(String? id) {
    if (_disposed || id == _account) return;
    _generation++;
    _account = id;
    _poll?.cancel();
    _poll = null;
    _retry?.cancel();
    _retry = null;
    _followup = false;
    _manual = false;
    _writes = false;
    _capabilities = false;
    _completed = null;
    _accountRetryAt = null;
    _accountRetryCount = 0;
    _readWasOffline = false;
    _armPoll();
  }

  void setVisible(bool visible) {
    if (_disposed || visible == _visible) return;
    _visible = visible;
    _poll?.cancel();
    _poll = null;
    if (visible) {
      _background(NotesSyncTrigger.focus);
      _armPoll();
    }
  }

  void focused() => _background(NotesSyncTrigger.focus);

  Future<void> request(NotesSyncTrigger trigger) {
    if (_disposed || _account == null) return Future.value();
    if ((trigger == NotesSyncTrigger.focus ||
            trigger == NotesSyncTrigger.poll) &&
        !_visible) {
      return Future.value();
    }
    if (trigger == NotesSyncTrigger.focus &&
        _completed != null &&
        clock().difference(_completed!) < focusCoalescing) {
      return _running ?? Future.value();
    }
    final writes = {
      NotesSyncTrigger.opening,
      NotesSyncTrigger.localChange,
      NotesSyncTrigger.manual,
      NotesSyncTrigger.retry,
    }.contains(trigger);
    _writes |= writes;
    _manual |= trigger == NotesSyncTrigger.manual;
    _capabilities |= {
      NotesSyncTrigger.opening,
      NotesSyncTrigger.manual,
      NotesSyncTrigger.recovery,
    }.contains(trigger);
    if (_running != null && _runningGeneration == _generation) {
      if (writes) {
        _followup = true;
      }
      return _running!;
    }
    final id = _account!;
    final generation = _generation;
    _runningGeneration = generation;
    late final Future<void> task;
    task = _run(id, generation, _running).whenComplete(() {
      if (identical(_running, task)) {
        _running = null;
        _runningGeneration = null;
      }
      if (!_disposed && generation == _generation) _armPoll();
    });
    _running = task;
    return task;
  }

  Future<void> _run(String id, int generation, Future<void>? previous) async {
    if (previous != null) {
      // A reactivated account may have the same ID. Wait for its old pass to
      // leave the repository before starting this generation's own request.
      try {
        await previous;
      } on Object {
        // The previous caller receives its own error.
      }
      if (_disposed || generation != _generation) return;
    }
    try {
      await _runPasses(id, generation);
    } on NotesException catch (error) {
      if (!_disposed && generation == _generation) {
        await repository.reportSynchronizationFailure(id, error);
      }
    }
    // An unexpected storage failure can leave a past deadline unchanged.
    // Only a completed pass may arm another immediate retry.
    if (!_disposed && generation == _generation) _armRetry();
  }

  Future<void> _runPasses(String id, int generation) async {
    do {
      _followup = false;
      final manual = _manual;
      final writes = _writes;
      final capabilities = _capabilities;
      _manual = false;
      _writes = false;
      _capabilities = false;
      if (manual) {
        _accountRetryCount = 0;
        _accountRetryAt = null;
        await repository.retryWrites(id);
        if (_disposed || generation != _generation) return;
      }
      await repository.synchronize(
        id,
        allowWrites: true,
        onlyFreshWrites: !writes,
        refreshCapabilities: capabilities,
      );
      if (_disposed ||
          generation != _generation ||
          repository.accountById(id) == null) {
        return;
      }
      final error = repository.accountError(id);
      if (error?.code == NotesFailureCode.network) _readWasOffline = true;
      if (error == null) {
        _completed = clock();
        _accountRetryCount = 0;
        _accountRetryAt = null;
        if (_readWasOffline) {
          _readWasOffline = false;
          await repository.recoverNetworkWrites(id);
          if (_disposed || generation != _generation) return;
          _writes = true;
          _capabilities = true;
          _followup = true;
        }
      }
      await repository.refreshDisplayedMedia(force: manual);
    } while (_followup && !_disposed && generation == _generation);
  }

  void _armPoll() {
    if (_disposed || !_visible || _account == null || _poll != null) return;
    final generation = _generation;
    late final NotesScheduledTask poll;
    poll = schedule(pollInterval, () {
      if (_disposed || generation != _generation || _poll != poll) return;
      _poll = null;
      // Authenticated collection reads are also bounded connectivity probes.
      _background(
        _readWasOffline ? NotesSyncTrigger.recovery : NotesSyncTrigger.poll,
      );
      _armPoll();
    });
    _poll = poll;
  }

  void _armRetry() {
    _retry?.cancel();
    _retry = null;
    final id = _account;
    if (_disposed || id == null) return;
    final failure = repository.accountError(id);
    final now = clock();
    DateTime? due;
    if (failure != null) {
      if (!failure.retryable || _accountRetryCount >= retryIntervals.length) {
        return;
      }
      _accountRetryAt ??= now.add(
        Duration(seconds: retryIntervals[_accountRetryCount]),
      );
      due = _accountRetryAt!;
      final deadline = failure.retryNotBefore;
      if (deadline != null && deadline.isAfter(due)) due = deadline;
    } else {
      due = repository.nextWriteRetry(id);
    }
    if (due == null) return;
    final generation = _generation;
    late final NotesScheduledTask retry;
    retry = schedule(
      due.isAfter(now) ? due.difference(now) : Duration.zero,
      () {
        if (_disposed || generation != _generation || _retry != retry) return;
        _retry = null;
        if (failure != null) {
          _accountRetryCount++;
          _accountRetryAt = null;
        }
        _background(NotesSyncTrigger.retry);
      },
    );
    _retry = retry;
  }

  void _background(NotesSyncTrigger trigger) {
    unawaited(
      request(trigger).catchError((Object error, StackTrace stack) {
        onError?.call(error, stack);
      }),
    );
  }

  void removeAccount(String id) {
    if (_account == id) setActiveAccount(null);
  }

  void dispose() {
    _disposed = true;
    _generation++;
    _poll?.cancel();
    _retry?.cancel();
    _account = null;
    _followup = false;
  }
}
