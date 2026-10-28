import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

Entry _e(String id) => Entry(id: id, title: id, type: 'lexical_seed');

void main() {
  late TrailCubit trail;
  final a = _e('a'), b = _e('b'), c = _e('c'), d = _e('d');

  setUp(() => trail = TrailCubit());
  tearDown(() => trail.close());

  List<String> ids() => trail.state.stops.map((s) => s.entry.id).toList();
  Entry? current() => trail.state.current?.entry;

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
    expect(current(), c);
    expect(trail.state.canGoBack, isTrue);
    expect(trail.state.canGoForward, isFalse);
  });

  test('back and forward move through the trail and stop at the ends', () {
    trail
      ..start(a)
      ..visit(b)
      ..back();
    expect(current(), a);
    expect(trail.state.canGoBack, isFalse);
    expect(trail.state.canGoForward, isTrue);
    trail.back();
    expect(current(), a);
    trail
      ..forward()
      ..forward();
    expect(current(), b);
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

  test('visiting the word on screen adds no step', () {
    trail
      ..start(a)
      ..visit(a);
    expect(ids(), <String>['a']);
    expect(trail.state.canGoBack, isFalse);
  });

  test('re-opening the word on screen only switches its view', () {
    trail
      ..start(a, works: true)
      ..visit(a);
    expect(ids(), <String>['a']);
    expect(trail.state.current!.works, isFalse);
  });

  test('a visit with no trail starts one', () {
    trail.visit(b);
    expect(ids(), <String>['b']);
  });

  test('each stop remembers its view; toggling is not a new step', () {
    trail
      ..start(a)
      ..toggleWorks()
      ..visit(b, works: true);
    expect(ids(), <String>['a', 'b']);
    expect(trail.state.current!.works, isTrue);
    trail.toggleWorks();
    expect(trail.state.current!.works, isFalse);
    trail.back();
    expect(trail.state.current!.works, isTrue);
    trail.forward();
    expect(trail.state.current!.works, isFalse);
  });

  test('root jumps to the first word and keeps the rest ahead', () {
    trail
      ..start(a)
      ..visit(b)
      ..root();
    expect(current(), a);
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
