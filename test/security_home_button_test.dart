import 'package:bbnij/feature/account/presentation/security_screen.dart';
import 'package:bbnij/helpers/all_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Route<dynamic> routes(RouteSettings settings) => MaterialPageRoute(
      settings: settings,
      builder: (context) => switch (settings.name) {
        Routes.dashboardScreen => Scaffold(
            body: Column(children: [
              const Text('Dashboard home'),
              TextButton(onPressed: () => Navigator.pushNamed(context, '/account'), child: const Text('Open account')),
            ]),
          ),
        '/account' => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SecurityScreen())),
              child: const Text('Open security'),
            ),
          ),
        _ => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SecurityScreen())),
              child: const Text('Open security'),
            ),
          ),
      },
    );

Future<void> pumpApp(WidgetTester tester, String initialRoute) => tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(375, 812),
      // Exactly one starting screen, like the app (no implicit '/' below).
      builder: (_, _) => GetMaterialApp(
        onGenerateRoute: routes,
        onGenerateInitialRoutes: (_) => [routes(RouteSettings(name: initialRoute))],
      ),
    ));

void main() {
  testWidgets('Security header has Home instead of back', (tester) async {
    await pumpApp(tester, '/other');
    await tester.tap(find.text('Open security'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
  });

  testWidgets('Home returns to the dashboard below (closing screens in between)', (tester) async {
    await pumpApp(tester, Routes.dashboardScreen);
    await tester.tap(find.text('Open account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open security'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.home_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard home'), findsOneWidget);
    expect(find.byType(SecurityScreen), findsNothing);
    expect(Navigator.of(tester.element(find.text('Dashboard home'))).canPop(), isFalse);
  });

  testWidgets('Home opens the dashboard when it is not below', (tester) async {
    await pumpApp(tester, '/other');
    await tester.tap(find.text('Open security'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.home_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard home'), findsOneWidget);
    expect(Navigator.of(tester.element(find.text('Dashboard home'))).canPop(), isFalse);
  });
}
