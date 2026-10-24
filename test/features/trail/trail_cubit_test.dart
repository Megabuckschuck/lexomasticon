import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

Entry _e(String id) => Entry(id: id, title: id, type: 'lexical_seed');

void main() {
  late TrailCubit trail;
  final a = _e('a'), b = _e('b'), c = _e('c'), d = _e('d');

  setUp(() => trail = TrailCubit());
  tearDown(() => trail.close());

  List<String> ids() => trail.state.entries.map((e) => e.id).toList();

  test('starts empty: nothing on screen, nowhere to go', () {
    expect(trail.state.current, isNull);
    expect(trail.state.canGoBack, isFalse);
    expect(trail.state.canGoForward, isFalse);
  });

  test('start, then visits go forward in order', () {
    trail
      ..start(a)
      ..visit(b)
      ..visit(c);
    expect(ids(), <String>['a', 'b', 'c']);
    expect(trail.state.current, c);
    expect(trail.state.canGoBack, isTrue);
    expect(trail.state.canGoForward, isFalse);
  });

  test('back and forward move through the trail and stop at the ends', () {
    trail
      ..start(a)
      ..visit(b)
      ..back();
    expect(trail.state.current, a);
    expect(trail.state.canGoBack, isFalse);
    expect(trail.state.canGoForward, isTrue);
    trail.back();
    expect(trail.state.current, a);
    trail
      ..forward()
      ..forward();
    expect(trail.state.current, b);
  });

  test('a visit after going back drops the words ahead', () {
    trail
      ..start(a)
      ..visit(b)
      ..visit(c)
      ..back()
      ..back()
      ..visit(d);
    expect(ids(), <String>['a', 'd']);
    expect(trail.state.canGoForward, isFalse);
  });

  test('visiting the word on screen changes nothing', () {
    trail
      ..start(a)
      ..visit(a);
    expect(ids(), <String>['a']);
  });

  test('a visit with no trail starts one', () {
    trail.visit(b);
    expect(ids(), <String>['b']);
    expect(trail.state.isAtRoot, isTrue);
  });

  test('root jumps to the first word and keeps the rest ahead', () {
    trail
      ..start(a)
      ..visit(b)
      ..visit(c)
      ..root();
    expect(trail.state.current, a);
    expect(trail.state.root, a);
    expect(trail.state.canGoForward, isTrue);
  });

  test('start replaces the old trail and clear ends it', () {
    trail
      ..start(a)
      ..visit(b)
      ..start(c);
    expect(ids(), <String>['c']);
    trail.clear();
    expect(trail.state.current, isNull);
    expect(trail.state.root, isNull);
  });
}
