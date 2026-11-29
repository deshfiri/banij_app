import 'package:bbnij/common_widget/side_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late GlobalKey<SideMenuState> key;
  late int pageTaps;

  Future<void> pump(WidgetTester tester) async {
    key = GlobalKey<SideMenuState>();
    pageTaps = 0;
    await tester.pumpWidget(MaterialApp(
      home: SideMenu(
        key: key,
        menu: const Drawer(child: Center(child: Text('menu'))),
        child: Scaffold(
          body: SizedBox.expand(
            child: TextButton(onPressed: () => pageTaps++, child: const Text('page')),
          ),
        ),
      ),
    ));
  }

  testWidgets('open() shows the drawer over the page', (tester) async {
    await pump(tester);
    expect(find.text('menu'), findsNothing);
    key.currentState!.open();
    await tester.pumpAndSettle();
    expect(find.text('menu'), findsOneWidget);
    expect(key.currentState!.isOpen, isTrue);
  });

  testWidgets('tapping outside closes it without tapping the page underneath', (tester) async {
    await pump(tester);
    key.currentState!.open();
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(780, 300)); // right of the drawer
    await tester.pumpAndSettle();
    expect(find.text('menu'), findsNothing);
    expect(pageTaps, 0);
  });

  testWidgets('back closes the drawer first', (tester) async {
    await pump(tester);
    key.currentState!.open();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('menu'), findsNothing);
    expect(find.text('page'), findsOneWidget);
  });

  testWidgets('close() and toggle()', (tester) async {
    await pump(tester);
    key.currentState!.toggle();
    await tester.pumpAndSettle();
    expect(key.currentState!.isOpen, isTrue);
    key.currentState!.close();
    await tester.pumpAndSettle();
    expect(key.currentState!.isOpen, isFalse);
  });
}
