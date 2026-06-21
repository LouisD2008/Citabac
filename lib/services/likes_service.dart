import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LikesService {
  static const _key = 'liked_citation_ids';

  Set<int> _likedIds = {};
  bool _loaded = false;

  // Reactive notifier — any widget listening rebuilds automatically on change
  final ValueNotifier<Set<int>> likedNotifier = ValueNotifier({});

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key) ?? [];
    _likedIds = stored.map((s) => int.tryParse(s) ?? -1).where((i) => i != -1).toSet();
    _loaded = true;
    likedNotifier.value = Set.unmodifiable(_likedIds);
  }

  Future<Set<int>> getLikedIds() async {
    await _ensureLoaded();
    return Set.unmodifiable(_likedIds);
  }

  /// Synchronous snapshot — only valid after [_ensureLoaded] has run once.
  /// The notifier is the source of truth for reactive UIs.
  List<int> get likedIdsListSync => _likedIds.toList();

  bool isLikedSync(int id) => _likedIds.contains(id);

  Future<bool> toggleLike(int id) async {
    await _ensureLoaded();
    if (_likedIds.contains(id)) {
      _likedIds.remove(id);
    } else {
      _likedIds.add(id);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _likedIds.map((i) => i.toString()).toList());
    likedNotifier.value = Set.unmodifiable(_likedIds);
    return _likedIds.contains(id);
  }

  Future<bool> isLiked(int id) async {
    await _ensureLoaded();
    return _likedIds.contains(id);
  }

  int get likedCount => _likedIds.length;

  void dispose() {
    likedNotifier.dispose();
  }
}