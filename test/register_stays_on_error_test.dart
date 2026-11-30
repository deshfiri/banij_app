import 'package:bbnij/providers/auth_provider.dart';
import 'package:bbnij/providers/supplier_register_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

void main() {
  late SupplierRegisterProvider supplier;

  Future<void> openRegister(WidgetTester tester) async {
    supplier = SupplierRegisterProvider();
    supplier.emailController.text = 'shop@example.com';
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ChangeNotifierProvider<SupplierRegisterProvider>.value(value: supplier),
      ],
      child: GetMaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Scaffold(
                    body: Column(children: [
                      const Text('Register screen'),
                      TextButton(
                        onPressed: () => supplier.submitRegistration(context),
                        child: const Text('Create account'),
                      ),
                    ]),
                  ),
                ),
              ),
              child: const Text('Login screen'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Login screen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
  }

  testWidgets('supplier register: OK keeps the person on the register screen', (tester) async {
    await openRegister(tester);
    expect(find.text('OK'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Register screen'), findsOneWidget);
    // What they typed is still there.
    expect(supplier.emailController.text, 'shop@example.com');
  });

  testWidgets('supplier register: only "Go to sign in" leaves', (tester) async {
    await openRegister(tester);
    await tester.tap(find.text('Go to sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Register screen'), findsNothing);
    expect(find.text('Login screen'), findsOneWidget);
  });
}
