import 'package:flutter_test/flutter_test.dart';
import 'package:pan_stick/models/sticking_event.dart';
import 'package:pan_stick/services/sticking_triage_engine.dart';

void main() {
  const engine = StickingTriageEngine();

  StickingEvent event({
    String id = 'e1',
    String panName = 'Blue pan',
    PanType panType = PanType.nonstick,
    SurfaceCondition surface = SurfaceCondition.intact,
    HeatLevel heat = HeatLevel.medium,
    FatLevel fat = FatLevel.appropriate,
    FoodState food = FoodState.roomTemperature,
    CleaningState cleaning = CleaningState.recentlyCleaned,
    Technique technique = Technique.normal,
    StickingStage stage = StickingStage.unknown,
  }) {
    return StickingEvent(
      id: id,
      panName: panName,
      panType: panType,
      surfaceCondition: surface,
      heatLevel: heat,
      fatLevel: fat,
      foodState: food,
      cleaningState: cleaning,
      technique: technique,
      stickingStage: stage,
      retryResult: RetryResult.notTried,
      notes: '',
      createdAt: DateTime.utc(2026, 12, 2),
      updatedAt: DateTime.utc(2026, 12, 2),
    );
  }

  test('high heat, spray, residue, cold protein, and overcrowding produce ranked possible causes', () {
    final result = engine.evaluate(
      event(
        heat: HeatLevel.emptyHigh,
        fat: FatLevel.sprayResidue,
        food: FoodState.coldProtein,
        cleaning: CleaningState.residueBuildup,
        technique: Technique.overcrowded,
        stage: StickingStage.startsImmediately,
      ),
    );

    expect(result.replacementRecommended, isFalse);
    expect(result.safeRetryRecommended, isTrue);
    expect(result.causes.first.cause, StickingCause.highHeatOrEmptyPan);
    expect(
      result.causes.map((cause) => cause.cause),
      contains(StickingCause.sprayOrOilResidue),
    );
    expect(
      result.causes.map((cause) => cause.cause),
      contains(StickingCause.residueBuildup),
    );
    expect(
      result.causes.map((cause) => cause.cause),
      contains(StickingCause.coldFood),
    );
    expect(
      result.causes.map((cause) => cause.cause),
      contains(StickingCause.overcrowding),
    );
    expect(result.safeSteps, isNotEmpty);
    expect(result.safetyMessage, contains('not a certain diagnosis'));
  });

  test('peeling or bare metal triggers replacement and no safe retry', () {
    for (final surface in [
      SurfaceCondition.peelingFlaking,
      SurfaceCondition.bareMetal,
    ]) {
      final result = engine.evaluate(event(surface: surface));
      expect(result.replacementRecommended, isTrue, reason: surface.label);
      expect(result.safeRetryRecommended, isFalse);
      expect(result.causes.first.cause, StickingCause.permanentCoatingDamage);
      expect(result.safeSteps, isNotEmpty);
      expect(result.safetyMessage, contains('Stop using this pan'));
    }
  });

  test('repeat count uses prior local events for same pan name', () {
    final current = event(
      id: 'current',
      panName: 'Cast Iron',
      panType: PanType.castIron,
    );
    final history = [
      event(id: 'a', panName: 'cast iron'),
      event(id: 'b', panName: 'CAST IRON'),
      event(id: 'c', panName: 'Other pan'),
    ];
    final result = engine.evaluate(current, history: history);
    expect(result.repeatCount, 2);
  });

  test('unknown observables do not invent a cause', () {
    final result = engine.evaluate(
      event(
        panType: PanType.unknown,
        heat: HeatLevel.unknown,
        fat: FatLevel.unknown,
        food: FoodState.unknown,
        cleaning: CleaningState.unknown,
        technique: Technique.unknown,
      ),
    );
    expect(result.replacementRecommended, isFalse);
    expect(result.causes, isNotEmpty);
    expect(result.confidenceNote, contains('not AI certainty'));
  });
}
