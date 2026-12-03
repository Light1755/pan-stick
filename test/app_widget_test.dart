import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pan_stick/app.dart';
import 'package:pan_stick/services/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('app loads, navigation works, form validation and preview work', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final controller = AppController();
    await tester.pumpWidget(PanStickApp(controller: controller));
    await controller.load();
    await tester.pumpAndSettle();

    expect(find.text('Sticking-event triage'), findsOneWidget);
    expect(find.text('No sticking events yet'), findsNothing);

    await tester.ensureVisible(find.text('Preview analysis without saving'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview analysis without saving'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a pan name.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Test pan');
    await tester.ensureVisible(find.text('Preview analysis without saving'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview analysis without saving'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ranked possible causes'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No sticking events yet'), findsOneWidget);

    await tester.tap(find.text('Care guide'));
    await tester.pumpAndSettle();
    expect(find.text('Care guide'), findsWidgets);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Dark mode'), findsOneWidget);
    expect(
      find.textContaining(
        'No account, cloud sync, ads, analytics, or network calls.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('narrow uses bottom navigation and wide uses navigation rail', (
    tester,
  ) async {
    final narrowController = AppController();
    await tester.binding.setSurfaceSize(const Size(400, 800));
    await tester.pumpWidget(PanStickApp(controller: narrowController));
    await narrowController.load();
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    await tester.binding.setSurfaceSize(const Size(1200, 800));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  });

  testWidgets('save event persists and appears in history', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final controller = AppController();
    await tester.pumpWidget(PanStickApp(controller: controller));
    await controller.load();
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Saved pan');
    await tester.ensureVisible(find.text('Save event and analyze'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save event and analyze'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Saved locally'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Saved pan'), findsOneWidget);
  });
}
