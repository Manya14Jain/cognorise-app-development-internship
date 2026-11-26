import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visiting_card/profile.dart';
import 'package:visiting_card/screens/skills_screen.dart';

Profile _profileNamed(String fullName) => Profile(
  fullName: fullName,
  headline: '',
  location: '',
  aboutParagraphs: const [],
  milestones: const [],
  skillGroups: const [],
  contacts: const [],
);

void main() {
  group('skillColumnsForWidth', () {
    test('uses one column on a phone-width screen', () {
      expect(skillColumnsForWidth(360), 1);
    });

    test('uses two columns on a tablet-width screen', () {
      expect(skillColumnsForWidth(700), 2);
    });

    test('uses three columns on a desktop-width screen', () {
      expect(skillColumnsForWidth(960), 3);
    });
  });

  group('Profile.initials', () {
    test('uses first and last word for a multi-word name', () {
      expect(_profileNamed('manya kumari sharma').initials, 'MS');
    });

    test('uses a single letter for a one-word name', () {
      expect(_profileNamed('  Manya ').initials, 'M');
    });
  });

  Future<(Offset, Offset)> firstTwoSkillCardPositions(
    WidgetTester tester,
    Size screenSize,
  ) async {
    tester.view.physicalSize = screenSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: SkillsScreen(profile: cardOwner)),
    );
    return (
      tester.getTopLeft(find.byType(Card).at(0)),
      tester.getTopLeft(find.byType(Card).at(1)),
    );
  }

  testWidgets('skill cards stack in one column on a phone', (tester) async {
    final (first, second) = await firstTwoSkillCardPositions(
      tester,
      const Size(360, 800),
    );

    expect(second.dx, first.dx);
    expect(second.dy, greaterThan(first.dy));
  });

  testWidgets('skill cards sit side by side on a desktop', (tester) async {
    final (first, second) = await firstTwoSkillCardPositions(
      tester,
      const Size(1280, 800),
    );

    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));
  });
}
