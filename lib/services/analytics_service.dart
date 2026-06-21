import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks how long a user pauses on each citation before swiping away.
/// Data is stored locally in SharedPreferences (no network call, no PII).
/// Use [getTopPauses] to see which citations resonate most.
class AnalyticsService {
  static const _key = 'swipe_durations_v1';

  /// Map from citation id (as String) → total ms spent viewing it (cumulative
  /// across all views).
  Map<int, int> _durations = {};
  bool _loaded = false;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_key);
    if (stored != null && stored.isNotEmpty) {
      try {
        final decoded = jsonDecode(stored) as Map<String, dynamic>;
        _durations = decoded.map((k, v) => MapEntry(int.parse(k), v as int));
      } catch (_) {
        _durations = {};
      }
    }
    _loaded = true;
  }

  Future<void> recordView(int citationId, Duration duration) async {
    // Ignore sub-500ms flashes — the user didn't actually read it.
    if (duration.inMilliseconds < 500) return;
    await _ensureLoaded();
    _durations[citationId] =
        (_durations[citationId] ?? 0) + duration.inMilliseconds;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_durations.map((k, v) => MapEntry(k.toString(), v))),
    );
  }

  Future<List<MapEntry<int, int>>> getTopPauses({int limit = 20}) async {
    await _ensureLoaded();
    final sorted = _durations.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(limit).toList();
  }

  Future<void> reset() async {
    _durations = {};
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}