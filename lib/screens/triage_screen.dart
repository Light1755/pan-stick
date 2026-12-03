import 'dart:math';

import 'package:flutter/material.dart';

import '../models/sticking_event.dart';
import '../services/app_controller.dart';
import '../services/sticking_triage_engine.dart';
import '../widgets/triage_result_card.dart';

class TriageScreen extends StatefulWidget {
  const TriageScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<TriageScreen> createState() => _TriageScreenState();
}

class _TriageScreenState extends State<TriageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _panNameController = TextEditingController();
  final _notesController = TextEditingController();
  final _random = Random();

  PanType _panType = PanType.nonstick;
  SurfaceCondition _surfaceCondition = SurfaceCondition.intact;
  HeatLevel _heatLevel = HeatLevel.medium;
  FatLevel _fatLevel = FatLevel.appropriate;
  FoodState _foodState = FoodState.roomTemperature;
  CleaningState _cleaningState = CleaningState.recentlyCleaned;
  Technique _technique = Technique.normal;
  StickingStage _stickingStage = StickingStage.unknown;
  RetryResult _retryResult = RetryResult.notTried;
  bool _isSaving = false;
  TriageResult? _result;
  StickingEvent? _lastSaved;

  @override
  void dispose() {
    _panNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Sticking-event triage',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Private offline diagnosis. Select observable facts; get ranked possible causes and conservative next safe steps. No AI, no network, no certainty.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        if (widget.controller.error != null) ...[
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                widget.controller.error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _panNameController,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Pan name *',
                  hintText: 'e.g. Blue nonstick skillet',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Enter a pan name.';
                  }
                  if (trimmed.length > 80) {
                    return 'Keep pan name to 80 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _EnumDropdown<PanType>(
                label: 'Pan type *',
                value: _panType,
                values: PanType.values,
                labelFor: (value) => value.label,
                onChanged: (value) => setState(() => _panType = value),
              ),
              const SizedBox(height: 12),
              _EnumDropdown<SurfaceCondition>(
                label: 'Surface condition *',
                value: _surfaceCondition,
                values: SurfaceCondition.values,
                labelFor: (value) => value.label,
                onChanged: (value) => setState(() => _surfaceCondition = value),
              ),
              const SizedBox(height: 12),
              _EnumDropdown<HeatLevel>(
                label: 'Heat level',
                value: _heatLevel,
                values: HeatLevel.values,
                labelFor: (value) => value.label,
                onChanged: (value) => setState(() => _heatLevel = value),
              ),
              const SizedBox(height: 12),
              _EnumDropdown<FatLevel>(
                label: 'Fat / spray',
                value: _fatLevel,
                values: FatLevel.values,
                labelFor: (value) => value.label,
                onChanged: (value) => setState(() => _fatLevel = value),
              ),
              const SizedBox(height: 12),
              _EnumDropdown<FoodState>(
                label: 'Food state',
                value: _foodState,
                values: FoodState.values,
                labelFor: (value) => value.label,
                onChanged: (value) => setState(() => _foodState = value),
              ),
              const SizedBox(height: 12),
              _EnumDropdown<CleaningState>(
                label: 'Cleaning / storage',
                value: _cleaningState,
                values: CleaningState.values,
                labelFor: (value) => value.label,
                onChanged: (value) => setState(() => _cleaningState = value),
              ),
              const SizedBox(height: 12),
              _EnumDropdown<Technique>(
                label: 'Technique',
                value: _technique,
                values: Technique.values,
                labelFor: (value) => value.label,
                onChanged: (value) => setState(() => _technique = value),
              ),
              const SizedBox(height: 12),
              _EnumDropdown<StickingStage>(
                label: 'When sticking appears',
                value: _stickingStage,
                values: StickingStage.values,
                labelFor: (value) => value.label,
                onChanged: (value) => setState(() => _stickingStage = value),
              ),
              const SizedBox(height: 12),
              _EnumDropdown<RetryResult>(
                label: 'Retry result',
                value: _retryResult,
                values: RetryResult.values,
                labelFor: (value) => value.label,
                onChanged: (value) => setState(() => _retryResult = value),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Manufacturer instructions, observations, retry…',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isSaving ? null : _submit,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _isSaving ? 'Saving locally…' : 'Save event and analyze',
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _preview,
                icon: const Icon(Icons.preview_outlined),
                label: const Text('Preview analysis without saving'),
              ),
            ],
          ),
        ),
        if (_result != null) ...[
          const SizedBox(height: 20),
          TriageResultCard(
            result: _result!,
            showReplacementWarnings:
                widget.controller.settings.showReplacementWarnings,
          ),
        ],
        if (_lastSaved != null) ...[
          const SizedBox(height: 12),
          Text(
            'Saved locally: ${_lastSaved!.panName}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  StickingEvent _buildEvent() {
    final now = DateTime.now();
    return StickingEvent(
      id: 'event-${now.microsecondsSinceEpoch}-${_random.nextInt(1000000000)}',
      panName: _panNameController.text.trim(),
      panType: _panType,
      surfaceCondition: _surfaceCondition,
      heatLevel: _heatLevel,
      fatLevel: _fatLevel,
      foodState: _foodState,
      cleaningState: _cleaningState,
      technique: _technique,
      stickingStage: _stickingStage,
      retryResult: _retryResult,
      notes: _notesController.text.trim(),
      createdAt: now,
      updatedAt: now,
    );
  }

  void _preview() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final event = _buildEvent();
    const engine = StickingTriageEngine();
    setState(() {
      _result = engine.evaluate(event, history: widget.controller.events);
      _lastSaved = null;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSaving = true);
    final event = _buildEvent();
    const engine = StickingTriageEngine();
    final result = engine.evaluate(event, history: widget.controller.events);
    final ok = await widget.controller.addEvent(event);
    if (!mounted) {
      return;
    }
    setState(() {
      _isSaving = false;
      _result = result;
      _lastSaved = ok ? event : null;
    });
    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Saved locally. No cloud upload.')),
      );
      _notesController.clear();
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save locally.')),
      );
    }
  }
}

class _EnumDropdown<T> extends StatelessWidget {
  const _EnumDropdown({
    required this.label,
    required this.value,
    required this.values,
    required this.labelFor,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> values;
  final String Function(T value) labelFor;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final item in values)
          DropdownMenuItem<T>(value: item, child: Text(labelFor(item))),
      ],
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }
}
