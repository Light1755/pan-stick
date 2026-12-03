import 'package:flutter/material.dart';

import '../models/sticking_event.dart';
import '../services/app_controller.dart';
import '../services/sticking_triage_engine.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  PanType? _panFilter;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = _filtered(widget.controller.events);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('History', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Local sticking events. Search pan name, notes, type, and result.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            labelText: 'Search events',
            hintText: 'Pan name, notes, type…',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<PanType?>(
          initialValue: _panFilter,
          decoration: const InputDecoration(
            labelText: 'Pan type filter',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem<PanType?>(
              value: null,
              child: Text('All pan types'),
            ),
            for (final type in PanType.values)
              DropdownMenuItem<PanType?>(value: type, child: Text(type.label)),
          ],
          onChanged: (value) => setState(() => _panFilter = value),
        ),
        const SizedBox(height: 16),
        if (widget.controller.events.isEmpty)
          _EmptyState(
            title: 'No sticking events yet',
            message: 'Use Diagnose to record a pan, heat, fat, food, cleaning, and technique details. Nothing is faked.',
          )
        else if (events.isEmpty)
          _EmptyState(
            title: 'No matching events',
            message: 'Clear search or choose a different pan type filter.',
            actionLabel: 'Clear filters',
            onAction: () {
              setState(() {
                _query = '';
                _panFilter = null;
                _searchController.clear();
              });
            },
          )
        else
          for (final event in events) ...[
            _EventCard(event: event, controller: widget.controller),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  List<StickingEvent> _filtered(List<StickingEvent> events) {
    final query = _query.trim().toLowerCase();
    return events.where((event) {
      final matchesType = _panFilter == null || event.panType == _panFilter;
      if (!matchesType) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      final haystack = [
        event.panName,
        event.panType.label,
        event.surfaceCondition.label,
        event.heatLevel.label,
        event.fatLevel.label,
        event.foodState.label,
        event.cleaningState.label,
        event.technique.label,
        event.stickingStage.label,
        event.retryResult.label,
        event.notes,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.controller});
  final StickingEvent event;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    const engine = StickingTriageEngine();
    final result = engine.evaluate(event, history: controller.events);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    event.panName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (result.replacementRecommended)
                  const Icon(
                    Icons.warning_amber,
                    semanticLabel: 'Replacement advised',
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${event.panType.label} • ${event.createdAt.toLocal().toString().split('.').first}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(event.surfaceCondition.label)),
                Chip(label: Text(event.heatLevel.label)),
                Chip(label: Text(event.fatLevel.label)),
                Chip(label: Text(event.retryResult.label)),
              ],
            ),
            if (event.notes.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(event.notes, maxLines: 3, overflow: TextOverflow.ellipsis),
            ],
            if (result.causes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Top possible cause: ${result.causes.first.cause.label}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _setResult(context, RetryResult.improved),
                  icon: const Icon(Icons.thumb_up_alt_outlined),
                  label: const Text('Improved'),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      _setResult(context, RetryResult.stillSticking),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Still sticking'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _setResult(context, RetryResult.noRetry),
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('Stopped safely'),
                ),
                TextButton.icon(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setResult(BuildContext context, RetryResult result) async {
    final ok = await controller.updateEvent(
      event.copyWith(retryResult: result, updatedAt: DateTime.now()),
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update local event.')),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text(
          'Delete local record for ${event.panName}? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteEvent(event.id);
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.inbox_outlined, size: 40),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
