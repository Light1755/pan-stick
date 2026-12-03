import '../models/sticking_event.dart';

enum StickingCause {
  permanentCoatingDamage('Permanent coating damage'),
  highHeatOrEmptyPan('High heat or hot empty pan'),
  sprayOrOilResidue('Cooking-spray / oil residue'),
  residueBuildup('Burnt-on / oily residue'),
  insufficientFat('Insufficient fat'),
  coldFood('Cold protein / food'),
  sugaryOrStarchyFood('Sugary or starchy food'),
  wateryFood('Watery food'),
  overcrowding('Overcrowded pan'),
  flippedTooEarly('Flipped or moved too early'),
  cleaningOrStorageDamage('Cleaning / storage damage'),
  seasoningOrSurfaceCondition('Seasoning or surface condition'),
  unknownCause('Not enough observable detail');

  const StickingCause(this.label);
  final String label;
}

class CauseRating {
  const CauseRating({
    required this.cause,
    required this.score,
    required this.evidence,
    required this.explanation,
  });

  final StickingCause cause;
  final int score;
  final List<String> evidence;
  final String explanation;
}

class TriageResult {
  const TriageResult({
    required this.causes,
    required this.replacementRecommended,
    required this.safeRetryRecommended,
    required this.safetyMessage,
    required this.confidenceNote,
    required this.safeSteps,
    required this.repeatCount,
  });

  final List<CauseRating> causes;
  final bool replacementRecommended;
  final bool safeRetryRecommended;
  final String safetyMessage;
  final String confidenceNote;
  final List<String> safeSteps;
  final int repeatCount;
}

class StickingTriageEngine {
  const StickingTriageEngine();

  TriageResult evaluate(
    StickingEvent event, {
    List<StickingEvent> history = const [],
  }) {
    final scores = <StickingCause, int>{};
    final evidence = <StickingCause, List<String>>{};

    void add(StickingCause cause, int score, String why) {
      scores[cause] = (scores[cause] ?? 0) + score;
      evidence.putIfAbsent(cause, () => []).add(why);
    }

    final damagedSurface =
        event.surfaceCondition == SurfaceCondition.peelingFlaking ||
        event.surfaceCondition == SurfaceCondition.bareMetal;
    final replacementRecommended = damagedSurface;

    if (damagedSurface) {
      add(
        StickingCause.permanentCoatingDamage,
        100,
        event.surfaceCondition == SurfaceCondition.bareMetal
            ? 'You reported bare metal showing.'
            : 'You reported peeling or flaking.',
      );
      add(
        StickingCause.unknownCause,
        0,
        'Permanent damage cannot be ruled out by cleaning.',
      );
    }

    if (event.surfaceCondition == SurfaceCondition.lightlyScratched) {
      add(
        StickingCause.cleaningOrStorageDamage,
        1,
        'Light scratches can contribute on some surfaces.',
      );
      add(
        StickingCause.seasoningOrSurfaceCondition,
        1,
        'Scratched surfaces may need gentle care; manufacturer instructions matter.',
      );
    }

    if (event.heatLevel == HeatLevel.high) {
      add(StickingCause.highHeatOrEmptyPan, 3, 'You reported high heat.');
    } else if (event.heatLevel == HeatLevel.emptyHigh) {
      add(
        StickingCause.highHeatOrEmptyPan,
        4,
        'You reported a hot empty pan / high heat.',
      );
    }

    switch (event.fatLevel) {
      case FatLevel.none:
        add(StickingCause.insufficientFat, 3, 'You reported no fat.');
      case FatLevel.tooLittle:
        add(StickingCause.insufficientFat, 2, 'You reported too little fat.');
      case FatLevel.sprayResidue:
        add(
          StickingCause.sprayOrOilResidue,
          3,
          'You reported aerosol spray or spray residue.',
        );
        add(
          StickingCause.residueBuildup,
          1,
          'Spray residue can build up over time.',
        );
      case FatLevel.tooMuch:
        add(
          StickingCause.residueBuildup,
          1,
          'Excess fat can leave residue, though too little fat is usually the sticking risk.',
        );
      case FatLevel.appropriate:
      case FatLevel.unknown:
        break;
    }

    switch (event.foodState) {
      case FoodState.coldProtein:
        add(StickingCause.coldFood, 2, 'You reported cold protein.');
      case FoodState.watery:
        add(StickingCause.wateryFood, 1, 'You reported watery food.');
      case FoodState.sugary:
        add(StickingCause.sugaryOrStarchyFood, 3, 'You reported sugary food.');
      case FoodState.starchy:
        add(StickingCause.sugaryOrStarchyFood, 2, 'You reported starchy food.');
      case FoodState.roomTemperature:
      case FoodState.unknown:
        break;
    }

    switch (event.cleaningState) {
      case CleaningState.residueBuildup:
        add(
          StickingCause.residueBuildup,
          3,
          'You reported burnt or oily residue.',
        );
      case CleaningState.dishwasher:
        add(
          StickingCause.cleaningOrStorageDamage,
          2,
          'You reported dishwasher use.',
        );
      case CleaningState.metalUtensils:
        add(
          StickingCause.cleaningOrStorageDamage,
          2,
          'You reported metal utensils.',
        );
      case CleaningState.recentlyCleaned:
      case CleaningState.unknown:
        break;
    }

    if (event.technique == Technique.overcrowded) {
      add(StickingCause.overcrowding, 2, 'You reported an overcrowded pan.');
    }
    if (event.technique == Technique.flippedTooEarly ||
        event.stickingStage == StickingStage.afterFlipping) {
      add(
        StickingCause.flippedTooEarly,
        2,
        'You reported moving food before release or sticking after flipping.',
      );
    }

    if (event.panType == PanType.castIron ||
        event.panType == PanType.carbonSteel) {
      add(
        StickingCause.seasoningOrSurfaceCondition,
        1,
        'Cast iron / carbon steel depends on seasoning and appropriate fat; follow manufacturer instructions.',
      );
    }
    if (event.panType == PanType.stainlessSteel) {
      add(
        StickingCause.insufficientFat,
        1,
        'Stainless steel often needs a small amount of fat and patient heating.',
      );
    }
    if (event.panType == PanType.unknown) {
      add(
        StickingCause.unknownCause,
        1,
        'Pan material is unknown; check the manufacturer label.',
      );
    }

    if (scores.isEmpty ||
        (scores.length == 1 &&
            scores.containsKey(StickingCause.unknownCause))) {
      add(
        StickingCause.unknownCause,
        1,
        'No strong observable cause was selected.',
      );
    }

    final causes =
        scores.entries
            .where((entry) => entry.value > 0)
            .map(
              (entry) => CauseRating(
                cause: entry.key,
                score: entry.value,
                evidence: List.unmodifiable(evidence[entry.key] ?? const []),
                explanation: _explanationFor(entry.key),
              ),
            )
            .toList()
          ..sort((a, b) => b.score.compareTo(a.score));

    final normalizedPan = event.panName.trim().toLowerCase();
    final repeatCount = history
        .where((previous) => previous.id != event.id)
        .where(
          (previous) => previous.panName.trim().toLowerCase() == normalizedPan,
        )
        .where((previous) => previous.panName.trim().isNotEmpty)
        .length;

    return TriageResult(
      causes: List.unmodifiable(causes),
      replacementRecommended: replacementRecommended,
      safeRetryRecommended: !replacementRecommended,
      safetyMessage: replacementRecommended
          ? 'Stop using this pan and replace it. Do not eat flaked coating; inspect and follow manufacturer instructions. This is not a food-safety or medical assessment.'
          : 'This suggests possible causes, not a certain diagnosis. Use a safe retry on a clean pan; stop if damage, flaking, smoke, unusual smell, or repeated sticking appears. Follow manufacturer instructions.',
      confidenceNote: replacementRecommended
          ? 'Replacement is advised because you reported permanent-looking damage.'
          : 'Ranking is deterministic from your selected observations, not AI certainty. Unknown fields reduce confidence.',
      safeSteps: replacementRecommended ? _replacementSteps : _safeRetrySteps,
      repeatCount: repeatCount,
    );
  }

  String _explanationFor(StickingCause cause) {
    return switch (cause) {
      StickingCause.permanentCoatingDamage => 'Peeling, flaking, or exposed base can mean the protective surface is no longer reliable; cleaning cannot restore it.',
      StickingCause.highHeatOrEmptyPan => 'High heat or heating an empty pan can damage surfaces and make food bond; cool to low/medium and add fat before food.',
      StickingCause.sprayOrOilResidue => 'Aerosol sprays can leave residue; use a small amount of liquid oil or butter instead.',
      StickingCause.residueBuildup => 'Polymerized oil, burnt food, or spray residue can form a film; gentle cleaning may help if coating is intact.',
      StickingCause.insufficientFat => 'Too little fat can reduce release; use an appropriate small amount for the pan and food.',
      StickingCause.coldFood => 'Cold protein can stick more readily; many sources recommend room-temperature food and patting protein dry.',
      StickingCause.sugaryOrStarchyFood => 'Sugar can caramelize and starch can adhere; lower heat, do not overcook, and clean carefully before it hardens.',
      StickingCause.wateryFood => 'Water can prevent release temporarily; pat food dry and avoid overcrowding.',
      StickingCause.overcrowding =>
        'Too much food can cool the pan and release liquid; cook in batches.',
      StickingCause.flippedTooEarly => 'Moving food before release can tear it and leave residue; wait for a crust or natural release.',
      StickingCause.cleaningOrStorageDamage => 'Scratches, dishwasher, abrasives, metal utensils, or nesting can damage surfaces; use gentle handling and follow pan instructions.',
      StickingCause.seasoningOrSurfaceCondition => 'Seasoning, pan material, and surface condition affect release; check manufacturer care instructions.',
      StickingCause.unknownCause =>
        'More observable detail is needed; unknown does not mean safe.',
    };
  }

  static const _safeRetrySteps = [
    'Confirm the pan is intact: no peeling, flaking, or bare metal. Stop if damaged.',
    'Cool the pan safely; clean residue gently without abrasives; dry it.',
    'Use low/medium heat; never heat an empty nonstick pan on high.',
    'Add an appropriate small amount of liquid oil or butter before food; avoid aerosol spray where the manufacturer advises.',
    'Let food release naturally before flipping; do not force it; cook in batches and avoid sugary overcooking.',
    'Wash gently by hand where recommended; do not stack bare pans; follow manufacturer care instructions.',
    'Try one controlled test; record whether it improves and replace the pan if damage or repeated sticking persists.',
  ];

  static const _replacementSteps = [
    'Stop using the pan.',
    'Do not scrape off, eat, or reuse flaked coating; discard it appropriately.',
    'Check any warranty with the manufacturer; do not infer food safety from cleaning.',
    'Replace with a suitable pan and follow its care instructions.',
    'Keep this record for your own reference; it is not legal, medical, or food-safety advice.',
  ];
}
