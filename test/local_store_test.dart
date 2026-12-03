import 'package:flutter_test/flutter_test.dart';
import 'package:pan_stick/models/sticking_event.dart';
import 'package:pan_stick/services/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('empty store loads no events and default settings', () async {
    final store = LocalStore();
    expect(await store.loadEvents(), isEmpty);
    final settings = await store.loadSettings();
    expect(settings.darkMode, isFalse);
    expect(settings.reducedMotion, isFalse);
    expect(settings.showReplacementWarnings, isTrue);
  });

  test('events persist across store instances', () async {
    final event = StickingEvent(
      id: 'persisted',
      panName: 'Pan',
      panType: PanType.stainlessSteel,
      surfaceCondition: SurfaceCondition.intact,
      heatLevel: HeatLevel.medium,
      fatLevel: FatLevel.appropriate,
      foodState: FoodState.roomTemperature,
      cleaningState: CleaningState.recentlyCleaned,
      technique: Technique.normal,
      stickingStage: StickingStage.unknown,
      retryResult: RetryResult.notTried,
      notes: '',
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );

    final first = LocalStore();
    await first.saveEvents([event]);
    final second = LocalStore();
    final loaded = await second.loadEvents();
    expect(loaded.single.id, 'persisted');
    expect(loaded.single.panType, PanType.stainlessSteel);

    await second.clearEvents();
    expect(await first.loadEvents(), isEmpty);
  });

  test('settings persist', () async {
    final store = LocalStore();
    await store.saveSettings(
      const AppSettings(
        darkMode: true,
        reducedMotion: true,
        showReplacementWarnings: false,
      ),
    );
    final loaded = await LocalStore().loadSettings();
    expect(loaded.darkMode, isTrue);
    expect(loaded.reducedMotion, isTrue);
    expect(loaded.showReplacementWarnings, isFalse);
  });

  test('corrupt events are reported and not silently reset', () async {
    SharedPreferences.setMockInitialValues({LocalStore.eventsKey: 'not-json'});
    final store = LocalStore();
    expect(store.loadEvents(), throwsA(isA<LocalStoreException>()));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(LocalStore.eventsKey), 'not-json');
  });
}
