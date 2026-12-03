import 'dart:convert';

enum PanType {
  nonstick('nonstick', 'Nonstick'),
  ceramic('ceramic', 'Ceramic coated'),
  stainlessSteel('stainless_steel', 'Stainless steel'),
  castIron('cast_iron', 'Cast iron'),
  carbonSteel('carbon_steel', 'Carbon steel'),
  unknown('unknown', 'Unknown');

  const PanType(this.key, this.label);
  final String key;
  final String label;

  static PanType fromKey(String? key) =>
      values.firstWhere((value) => value.key == key, orElse: () => unknown);
}

enum SurfaceCondition {
  intact('intact', 'Intact, no visible damage'),
  lightlyScratched('lightly_scratched', 'Light scratches, no peeling'),
  peelingFlaking('peeling_flaking', 'Peeling or flaking'),
  bareMetal('bare_metal', 'Bare metal showing'),
  unknown('unknown', 'Unknown');

  const SurfaceCondition(this.key, this.label);
  final String key;
  final String label;

  static SurfaceCondition fromKey(String? key) =>
      values.firstWhere((value) => value.key == key, orElse: () => unknown);
}

enum HeatLevel {
  low('low', 'Low'),
  medium('medium', 'Medium'),
  high('high', 'High'),
  emptyHigh('empty_high', 'Hot empty pan / high heat'),
  unknown('unknown', 'Unknown');

  const HeatLevel(this.key, this.label);
  final String key;
  final String label;

  static HeatLevel fromKey(String? key) =>
      values.firstWhere((value) => value.key == key, orElse: () => unknown);
}

enum FatLevel {
  none('none', 'No fat'),
  tooLittle('too_little', 'Too little'),
  appropriate('appropriate', 'Appropriate small amount'),
  sprayResidue('spray_residue', 'Aerosol spray / spray residue'),
  tooMuch('too_much', 'Too much'),
  unknown('unknown', 'Unknown');

  const FatLevel(this.key, this.label);
  final String key;
  final String label;

  static FatLevel fromKey(String? key) =>
      values.firstWhere((value) => value.key == key, orElse: () => unknown);
}

enum FoodState {
  roomTemperature('room_temperature', 'Room temperature'),
  coldProtein('cold_protein', 'Cold protein'),
  watery('watery', 'Watery'),
  sugary('sugary', 'Sugary'),
  starchy('starchy', 'Starchy'),
  unknown('unknown', 'Unknown');

  const FoodState(this.key, this.label);
  final String key;
  final String label;

  static FoodState fromKey(String? key) =>
      values.firstWhere((value) => value.key == key, orElse: () => unknown);
}

enum CleaningState {
  recentlyCleaned('recently_cleaned', 'Recently cleaned'),
  residueBuildup('residue_buildup', 'Burnt / oily residue'),
  dishwasher('dishwasher', 'Dishwasher'),
  metalUtensils('metal_utensils', 'Metal utensils'),
  unknown('unknown', 'Unknown');

  const CleaningState(this.key, this.label);
  final String key;
  final String label;

  static CleaningState fromKey(String? key) =>
      values.firstWhere((value) => value.key == key, orElse: () => unknown);
}

enum Technique {
  normal('normal', 'Normal'),
  flippedTooEarly('flipped_too_early', 'Flipped too early'),
  overcrowded('overcrowded', 'Overcrowded pan'),
  unknown('unknown', 'Unknown');

  const Technique(this.key, this.label);
  final String key;
  final String label;

  static Technique fromKey(String? key) =>
      values.firstWhere((value) => value.key == key, orElse: () => unknown);
}

enum StickingStage {
  startsImmediately('starts_immediately', 'Starts immediately'),
  afterFlipping('after_flipping', 'After flipping'),
  laterInCook('later_in_cook', 'Later in cook'),
  cleanupOnly('cleanup_only', 'Cleanup only'),
  unknown('unknown', 'Unknown');

  const StickingStage(this.key, this.label);
  final String key;
  final String label;

  static StickingStage fromKey(String? key) =>
      values.firstWhere((value) => value.key == key, orElse: () => unknown);
}

enum RetryResult {
  notTried('not_tried', 'Not tried yet'),
  improved('improved', 'Improved'),
  stillSticking('still_sticking', 'Still sticking'),
  noRetry('no_retry', 'No retry / stopped safely');

  const RetryResult(this.key, this.label);
  final String key;
  final String label;

  static RetryResult fromKey(String? key) =>
      values.firstWhere((value) => value.key == key, orElse: () => notTried);
}

class StickingEvent {
  const StickingEvent({
    required this.id,
    required this.panName,
    required this.panType,
    required this.surfaceCondition,
    required this.heatLevel,
    required this.fatLevel,
    required this.foodState,
    required this.cleaningState,
    required this.technique,
    required this.stickingStage,
    required this.retryResult,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String panName;
  final PanType panType;
  final SurfaceCondition surfaceCondition;
  final HeatLevel heatLevel;
  final FatLevel fatLevel;
  final FoodState foodState;
  final CleaningState cleaningState;
  final Technique technique;
  final StickingStage stickingStage;
  final RetryResult retryResult;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  StickingEvent copyWith({
    String? id,
    String? panName,
    PanType? panType,
    SurfaceCondition? surfaceCondition,
    HeatLevel? heatLevel,
    FatLevel? fatLevel,
    FoodState? foodState,
    CleaningState? cleaningState,
    Technique? technique,
    StickingStage? stickingStage,
    RetryResult? retryResult,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StickingEvent(
      id: id ?? this.id,
      panName: panName ?? this.panName,
      panType: panType ?? this.panType,
      surfaceCondition: surfaceCondition ?? this.surfaceCondition,
      heatLevel: heatLevel ?? this.heatLevel,
      fatLevel: fatLevel ?? this.fatLevel,
      foodState: foodState ?? this.foodState,
      cleaningState: cleaningState ?? this.cleaningState,
      technique: technique ?? this.technique,
      stickingStage: stickingStage ?? this.stickingStage,
      retryResult: retryResult ?? this.retryResult,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'panName': panName,
    'panType': panType.key,
    'surfaceCondition': surfaceCondition.key,
    'heatLevel': heatLevel.key,
    'fatLevel': fatLevel.key,
    'foodState': foodState.key,
    'cleaningState': cleaningState.key,
    'technique': technique.key,
    'stickingStage': stickingStage.key,
    'retryResult': retryResult.key,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  static StickingEvent fromJson(Map<String, dynamic> json) {
    return StickingEvent(
      id: json['id'] as String? ?? '',
      panName: json['panName'] as String? ?? '',
      panType: PanType.fromKey(json['panType'] as String?),
      surfaceCondition: SurfaceCondition.fromKey(
        json['surfaceCondition'] as String?,
      ),
      heatLevel: HeatLevel.fromKey(json['heatLevel'] as String?),
      fatLevel: FatLevel.fromKey(json['fatLevel'] as String?),
      foodState: FoodState.fromKey(json['foodState'] as String?),
      cleaningState: CleaningState.fromKey(json['cleaningState'] as String?),
      technique: Technique.fromKey(json['technique'] as String?),
      stickingStage: StickingStage.fromKey(json['stickingStage'] as String?),
      retryResult: RetryResult.fromKey(json['retryResult'] as String?),
      notes: json['notes'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static List<StickingEvent> listFromJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! List) {
      throw const FormatException('Expected a JSON list of events.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(StickingEvent.fromJson)
        .where(
          (event) => event.id.isNotEmpty && event.panName.trim().isNotEmpty,
        )
        .toList();
  }
}

class AppSettings {
  const AppSettings({
    this.darkMode = false,
    this.reducedMotion = false,
    this.showReplacementWarnings = true,
  });

  final bool darkMode;
  final bool reducedMotion;
  final bool showReplacementWarnings;

  AppSettings copyWith({
    bool? darkMode,
    bool? reducedMotion,
    bool? showReplacementWarnings,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      showReplacementWarnings:
          showReplacementWarnings ?? this.showReplacementWarnings,
    );
  }
}
