import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint_poker/presentation/widgets/custom_text_field.dart';

void main() {
  group('CustomTextFormField Tests', () {
    testWidgets(
        'Should render a single-line text field with the given hint text',
        (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextFormField(
              title: 'Enter text',
              controller: controller,
              icon: Icons.text_fields,
              required: false,
            ),
          ),
        ),
      );
      expect(find.text('Enter text'), findsOneWidget);
      expect(find.byIcon(Icons.text_fields), findsOneWidget);
    });

    testWidgets('Should show error if required and left empty',
        (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              child: CustomTextFormField(
                title: 'Required Field',
                controller: controller,
                icon: Icons.text_fields,
                required: true,
                errorRequiredMessage: 'This field is required',
              ),
            ),
          ),
        ),
      );
      // Trigger validation
      final formState = tester.firstState<FormState>(find.byType(Form));
      formState.validate();
      await tester.pump();
      expect(find.text('This field is required'), findsOneWidget);
    });
  });

  group('CustomTextFormFieldMultiLine Tests', () {
    testWidgets(
        'Should render a multi-line text field with the given hint text',
        (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextFormFieldMultiLine(
              title: 'Enter multiple lines',
              controller: controller,
              icon: Icons.description,
              maxLines: 5,
            ),
          ),
        ),
      );
      expect(find.text('Enter multiple lines'), findsOneWidget);
      expect(find.byIcon(Icons.description), findsOneWidget);

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.maxLines, 5);
    });

    testWidgets('Should allow typing multiple lines of text',
        (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextFormFieldMultiLine(
              title: 'Enter multiple lines',
              controller: controller,
              icon: Icons.description,
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField), 'Line1\nLine2\nLine3');
      expect(controller.text, 'Line1\nLine2\nLine3');
    });
  });
}
