import 'package:bbnij/feature/business/presentation/kyc_verification_screen.dart';
import 'package:bbnij/helpers/all_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stand-in for the KYC screen: Back (goBack) and a successful submit
/// (goToPackageSelection).
class _KycStandIn extends StatelessWidget {
  const _KycStandIn();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(onPressed: () => KycVerificationScreen.goBack(context), child: const Text('Back')),
              TextButton(
                onPressed: () => KycVerificationScreen.goToPackageSelection(context),
                child: const Text('Submitted'),
              ),
            ],
          ),
        ),
      );
}

Route<dynamic> _routes(RouteSettings settings) => MaterialPageRoute(
      settings: settings,
      builder: (_) => settings.name == Routes.dashboardScreen
          ? const Scaffold(body: Text('Account setup'))
          : const Scaffold(body: Text('Previous screen')),
    );

void main() {
  testWidgets('opened from another screen: Back returns to it', (tester) async {
    await tester.pumpWidget(MaterialApp(
      onGenerateRoute: _routes,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _KycStandIn())),
            child: const Text('Open KYC'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open KYC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Open KYC'), findsOneWidget);
    expect(find.text('Account setup'), findsNothing);
  });

  testWidgets('first screen (after sign-up): Back opens Account setup', (tester) async {
    await tester.pumpWidget(MaterialApp(onGenerateRoute: _routes, home: const _KycStandIn()));
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Account setup'), findsOneWidget);
    // Account setup is now the only screen: nothing to go back to.
    expect(Navigator.of(tester.element(find.text('Account setup'))).canPop(), isFalse);
  });

  testWidgets('submitted as the first screen: opens the dashboard, never a blank screen', (tester) async {
    await tester.pumpWidget(MaterialApp(onGenerateRoute: _routes, home: const _KycStandIn()));
    await tester.tap(find.text('Submitted'));
    await tester.pumpAndSettle();
    expect(find.text('Account setup'), findsOneWidget);
    expect(Navigator.of(tester.element(find.text('Account setup'))).canPop(), isFalse);
  });

  testWidgets('submitted after opening from another screen: returns to it', (tester) async {
    await tester.pumpWidget(MaterialApp(
      onGenerateRoute: _routes,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _KycStandIn())),
            child: const Text('Open KYC'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open KYC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submitted'));
    await tester.pumpAndSettle();
    expect(find.text('Open KYC'), findsOneWidget);
    expect(find.text('Submitted'), findsNothing);
  });
}
