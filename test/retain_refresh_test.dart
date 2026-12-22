import 'package:flutter_test/flutter_test.dart';
import 'package:retain_refresh/retain_refresh.dart';

void main() {
  test('a failure preserves the previous successful value', () async {
    var calls = 0;
    final state = RetainRefresh<int>(() async {
      if (++calls > 1) throw StateError('offline');
      return 42;
    });
    await state.refresh();
    await state.refresh(maxAge: const Duration(minutes: 1));
    expect(calls, 1);
    await state.refresh(force: true);
    expect(state.error, isA<StateError>());
    expect(state.value, 42);
    state.clear();
    expect(state.hasValue, isFalse);
    state.dispose();
  });
}
