import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/forms/app_checkbox.dart';
import 'package:state/shared/widgets/forms/app_checkbox_form_field.dart';
import 'package:state/shared/widgets/forms/app_date_picker_field.dart';
import 'package:state/shared/widgets/forms/app_dropdown.dart';
import 'package:state/shared/widgets/forms/app_password_field.dart';
import 'package:state/shared/widgets/forms/app_radio_group.dart';
import 'package:state/shared/widgets/forms/app_range_slider.dart';
import 'package:state/shared/widgets/forms/app_search_field.dart';
import 'package:state/shared/widgets/forms/app_slider.dart';
import 'package:state/shared/widgets/forms/app_text_field.dart';
import 'package:state/shared/widgets/forms/app_time_picker_field.dart';
import 'package:state/shared/widgets/forms/app_validators.dart';

import '../../../helpers/pump_app.dart';

/// Wraps [child] in a Form and returns the form key.
Future<GlobalKey<FormState>> _pumpForm(
  WidgetTester tester,
  Widget child,
) async {
  final key = GlobalKey<FormState>();
  await tester.pumpApp(
    SingleChildScrollView(
      child: Form(key: key, child: child),
    ),
  );
  return key;
}

void main() {
  group('AppTextField', () {
    testWidgets('required marker and validation', (tester) async {
      final key = await _pumpForm(
        tester,
        const AppTextField(label: 'Name', isRequired: true),
      );
      expect(find.text('Name *', findRichText: true), findsOneWidget);
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Name is required'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Ada');
      expect(key.currentState!.validate(), isTrue);
    });

    testWidgets('custom validator runs after required', (tester) async {
      final key = await _pumpForm(
        tester,
        AppTextField(
          label: 'Email',
          isRequired: true,
          validator: AppValidators.email(),
        ),
      );
      await tester.enterText(find.byType(TextFormField), 'bad');
      key.currentState!.validate();
      await tester.pump();
      expect(find.text(AppValidationMessages.email), findsOneWidget);
    });

    testWidgets('onChanged / onSubmitted and disabled', (tester) async {
      String? changed;
      String? submitted;
      await tester.pumpApp(
        Column(
          children: [
            AppTextField(
              label: 'A',
              onChanged: (v) => changed = v,
              onSubmitted: (v) => submitted = v,
            ),
            const AppTextField(label: 'B', enabled: false),
          ],
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'hi');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(changed, 'hi');
      expect(submitted, 'hi');
      final disabled = tester.widget<TextField>(find.byType(TextField).last);
      expect(disabled.enabled, isFalse);
    });

    testWidgets('multiline shows counter and uses 3-6 lines', (tester) async {
      await tester.pumpApp(const AppTextField.multiline(label: 'Bio'));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.minLines, 3);
      expect(field.maxLines, 6);
      expect(field.keyboardType, TextInputType.multiline);
      expect(find.text('0'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'hello');
      await tester.pump();
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('multiline with maxLength shows n/max', (tester) async {
      await tester.pumpApp(
        const AppTextField.multiline(label: 'Bio', maxLength: 50),
      );
      expect(find.text('0/50'), findsOneWidget);
    });
  });

  group('AppPasswordField', () {
    testWidgets('toggles visibility with tooltips', (tester) async {
      await tester.pumpApp(const AppPasswordField());
      TextField field() => tester.widget<TextField>(find.byType(TextField));
      expect(field().obscureText, isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(field().obscureText, isFalse);
      expect(find.byTooltip('Hide password'), findsOneWidget);
    });

    testWidgets('strength indicator updates', (tester) async {
      await tester.pumpApp(const AppPasswordField(showStrengthIndicator: true));
      expect(find.text('Strength: Empty'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(find.text('Strength: Weak'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Abcdefgh123!xyz');
      await tester.pump();
      expect(find.text('Strength: Strong'), findsOneWidget);
    });
  });

  group('AppSearchField', () {
    testWidgets('debounces onChanged and shows clear button', (tester) async {
      final calls = <String>[];
      var cleared = false;
      await tester.pumpApp(
        AppSearchField(
          debounce: const Duration(milliseconds: 300),
          onChanged: calls.add,
          onCleared: () => cleared = true,
        ),
      );
      expect(find.byTooltip('Clear search'), findsNothing);
      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'ab');
      await tester.pump(const Duration(milliseconds: 100));
      expect(calls, isEmpty);
      await tester.pump(const Duration(milliseconds: 300));
      expect(calls, ['ab']);
      expect(find.byTooltip('Clear search'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(calls.last, '');
      expect(cleared, isTrue);
      expect(find.byTooltip('Clear search'), findsNothing);
    });

    testWidgets('submit fires immediately and cancels pending debounce', (
      tester,
    ) async {
      final calls = <String>[];
      String? submitted;
      await tester.pumpApp(
        AppSearchField(onChanged: calls.add, onSubmitted: (v) => submitted = v),
      );
      await tester.enterText(find.byType(TextField), 'flutter');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      expect(submitted, 'flutter');
      await tester.pump(const Duration(seconds: 1));
      expect(calls, isEmpty);
    });

    testWidgets('dispose cancels timer', (tester) async {
      final calls = <String>[];
      await tester.pumpApp(AppSearchField(onChanged: calls.add));
      await tester.enterText(find.byType(TextField), 'x');
      await tester.pumpApp(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(calls, isEmpty);
    });
  });

  group('AppDropdown', () {
    testWidgets('selects value and validates required', (tester) async {
      String? value;
      late StateSetter setter;
      final key = GlobalKey<FormState>();
      await tester.pumpApp(
        Form(
          key: key,
          child: StatefulBuilder(
            builder: (context, setState) {
              setter = setState;
              return AppDropdown<int>(
                label: 'Number',
                isRequired: true,
                value: value == null ? null : int.parse(value!),
                items: const [
                  AppDropdownItem(value: 1, label: 'One'),
                  AppDropdownItem(value: 2, label: 'Two', icon: Icons.star),
                ],
                onChanged: (v) => setter(() => value = '$v'),
              );
            },
          ),
        ),
      );
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Number is required'), findsOneWidget);
      await tester.tap(find.byType(AppDropdown<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Two').last);
      await tester.pumpAndSettle();
      expect(value, '2');
      expect(key.currentState!.validate(), isTrue);
    });

    testWidgets('disabled dropdown has no onChanged', (tester) async {
      await tester.pumpApp(
        AppDropdown<int>(
          label: 'X',
          enabled: false,
          value: 1,
          items: const [AppDropdownItem(value: 1, label: 'One')],
          onChanged: (_) {},
        ),
      );
      final field = tester.widget<DropdownButton<int>>(
        find.byType(DropdownButton<int>),
      );
      expect(field.onChanged, isNull);
    });
  });

  group('AppCheckbox', () {
    testWidgets('tapping label toggles; tristate cycles', (tester) async {
      bool? value = false;
      await tester.pumpApp(
        StatefulBuilder(
          builder: (context, setState) => AppCheckbox(
            label: 'Agree',
            subtitle: 'sub',
            tristate: true,
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      );
      await tester.tap(find.text('Agree'));
      await tester.pump();
      expect(value, isTrue);
      await tester.tap(find.text('Agree'));
      await tester.pump();
      expect(value, isNull);
      expect(find.text('sub'), findsOneWidget);
    });

    testWidgets('disabled does not toggle', (tester) async {
      var value = false;
      await tester.pumpApp(
        AppCheckbox(
          label: 'Agree',
          value: value,
          enabled: false,
          onChanged: (v) => value = v ?? false,
        ),
      );
      await tester.tap(find.text('Agree'));
      expect(value, isFalse);
    });

    testWidgets('AppCheckboxFormField validates required', (tester) async {
      var accepted = false;
      late GlobalKey<FormState> key;
      key = GlobalKey<FormState>();
      await tester.pumpApp(
        Form(
          key: key,
          child: StatefulBuilder(
            builder: (context, setState) => AppCheckboxFormField(
              label: 'Accept terms',
              isRequired: true,
              value: accepted,
              onChanged: (v) => setState(() => accepted = v),
            ),
          ),
        ),
      );
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text(AppValidationMessages.mustAccept), findsOneWidget);
      await tester.tap(find.text('Accept terms *'));
      await tester.pump();
      expect(accepted, isTrue);
      expect(key.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text(AppValidationMessages.mustAccept), findsNothing);
    });
  });

  group('AppRadioGroup', () {
    for (final axis in Axis.values) {
      testWidgets('selects option (${axis.name})', (tester) async {
        var value = 'a';
        await tester.pumpApp(
          StatefulBuilder(
            builder: (context, setState) => AppRadioGroup<String>(
              label: 'Pick',
              axis: axis,
              value: value,
              options: const [
                AppRadioOption(value: 'a', label: 'Alpha'),
                AppRadioOption(value: 'b', label: 'Beta'),
              ],
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        );
        await tester.tap(find.text('Beta'));
        await tester.pump();
        expect(value, 'b');
        await tester.tap(find.byType(Radio<String>).first);
        await tester.pump();
        expect(value, 'a');
      });
    }

    testWidgets('disabled ignores taps', (tester) async {
      var value = 'a';
      await tester.pumpApp(
        AppRadioGroup<String>(
          value: value,
          enabled: false,
          options: const [
            AppRadioOption(value: 'a', label: 'Alpha'),
            AppRadioOption(value: 'b', label: 'Beta'),
          ],
          onChanged: (v) => value = v,
        ),
      );
      await tester.tap(find.text('Beta'));
      await tester.tap(find.byType(Radio<String>).last);
      expect(value, 'a');
    });
  });

  group('AppDatePickerField', () {
    testWidgets('opens picker, selects date, validates and clears', (
      tester,
    ) async {
      DateTime? value;
      final key = GlobalKey<FormState>();
      await tester.pumpApp(
        Form(
          key: key,
          child: StatefulBuilder(
            builder: (context, setState) => AppDatePickerField(
              label: 'Date',
              isRequired: true,
              value: value,
              firstDate: DateTime(2026, 1, 1),
              lastDate: DateTime(2026, 1, 31),
              onChanged: (d) => setState(() => value = d),
            ),
          ),
        ),
      );
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Date is required'), findsOneWidget);

      await tester.tap(find.byType(AppDatePickerField));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(value, DateTime(2026, 1, 15));
      expect(find.text('Jan 15, 2026'), findsOneWidget);
      expect(key.currentState!.validate(), isTrue);

      await tester.tap(find.byTooltip('Clear date'));
      await tester.pump();
      expect(value, isNull);
    });

    testWidgets('disabled does not open picker', (tester) async {
      await tester.pumpApp(
        AppDatePickerField(
          label: 'Date',
          enabled: false,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        ),
      );
      await tester.tap(find.byType(AppDatePickerField));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsNothing);
    });
  });

  group('AppTimePickerField', () {
    testWidgets('shows formatted value and opens picker', (tester) async {
      TimeOfDay? value = const TimeOfDay(hour: 9, minute: 5);
      await tester.pumpApp(
        StatefulBuilder(
          builder: (context, setState) => AppTimePickerField(
            label: 'Time',
            value: value,
            onChanged: (t) => setState(() => value = t),
          ),
        ),
      );
      expect(find.text('9:05 AM'), findsOneWidget);
      await tester.tap(find.byType(AppTimePickerField));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(value, const TimeOfDay(hour: 9, minute: 5));
      await tester.tap(find.byTooltip('Clear time'));
      await tester.pump();
      expect(value, isNull);
      expect(find.text('Select time'), findsOneWidget);
    });
  });

  group('Sliders', () {
    testWidgets('AppSlider shows formatted value and reports drags', (
      tester,
    ) async {
      double value = 50;
      await tester.pumpApp(
        StatefulBuilder(
          builder: (context, setState) => AppSlider(
            label: 'Volume',
            value: value,
            max: 100,
            valueFormatter: (v) => '${v.round()}%',
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      );
      expect(find.text('Volume'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      await tester.drag(find.byType(Slider), const Offset(200, 0));
      await tester.pump();
      expect(value, greaterThan(50));
    });

    testWidgets('disabled slider has null onChanged', (tester) async {
      await tester.pumpApp(
        AppSlider(value: 0.5, enabled: false, onChanged: (_) {}),
      );
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
    });

    testWidgets('AppRangeSlider shows range text', (tester) async {
      await tester.pumpApp(
        AppRangeSlider(
          label: 'Budget',
          values: const RangeValues(10, 40),
          max: 100,
          onChanged: (_) {},
        ),
      );
      expect(find.text('10 – 40'), findsOneWidget);
    });
  });

  testWidgets('fields do not overflow at textScaler 1.5', (tester) async {
    tester.view.physicalSize = const Size(360, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 2000),
            textScaler: TextScaler.linear(1.5),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const AppTextField(
                    label: 'A long label for a field',
                    isRequired: true,
                  ),
                  const AppPasswordField(showStrengthIndicator: true),
                  const AppSearchField(),
                  AppDropdown<int>(
                    label: 'Dropdown with a long label',
                    value: 1,
                    items: const [
                      AppDropdownItem(
                        value: 1,
                        label: 'A really long option label that may wrap',
                        icon: Icons.star,
                      ),
                    ],
                    onChanged: (_) {},
                  ),
                  AppCheckbox(
                    label: 'A long checkbox label that needs to wrap nicely',
                    value: true,
                    onChanged: (_) {},
                  ),
                  AppRadioGroup<int>(
                    label: 'Radios',
                    axis: Axis.horizontal,
                    value: 1,
                    options: const [
                      AppRadioOption(value: 1, label: 'First option'),
                      AppRadioOption(value: 2, label: 'Second option'),
                    ],
                    onChanged: (_) {},
                  ),
                  AppDatePickerField(
                    label: 'Date',
                    value: DateTime(2026, 12, 31),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  ),
                  AppSlider(
                    label: 'Slider label',
                    value: 0.3,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
