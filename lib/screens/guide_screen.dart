import 'package:flutter/material.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Care guide', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'General cookware guidance, not medical, legal, warranty, or food-safety advice. Always follow your pan manufacturer instructions.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        const _GuideCard(
          title: 'Safe retry when coating appears intact',
          items: [
            'Inspect first: no peeling, flaking, or bare metal.',
            'Cool safely; gently remove residue without abrasives.',
            'Use low/medium heat; do not heat an empty nonstick pan on high.',
            'Add an appropriate small amount of liquid oil or butter; avoid spray where advised.',
            'Let food release before moving; cook in batches; avoid sugary overcooking.',
            'Wash gently by hand where recommended; dry; do not nest bare pans.',
          ],
        ),
        const SizedBox(height: 12),
        const _GuideCard(
          title: 'Stop and replace when damaged',
          items: [
            'Peeling or flaking coating.',
            'Bare metal showing.',
            'Persistent scratches or uncertain condition on a worn nonstick pan.',
            'Repeated sticking after safe retry, smoke, unusual smell, or manufacturer-advised end of life.',
            'Do not eat flaked coating. Do not promise food safety from cleaning.',
          ],
        ),
        const SizedBox(height: 12),
        const _GuideCard(
          title: 'What PanStick does not do',
          items: [
            'No AI diagnosis, no certainty, no external API.',
            'No camera, microphone, account, cloud, or network requirement.',
            'No medical, legal, warranty, or food-safety determination.',
            'No recommendation to override manufacturer instructions.',
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Research sources used to design the triage categories are documented in daily-flutter-apps/research/2026-12-02-pan-stick.md. Sources are not runtime instructions.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.title, required this.items});
  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
