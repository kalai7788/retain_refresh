import 'package:flutter/foundation.dart';

/// Refresh a resource while keeping the last successful value visible.
class RetainRefresh<T> extends ChangeNotifier {
  RetainRefresh(this.load);
  final Future<T> Function() load;
  int _revision = 0;
  T? _value;
  Object? _error;
  bool _hasValue = false, _running = false, _closed = false;
  DateTime? _updated;

  T? get value => _value;
  bool get hasValue => _hasValue;
  Object? get error => _error;
  bool get refreshing => _running;
  DateTime? get updatedAt => _updated;

  /// Skip fresh results or an in-flight call unless forced.
  Future<void> refresh({Duration maxAge = Duration.zero, bool force = false}) async {
    if (_closed) return;
    final last = _updated;
    if (!force && (_running || (last != null && maxAge > Duration.zero &&
        DateTime.now().difference(last) < maxAge))) return;
    final ticket = ++_revision;
    _running = true;
    _error = null;
    notifyListeners();
    try {
      final data = await load();
      if (ticket != _revision) return;
      _value = data;
      _updated = DateTime.now();
      _hasValue = true;
    } catch (e) {
      if (ticket == _revision) _error = e;
    } finally {
      if (ticket == _revision) {
        _running = false;
        notifyListeners();
      }
    }
  }

  /// Clear in-memory data and ignore outstanding requests.
  void clear() {
    if (_closed) return;
    _revision++;
    _value = null;
    _updated = null;
    _error = null;
    _running = _hasValue = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    _revision++;
    super.dispose();
  }
}
