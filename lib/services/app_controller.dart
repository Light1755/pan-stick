import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/sticking_event.dart';
import 'local_store.dart';

class AppController extends ChangeNotifier {
  AppController({LocalStore? store}) : _store = store ?? LocalStore();

  final LocalStore _store;

  List<StickingEvent> _events = const [];
  AppSettings _settings = const AppSettings();
  bool _isLoading = true;
  String? _error;

  List<StickingEvent> get events => List.unmodifiable(_events);
  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final loadedEvents = await _store.loadEvents();
      final loadedSettings = await _store.loadSettings();
      _events = loadedEvents;
      _settings = loadedSettings;
    } on LocalStoreException catch (error) {
      _error = error.message;
    } catch (error) {
      _error = 'Could not load local data.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addEvent(StickingEvent event) async {
    return _mutate(() async {
      final next = [
        event,
        ..._events.where((existing) => existing.id != event.id),
      ];
      await _store.saveEvents(next);
      _events = next;
    });
  }

  Future<bool> updateEvent(StickingEvent event) async {
    return _mutate(() async {
      final next = _events
          .map((existing) => existing.id == event.id ? event : existing)
          .toList();
      await _store.saveEvents(next);
      _events = next;
    });
  }

  Future<bool> deleteEvent(String id) async {
    return _mutate(() async {
      final next = _events.where((existing) => existing.id != id).toList();
      await _store.saveEvents(next);
      _events = next;
    });
  }

  Future<bool> clearEvents() async {
    return _mutate(() async {
      await _store.clearEvents();
      _events = const [];
    });
  }

  Future<bool> setDarkMode(bool value) =>
      _setSettings(_settings.copyWith(darkMode: value));
  Future<bool> setReducedMotion(bool value) =>
      _setSettings(_settings.copyWith(reducedMotion: value));
  Future<bool> setShowReplacementWarnings(bool value) =>
      _setSettings(_settings.copyWith(showReplacementWarnings: value));

  Future<bool> _setSettings(AppSettings next) async {
    return _mutate(() async {
      await _store.saveSettings(next);
      _settings = next;
    });
  }

  Future<bool> _mutate(Future<void> Function() action) async {
    try {
      await action();
      _error = null;
      notifyListeners();
      return true;
    } on LocalStoreException catch (error) {
      _error = error.message;
      notifyListeners();
      return false;
    } catch (error) {
      _error = 'Could not update local data.';
      notifyListeners();
      return false;
    }
  }

  String exportJson() {
    return const JsonEncoder.withIndent('  ')
        .convert(_events.map((event) => event.toJson()).toList());
  }
}
