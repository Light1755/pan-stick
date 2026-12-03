import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pan_stick/models/sticking_event.dart';

void main() {
  test('event JSON round trip preserves fields', () {
    final event = StickingEvent(
      id: 'id1',
      panName: 'Skillet',
      panType: PanType.nonstick,
      surfaceCondition: SurfaceCondition.lightlyScratched,
      heatLevel: HeatLevel.high,
      fatLevel: FatLevel.sprayResidue,
      foodState: FoodState.sugary,
      cleaningState: CleaningState.dishwasher,
      technique: Technique.flippedTooEarly,
      stickingStage: StickingStage.afterFlipping,
      retryResult: RetryResult.stillSticking,
      notes: 'note',
      createdAt: DateTime.utc(2026, 12, 2, 10),
      updatedAt: DateTime.utc(2026, 12, 2, 11),
    );

    final encoded = jsonEncode(event.toJson());
    final decoded = StickingEvent.listFromJson('[$encoded]').single;

    expect(decoded.id, event.id);
    expect(decoded.panName, event.panName);
    expect(decoded.panType, event.panType);
    expect(decoded.surfaceCondition, event.surfaceCondition);
    expect(decoded.heatLevel, event.heatLevel);
    expect(decoded.fatLevel, event.fatLevel);
    expect(decoded.foodState, event.foodState);
    expect(decoded.cleaningState, event.cleaningState);
    expect(decoded.technique, event.technique);
    expect(decoded.stickingStage, event.stickingStage);
    expect(decoded.retryResult, event.retryResult);
    expect(decoded.notes, event.notes);
    expect(decoded.createdAt, event.createdAt);
    expect(decoded.updatedAt, event.updatedAt);
  });

  test('invalid JSON shape throws', () {
    expect(
      () => StickingEvent.listFromJson('{}'),
      throwsA(isA<FormatException>()),
    );
  });
}
