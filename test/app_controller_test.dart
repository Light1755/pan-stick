import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pan_stick/models/sticking_event.dart';
import 'package:pan_stick/services/app_controller.dart';
import 'package:pan_stick/services/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  StickingEvent makeEvent(
    String id, {
    String panName = 'Pan',
    RetryResult retryResult = RetryResult.notTried,
  }) {
    return StickingEvent(
      id: id,
      panName: panName,
      panType: PanType.nonstick,
      surfaceCondition: SurfaceCondition.intact,
      heatLevel: HeatLevel.medium,
      fatLevel: FatLevel.appropriate,
      foodState: FoodState.roomTemperature,
      cleaningState: CleaningState.recentlyCleaned,
      technique: Technique.normal,
      stickingStage: StickingStage.unknown,
      retryResult: retryResult,
      notes: '',
      createdAt: DateTime.utc(2026, 12, 2),
      updatedAt: DateTime.utc(2026, 12, 2),
    );
  }

  test('add update delete clear and export local events', () async {
    final controller = AppController();
    await controller.load();

    expect(await controller.addEvent(makeEvent('a')), isTrue);
    expect(controller.events.single.id, 'a');

    expect(
      await controller.updateEvent(
        makeEvent('a', panName: 'Renamed', retryResult: RetryResult.improved),
      ),
      isTrue,
    );
    expect(controller.events.single.panName, 'Renamed');
    expect(controller.events.single.retryResult, RetryResult.improved);

    final exported = jsonDecode(controller.exportJson()) as List<dynamic>;
    expect(exported.single['panName'], 'Renamed');

    expect(await controller.deleteEvent('a'), isTrue);
    expect(controller.events, isEmpty);

    expect(await controller.addEvent(makeEvent('b')), isTrue);
    expect(await controller.clearEvents(), isTrue);
    expect(controller.events, isEmpty);
  });

  test('corrupt local events produce error and are not overwritten', () async {
    SharedPreferences.setMockInitialValues({LocalStore.eventsKey: 'broken'});
    final controller = AppController();
    await controller.load();
    expect(controller.error, isNotNull);
    expect(controller.events, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(LocalStore.eventsKey), 'broken');
  });

  test('settings mutations persist', () async {
    final controller = AppController();
    await controller.load();
    expect(await controller.setDarkMode(true), isTrue);
    expect(await controller.setReducedMotion(true), isTrue);
    expect(await controller.setShowReplacementWarnings(false), isTrue);

    final reloaded = AppController();
    await reloaded.load();
    expect(reloaded.settings.darkMode, isTrue);
    expect(reloaded.settings.reducedMotion, isTrue);
    expect(reloaded.settings.showReplacementWarnings, isFalse);
  });
}
