import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';
import 'package:lexomasticon/features/funnel/domain/review_list.dart';

ReviewMeta _meta(String id, String title, {bool blocked = false}) => ReviewMeta(
  id: id,
  slug: title.toLowerCase(),
  title: title,
  source: 'funnel/inbox/$title.md',
  piece: 0,
  problems: <FunnelProblem>[
    if (blocked) const FunnelProblem(ProblemCode.notAnEntry),
    const FunnelProblem(ProblemCode.linkWithoutEntry, 'peckish'),
  ],
);

String _id(int n) => 'r${n.toRadixString(16).padLeft(32, '0')}';

void main() {
  test('a word followed by cut words says so on its issue line', () {
    final ReviewMeta m = ReviewMeta(
      id: _id(3),
      slug: 'imprecate',
      title: 'imprecate',
      source: 'funnel/inbox/19.md',
      piece: 1,
      problems: const <FunnelProblem>[
        FunnelProblem(ProblemCode.wordsCutAfterVersioning, 'andouille, kvell'),
      ],
    );
    expect(
      issueLine(m),
      '- [ ] ${_id(3)} · imprecate · 2 more words after it were cut: '
      'upload them again',
    );
    expect(tickedIds(issueLine(m, ticked: true)), <String>{_id(3)});
    final ReviewMeta one = ReviewMeta(
      id: _id(4),
      slug: 'alpha',
      title: 'alpha',
      source: 'funnel/inbox/a.md',
      piece: 0,
      problems: const <FunnelProblem>[
        FunnelProblem(ProblemCode.wordsCutAfterVersioning, 'kvell'),
      ],
    );
    expect(
      issueLine(one),
      endsWith('1 more word after it was cut: upload them again'),
    );
    expect(problemText(m.problems.single), contains('andouille, kvell'));
  });

  group('ReviewId', () {
    test('generates r + 32 lowercase hex, all different', () {
      final Random rng = Random(1);
      final Set<String> ids = <String>{
        for (int i = 0; i < 1000; i++) generateReviewId(rng),
      };
      expect(ids, hasLength(1000));
      expect(ids.every(isReviewId), isTrue);
    });

    test('only the exact format is valid', () {
      expect(isReviewId(_id(1)), isTrue);
      expect(isReviewId('r0123abcd'), isFalse, reason: 'old 8-hex');
      expect(isReviewId(_id(1).substring(0, 20)), isFalse);
      expect(isReviewId(_id(1).toUpperCase()), isFalse);
      expect(isReviewId('${_id(1)}x'), isFalse);
      expect(isReviewId('../${_id(1)}'), isFalse);
    });
  });

  group('issue lines', () {
    test('a tickable line: id right after the box, then the title', () {
      expect(issueLine(_meta(_id(1), 'hungry')), '- [ ] ${_id(1)} · hungry');
      expect(
        issueLine(_meta(_id(1), 'hungry'), ticked: true),
        '- [x] ${_id(1)} · hungry',
      );
    });

    test('a blocked word has no box and says it needs fixing', () {
      final String line = issueLine(_meta(_id(2), 'junk', blocked: true));
      expect(line, '- ${_id(2)} · junk · needs fixing');
      // Nothing to tick. (A box typed in by hand is refused at approval,
      // which re-checks the blocking rules: see funnel_runner_test.)
      expect(tickedIds(line), isEmpty);
    });

    test('titles become one safe, short line', () {
      expect(displayTitle('two\r\nlines\nhere'), 'two lines here');
      expect(
        displayTitle('[x](y) *b* _i_ `c` #h @gerard <t> a|b'),
        r'\[x\]\(y\) \*b\* \_i\_ \`c\` \#h \@gerard \<t\> a\|b',
      );
      final String long = displayTitle('a' * 70000);
      expect(long.length, lessThanOrEqualTo(81));
      expect(long.endsWith('…'), isTrue);
    });

    test('a title holding another id or a task line cannot add a tick', () {
      final String sneaky = '- [x] ${_id(9)} · x\n- [x] ${_id(8)}';
      final String body =
          '${issueLine(_meta(_id(1), sneaky), ticked: true)}\n'
          '${issueLine(_meta(_id(2), 'word'))}';
      expect(body.split('\n'), hasLength(2));
      expect(tickedIds(body), isEmpty, reason: 'two ids on one line');
    });
  });

  group('tickedIds', () {
    test('reads only exact canonical ticked lines', () {
      final String body = <String>[
        '- [x] ${_id(1)} · alpha',
        '- [X] ${_id(2)} · beta',
        '- [ ] ${_id(3)} · gamma',
        '* [x] ${_id(4)} · bullet star',
        '- [x] r0123abcd · old id',
        '  - [x] ${_id(5)} · indented',
        '- [x] ${_id(6)}x · glued',
      ].join('\r\n');
      expect(tickedIds(body), <String>{_id(1), _id(2)});
    });
  });

  group('packing', () {
    test(
      '720 long words fit in bodies under 60,000 UTF-8 bytes, each id once',
      () {
        final List<ReviewMeta> items = <ReviewMeta>[
          for (int i = 0; i < 720; i++)
            _meta(_id(i), 'ü' * 200, blocked: i.isEven),
        ];
        final List<String> bodies = packIssueBodies(items, const <String>{});
        expect(bodies.length, greaterThan(1));
        for (final String b in bodies) {
          expect(utf8.encode(b).length, lessThan(kIssueBodyCap));
        }
        final String all = bodies.join('\n');
        for (int i = 0; i < 720; i++) {
          expect(RegExp(_id(i)).allMatches(all), hasLength(1));
        }
      },
    );

    test('ticks already made are kept when the list is redrawn', () {
      final List<ReviewMeta> items = <ReviewMeta>[
        _meta(_id(1), 'alpha'),
        _meta(_id(2), 'beta'),
      ];
      final List<String> bodies = packIssueBodies(items, <String>{_id(2)});
      expect(tickedIds(bodies.single), <String>{_id(2)});
    });

    test('library duplicates first, then words waiting twice, then the '
        'rest, each under its heading (client 1 Dec)', () {
      ReviewMeta withProblem(int n, String t, FunnelProblem p) => ReviewMeta(
        id: _id(n),
        slug: t,
        title: t,
        source: 'funnel/inbox/x.md',
        piece: n,
        problems: <FunnelProblem>[p],
      );
      final List<ReviewMeta> items = <ReviewMeta>[
        _meta(_id(1), 'alpha'),
        withProblem(
          2,
          'love',
          const FunnelProblem(ProblemCode.duplicateOfLibrary, 'love'),
        ),
        withProblem(
          3,
          'zeta',
          FunnelProblem(ProblemCode.alreadyOnReview, _id(4)),
        ),
        _meta(_id(5), 'beta'),
      ];
      final String body = packIssueBodies(
        items,
        const <String>{},
        stats:
            'Library: 531 words · waiting: 4 · added through the funnel: 280',
      ).single;
      final List<String> order = <String>[
        'Library: 531 words · waiting: 4 · added through the funnel: 280',
        '### Already in the library (1)',
        '· love',
        '### Waiting twice (1)',
        '· zeta',
        '### New words (2)',
        '· alpha',
        '· beta',
      ];
      int at = -1;
      for (final String o in order) {
        final int i = body.indexOf(o);
        expect(i, greaterThan(at), reason: o);
        at = i;
      }
    });

    test('a heading never pushes a body over the cap or stands alone', () {
      // Review F3: 186 duplicates with 72-letter titles end the first body
      // just under the cap, where the next heading used to overflow it.
      final List<ReviewMeta> items = <ReviewMeta>[
        for (int i = 0; i < 186; i++)
          ReviewMeta(
            id: _id(i),
            slug: 'w',
            title: 'a' * 72,
            source: 's',
            piece: i,
            problems: const <FunnelProblem>[
              FunnelProblem(ProblemCode.duplicateOfLibrary, 'w'),
            ],
          ),
        for (int i = 186; i < 196; i++) _meta(_id(i), 'b'),
      ];
      final List<String> bodies = packIssueBodies(items, const <String>{});
      for (final String b in bodies) {
        expect(utf8.encode(b).length, lessThan(kIssueBodyCap));
        final List<String> lines = b.trimRight().split('\n');
        expect(lines.last, isNot(startsWith('###')));
      }
      expect(RegExp('### New words').allMatches(bodies.join()), hasLength(1));
    });

    test('only the headings that have words are drawn', () {
      final String body = packIssueBodies(<ReviewMeta>[
        _meta(_id(1), 'alpha'),
      ], const <String>{}).single;
      expect(body, isNot(contains('Already in the library (')));
      expect(body, isNot(contains('Waiting twice')));
      expect(body, contains('### New words (1)'));
    });

    test('no items, no bodies', () {
      expect(packIssueBodies(const <ReviewMeta>[], const <String>{}), isEmpty);
    });
  });

  test('meta.json round-trips', () {
    final ReviewMeta m = _meta(_id(7), 'hungry', blocked: true);
    final ReviewMeta back = ReviewMeta.fromJson(
      jsonDecode(jsonEncode(m.toJson())) as Map<String, Object?>,
    );
    expect(back.id, m.id);
    expect(back.slug, 'hungry');
    expect(back.blocking, isTrue);
    expect(back.problems.map((p) => '$p'), m.problems.map((p) => '$p'));
  });

  group('run report comment', () {
    ReviewMeta meta(String title, List<FunnelProblem> problems) => ReviewMeta(
      id: 'r${'0' * 32}',
      slug: title,
      title: title,
      source: 'funnel/inbox/a.md',
      piece: 0,
      problems: problems,
    );

    test('nothing added, dropped or discarded: no comment', () {
      expect(
        runReport(
          mention: '@owner',
          added: const <String>[],
          discarded: const <String>[],
          dropped: const <String>[],
          waiting: <ReviewMeta>[
            meta('finesse', const <FunnelProblem>[
              FunnelProblem(ProblemCode.duplicateOfLibrary, 'finesse'),
            ]),
          ],
        ),
        isNull,
      );
    });

    test('lists what was added, dropped and what waits for the owner', () {
      final String r = runReport(
        mention: '@owner',
        added: const <String>['koinonia', 'kenopsia'],
        discarded: const <String>['charm'],
        dropped: const <String>['yowl'],
        waiting: <ReviewMeta>[
          meta('finesse', const <FunnelProblem>[
            FunnelProblem(ProblemCode.duplicateOfLibrary, 'finesse'),
          ]),
          meta('notes_1', const <FunnelProblem>[
            FunnelProblem(ProblemCode.notAnEntry),
          ]),
        ],
      )!;
      expect(r, startsWith('@owner '));
      expect(r, contains('**Added to the library (2):** koinonia, kenopsia'));
      expect(r, contains('discard tick (1):** charm'));
      expect(r, contains('(1):** yowl'));
      expect(r, contains('tick replace or discard (1):** finesse'));
      expect(r, contains(r'needs fixing (1):** notes\_1'));
    });
  });
}
