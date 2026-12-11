import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/screens/gallery/sections/forms_section.dart';
import 'package:state/shared/widgets/forms/app_date_picker_field.dart';
import 'package:state/shared/widgets/forms/app_dropdown.dart';

import '../../../helpers/pump_app.dart';

void main() {
  void bigView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final brightness in Brightness.values) {
    testWidgets('FormsGallerySection renders in ${brightness.name} theme', (
      tester,
    ) async {
      bigView(tester);
      await tester.pumpApp(
        const SingleChildScrollView(child: FormsGallerySection()),
        brightness: brightness,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Sign-up form'), findsOneWidget);
      expect(find.text('Customization'), findsOneWidget);
    });
  }

  testWidgets('submit validates, reset clears errors', (tester) async {
    bigView(tester);
    await tester.pumpApp(
      const SingleChildScrollView(child: FormsGallerySection()),
    );
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('You must accept to continue'), findsOneWidget);
    expect(find.text('Please fix the errors in the form'), findsOneWidget);

    await tester.ensureVisible(find.text('Reset'));
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required'), findsNothing);
  });

  testWidgets('filled form submits and shows values dialog', (tester) async {
    bigView(tester);
    await tester.pumpApp(
      const SingleChildScrollView(child: FormsGallerySection()),
    );
    Finder field(String label) => find
        .ancestor(
          of: find.text(label, findRichText: true),
          matching: find.byType(TextField),
        )
        .first;

    await tester.enterText(field('Full name *'), 'Ada Lovelace');
    await tester.enterText(field('Email *'), 'ada@example.com');
    await tester.enterText(field('Password *'), 'Sup3r\$ecret!');
    await tester.enterText(field('Confirm password *'), 'Sup3r\$ecret!');

    await tester.tap(find.byType(AppDropdown<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Germany').last);
    await tester.pumpAndSettle();

    // Date of birth: switch to input mode and type a date.
    await tester.tap(find.byType(AppDatePickerField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.byType(TextField),
      ),
      '01/02/1990',
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I accept the terms and conditions *'));
    await tester.pump();

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Sign-up submitted'), findsOneWidget);
    expect(find.text('Germany', findRichText: true), findsWidgets);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Sign-up submitted'), findsNothing);
  });

  testWidgets('debounced search demo updates', (tester) async {
    bigView(tester);
    await tester.pumpApp(
      const SingleChildScrollView(child: FormsGallerySection()),
    );
    final search = find.ancestor(
      of: find.text('Search components'),
      matching: find.byType(TextField),
    );
    await tester.enterText(search, 'chip');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Searching for "chip"'), findsOneWidget);
  });
}
