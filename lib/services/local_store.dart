import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/sticking_event.dart';

class LocalStoreException implements Exception {
  const LocalStoreException(this.message, [this.cause]);
  final String message;
  final Object? cause;

  @override
  String toString() => cause == null ? message : '$message: $cause';
}

class LocalStore {
  LocalStore({Future<SharedPreferences> Function()? preferencesLoader})
    : _preferencesLoader = preferencesLoader ?? SharedPreferences.getInstance;

  static const eventsKey = 'pan_stick.events.v1';
  static const darkModeKey = 'pan_stick.settings.dark_mode.v1';
  static const reducedMotionKey = 'pan_stick.settings.reduced_motion.v1';
  static const replacementWarningsKey =
      'pan_stick.settings.replacement_warnings.v1';

  final Future<SharedPreferences> Function() _preferencesLoader;

  Future<List<StickingEvent>> loadEvents() async {
    try {
      final prefs = await _preferencesLoader();
      final raw = prefs.getString(eventsKey);
      if (raw == null || raw.trim().isEmpty) {
        return const [];
      }
      final events = StickingEvent.listFromJson(raw);
      events.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return events;
    } on FormatException catch (error) {
      throw LocalStoreException(
        'Saved events are corrupt; local data was not changed.',
        error,
      );
    } on TypeError catch (error) {
      throw LocalStoreException(
        'Saved events have an invalid shape; local data was not changed.',
        error,
      );
    } catch (error) {
      throw LocalStoreException('Could not read local saved events.', error);
    }
  }

  Future<void> saveEvents(List<StickingEvent> events) async {
    try {
      final prefs = await _preferencesLoader();
      final sorted = [...events]
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      final ok = await prefs.setString(
        eventsKey,
        jsonEncode(sorted.map((event) => event.toJson()).toList()),
      );
      if (!ok) {
        throw const LocalStoreException('Could not save local events.');
      }
    } on LocalStoreException {
      rethrow;
    } catch (error) {
      throw LocalStoreException('Could not save local events.', error);
    }
  }

  Future<void> clearEvents() async {
    try {
      final prefs = await _preferencesLoader();
      final ok = await prefs.remove(eventsKey);
      if (!ok && prefs.containsKey(eventsKey)) {
        throw const LocalStoreException('Could not clear local events.');
      }
    } catch (error) {
      if (error is LocalStoreException) {
        rethrow;
      }
      throw LocalStoreException('Could not clear local events.', error);
    }
  }

  Future<AppSettings> loadSettings() async {
    try {
      final prefs = await _preferencesLoader();
      return AppSettings(
        darkMode: prefs.getBool(darkModeKey) ?? false,
        reducedMotion: prefs.getBool(reducedMotionKey) ?? false,
        showReplacementWarnings: prefs.getBool(replacementWarningsKey) ?? true,
      );
    } catch (error) {
      throw LocalStoreException('Could not read local settings.', error);
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    try {
      final prefs = await _preferencesLoader();
      await prefs.setBool(darkModeKey, settings.darkMode);
      await prefs.setBool(reducedMotionKey, settings.reducedMotion);
      await prefs.setBool(
        replacementWarningsKey,
        settings.showReplacementWarnings,
      );
    } catch (error) {
      throw LocalStoreException('Could not save local settings.', error);
    }
  }
}
