import 'dart:async';

import 'package:flutter/foundation.dart';

// Serializes keystrokes and blocks later writes after a failure, preserving retry order.
class WorkoutSaveQueue extends ChangeNotifier {
  Future<void> _tail = Future.value();
  final _failed = <Future<void> Function()>[];
  final invalid = <String, String>{};
  int pending = 0;
  Object? error;
  bool _disposed = false;
  bool get isClean => pending == 0 && _failed.isEmpty && invalid.isEmpty;
  bool get hasFailed => _failed.isNotEmpty;
  Future<void> get settled => _tail;

  void validate(String key, String? message) {
    if (message == null) {
      invalid.remove(key);
    } else {
      invalid[key] = message;
    }
    _notify();
  }

  void forgetSets(Iterable<int> ids) {
    final prefixes = ids.map((id) => '$id/').toList();
    invalid.removeWhere((key, _) => prefixes.any(key.startsWith));
    _notify();
  }

  Future<bool> run(Future<void> Function() action) {
    final result = Completer<bool>();
    pending++;
    _notify();
    _tail = _tail.then((_) async {
      var saved = false;
      if (_failed.isNotEmpty) {
        _failed.add(action);
      } else {
        try {
          await action();
          saved = true;
        } catch (failure) {
          error = failure;
          _failed.add(action);
        }
      }
      pending--;
      _notify();
      result.complete(saved);
    });
    return result.future;
  }

  Future<void> retry() async {
    await settled;
    final actions = [..._failed];
    _failed.clear();
    error = null;
    for (final action in actions) {
      run(action);
    }
    await settled;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
