import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_family/data/family_data.dart';
import 'package:zerotrust_family/data/privacy.dart';
import 'package:zerotrust_family/ui/circle_page.dart';

import 'support/app.dart';
import 'support/phone.dart';

LocalItem item(String id, Map<String, Object?>? json, {bool deleted = false}) =>
    LocalItem(
      itemId: id,
      updatedAt: DateTime(2026, 12, 7),
      json: json,
      deleted: deleted,
    );

void main() {
  final checked = DateTime(2026, 12, 7, 9, 30);
  final summary = PrivacySummary(score: 82, open: 3, checkedAt: checked);

  group('the item in the circle', () {
    test('holds only the score, the count and when', () {
      final json = PrivacyItem.toJson(summary);
      expect(json.keys, unorderedEquals(['kind', 'score', 'open', 'at']));
      expect(PrivacyItem.itemId(dad), 'family.me/$dad/privacy');
      final read = PrivacyItem.readAll([item(PrivacyItem.itemId(dad), json)]);
      expect(read[dad]!.score, 82);
      expect(read[dad]!.open, 3);
      expect(read[dad]!.at, checked);
    });

    test('deleted, foreign, newer or broken items are not shown', () {
      final good = PrivacyItem.toJson(summary);
      final read = PrivacyItem.readAll([
        item(PrivacyItem.itemId(dad), good, deleted: true),
        item('family.me/$mum/device/d1', good),
        item('family.me/$teen/privacy', {...good, 'kind': 'family.other'}),
        item('family.me/$mum/privacy', {...good, 'score': 140}),
        item('family.me//privacy', good),
        item('tasks/item/x', good),
      ]);
      expect(read, isEmpty);
    });

    test("ZT Privacy's answer: score, count and when, or nothing", () {
      final s = PrivacySummary.fromValues({
        'score': '61',
        'open': '0',
        'checked_at': '${checked.millisecondsSinceEpoch}',
      })!;
      expect((s.score, s.open, s.checkedAt), (61, 0, checked));
      expect(PrivacySummary.fromValues({'summary': '1'}), isNull);
      expect(
        PrivacySummary.fromValues({
          'score': '61',
          'open': '-2',
          'checked_at': '1',
        }),
        isNull,
      );
    });

    test('a shown score is brought up to date only by a newer check', () {
      final shown = MemberPrivacy(userId: mum, score: 70, open: 5, at: checked);
      expect(PrivacyShareActions.needsRefresh(shown, summary), isFalse);
      expect(
        PrivacyShareActions.needsRefresh(
          shown,
          PrivacySummary(
            score: 90,
            open: 1,
            checkedAt: checked.add(const Duration(hours: 1)),
          ),
        ),
        isTrue,
      );
    });
  });

  group('on the circle page', () {
    late FamilyData family;
    setUp(() async {
      family = FamilyData(
        ready: true,
        loading: false,
        circles: [
          circleOf('c1', 'Sagrons', [
            await member(mum, 'Mum', role: SpaceRole.admin),
            await member(dad, 'Dad', seed: 2),
            await member(teen, 'Noa', seed: 3),
          ]),
        ],
      );
    });

    Future<void> open(
      WidgetTester tester, {
      PrivacyReading privacy = const NoPrivacyApp(),
      Map<String, MemberPrivacy> shown = const {},
      Locale locale = ZtLanguages.english,
      Size size = const Size(360, 3000),
      double textScale = 1,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        app(
          const CirclePage(spaceId: 'c1'),
          family: family,
          privacy: privacy,
          privacyShown: shown,
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('without ZT Privacy and no one showing, no card', (
      tester,
    ) async {
      await open(tester);
      expect(find.byKey(const Key('privacy-card')), findsNothing);
    });

    testWidgets('lists who shows a score, under the members, never more', (
      tester,
    ) async {
      await open(
        tester,
        shown: {
          dad: MemberPrivacy(userId: dad, score: 74, open: 2, at: checked),
        },
      );
      final card = find.byKey(const Key('privacy-card'));
      expect(card, findsOneWidget);
      expect(
        tester.getRect(card).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byKey(const Key('member-$teen'))).bottom,
        ),
      );
      expect(find.byKey(const Key('privacy-$dad')), findsOneWidget);
      expect(find.byKey(const Key('privacy-$teen')), findsNothing);
      expect(
        find.text('Score 74 · 2 things to look at · Dec 7'),
        findsOneWidget,
      );
      // No ZT Privacy on this phone: nothing to turn on.
      expect(find.byKey(const Key('privacy-show-mine')), findsNothing);
    });

    testWidgets('turning mine on and off', (tester) async {
      await open(tester, privacy: PrivacyScore(summary));
      final toggle = find.byKey(const Key('privacy-show-mine'));
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(privacyActions.calls, ['show c1']);
    });

    testWidgets('says to open ZT Privacy when it has no score yet', (
      tester,
    ) async {
      await open(tester, privacy: const NoPrivacyScore());
      privacyActions.showWorks = false;
      await tester.tap(find.byKey(const Key('privacy-show-mine')));
      await tester.pump();
      expect(find.text('Open ZT Privacy once first.'), findsOneWidget);
    });

    testWidgets('mine shown: switched on, brought up to date, can be hidden', (
      tester,
    ) async {
      await open(
        tester,
        privacy: PrivacyScore(summary),
        shown: {
          mum: MemberPrivacy(
            userId: mum,
            score: 60,
            open: 6,
            at: checked.subtract(const Duration(days: 2)),
          ),
        },
      );
      expect(find.text('Mum (you)'), findsWidgets);
      final toggle = find.byKey(const Key('privacy-show-mine'));
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
      expect(privacyActions.calls, ['refresh c1']);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(privacyActions.calls, ['refresh c1', 'hide c1']);
    });

    testWidgets(
      'mine shown, no ZT Privacy on this phone: can still be hidden',
      (tester) async {
        await open(
          tester,
          shown: {
            mum: MemberPrivacy(userId: mum, score: 60, open: 6, at: checked),
          },
        );
        final toggle = find.byKey(const Key('privacy-show-mine'));
        expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(privacyActions.calls, ['hide c1']);
      },
    );

    testWidgets('Hebrew on a small phone with big text fits', (tester) async {
      await open(
        tester,
        privacy: PrivacyScore(summary),
        shown: {
          dad: MemberPrivacy(userId: dad, score: 74, open: 1, at: checked),
        },
        locale: ZtLanguages.hebrew,
        size: const Size(320, 4000),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('פרטיות'), findsOneWidget);
      expect(find.textContaining('דבר אחד לבדוק'), findsOneWidget);
      final rect = tester.getRect(find.byKey(const Key('privacy-card')));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320));
      final toggle = tester.getRect(find.byKey(const Key('privacy-show-mine')));
      expect(toggle.right, lessThanOrEqualTo(320 - 16));
    });
  });
}
