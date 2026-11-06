import 'package:flutter_test/flutter_test.dart';
import 'package:devlife/main.dart';
import 'package:devlife/services/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('DevLife unauthenticated user starts at GoogleLoginScreen', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    await tester.pumpWidget(DevLifeApp(appState: appState));
    await tester.pump(const Duration(seconds: 1));

    // Verify Google-only login screen elements
    expect(find.text('Sign in to DevLife'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Instant One-Tap Access'), findsOneWidget);
    expect(find.text('Cloud State Synchronization'), findsOneWidget);
  });

  testWidgets('DevLife authenticated user lands on MainScreen', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    await appState.loginWithSimulatedGoogle(
      name: 'Nifras',
      email: 'nifras.dev@gmail.com',
      delay: Duration.zero,
    );

    await tester.pumpWidget(DevLifeApp(appState: appState));
    await tester.pump(const Duration(seconds: 1));

    // Verify main screen renders for authenticated user
    expect(find.textContaining('Nifras'), findsWidgets);
    expect(find.text("Today's focus"), findsOneWidget);
    expect(find.text('Continue building'), findsOneWidget);
  });
}
