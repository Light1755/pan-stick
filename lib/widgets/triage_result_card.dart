import 'package:flutter/material.dart';

import '../services/sticking_triage_engine.dart';

class TriageResultCard extends StatelessWidget {
  const TriageResultCard({
    super.key,
    required this.result,
    this.showReplacementWarnings = true,
  });

  final TriageResult result;
  final bool showReplacementWarnings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: result.replacementRecommended
          ? scheme.errorContainer
          : scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  result.replacementRecommended
                      ? Icons.warning_amber
                      : Icons.health_and_safety_outlined,
                  color: result.replacementRecommended
                      ? scheme.onErrorContainer
                      : scheme.onSecondaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    result.replacementRecommended
                        ? 'Replacement advised'
                        : 'Safe retry possible; not a certain diagnosis',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: result.replacementRecommended
                          ? scheme.onErrorContainer
                          : scheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              result.safetyMessage,
              style: TextStyle(
                color: result.replacementRecommended
                    ? scheme.onErrorContainer
                    : scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              result.confidenceNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: result.replacementRecommended
                    ? scheme.onErrorContainer
                    : scheme.onSecondaryContainer,
              ),
            ),
            if (result.repeatCount > 0) ...[
              const SizedBox(height: 8),
              Text(
                '${result.repeatCount} earlier local event(s) for this pan name.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 14),
            Text(
              'Ranked possible causes',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            for (final cause in result.causes)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ${cause.cause.label}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cause.explanation,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (cause.evidence.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          'Evidence: ${cause.evidence.join(' ')}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontStyle: FontStyle.italic),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Text(
              result.replacementRecommended
                  ? 'Replacement steps'
                  : 'Safe retry checklist',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            for (final step in result.safeSteps)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        step,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            if (result.replacementRecommended && showReplacementWarnings) ...[
              const SizedBox(height: 8),
              Text(
                'Replacement warning is enabled. Safety text remains visible.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
