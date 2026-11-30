import 'package:bbnij/common_widget/keyboard_dismiss_on_tap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FocusNode name;
  late FocusNode email;
  var pressed = 0;

  Future<void> pumpForm(WidgetTester tester) async {
    name = FocusNode();
    email = FocusNode();
    pressed = 0;
    addTearDown(name.dispose);
    addTearDown(email.dispose);
    await tester.pumpWidget(MaterialApp(
      // Same place as the app: around every route.
      builder: (context, child) => KeyboardDismissOnTap(child: child!),
      home: Scaffold(
        body: Column(
          children: [
            TextField(key: const Key('name'), focusNode: name),
            TextField(key: const Key('email'), focusNode: email),
            ElevatedButton(onPressed: () => pressed++, child: const Text('Next')),
            const Expanded(child: SizedBox.expand(key: Key('empty'))),
          ],
        ),
      ),
    ));
  }

  testWidgets('tapping an empty area closes the keyboard', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.byKey(const Key('name')));
    await tester.pump();
    expect(name.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.byKey(const Key('empty')));
    await tester.pump();
    expect(name.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('tapping another field moves focus (keyboard stays)', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.byKey(const Key('name')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('email')));
    await tester.pump();
    expect(email.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('buttons still get their tap', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.byKey(const Key('name')));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(pressed, 1);
  });

  testWidgets('a tap with no field focused does nothing', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.byKey(const Key('empty')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
