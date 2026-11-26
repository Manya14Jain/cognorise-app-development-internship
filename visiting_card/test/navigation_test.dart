import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visiting_card/app.dart';
import 'package:visiting_card/profile.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(VisitingCardApp(profile: cardOwner));
  }

  testWidgets('home shows the owner name and headline', (tester) async {
    await pumpApp(tester);

    expect(find.text(cardOwner.fullName), findsOneWidget);
    expect(find.text(cardOwner.headline), findsOneWidget);
  });

  testWidgets('about tile opens the About screen and back returns home', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(find.text(cardOwner.aboutParagraphs.first), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(cardOwner.headline), findsOneWidget);
  });

  testWidgets('skills tile opens a screen listing every skill', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Skills'));
    await tester.pumpAndSettle();

    for (final skill in cardOwner.skillGroups.expand((g) => g.skills)) {
      expect(find.widgetWithText(Chip, skill), findsOneWidget);
    }
  });

  testWidgets('contact tile opens a screen listing every contact', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Contact'));
    await tester.pumpAndSettle();

    for (final contact in cardOwner.contacts) {
      expect(find.text(contact.displayValue), findsOneWidget);
    }
  });
}
