import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/citation.dart';

// Client-side fallback mappings — used only if the DB columns `mouvement`
// and `objet` don't exist yet. Once you add them in Supabase, these become
// dead code and filtering is done server-side.
const Map<String, String> _auteurMouvement = {
  'Montaigne': 'Humanisme',
  'Molière': 'Classicisme',
  'Racine': 'Classicisme',
  'Voltaire': 'Lumières',
  'Victor Hugo': 'Romantisme',
  'Flaubert': 'Réalisme',
  'Zola': 'Réalisme',
  'Baudelaire': 'Symbolisme',
  'Camus': 'Existentialisme',
  'Sartre': 'Existentialisme',
};

const Map<String, String> _auteurObjet = {
  'Molière': 'Théâtre',
  'Racine': 'Théâtre',
  'Victor Hugo': 'Poésie',
  'Baudelaire': 'Poésie',
  'Voltaire': "Littérature d'idées",
  'Montaigne': "Littérature d'idées",
  'Flaubert': 'Roman & Récit',
  'Zola': 'Roman & Récit',
  'Camus': 'Roman & Récit',
  'Sartre': 'Roman & Récit',
};

class CitationException implements Exception {
  final String message;
  CitationException(this.message);
  @override
  String toString() => message;
}

class CitationService {
  final _client = Supabase.instance.client;

  /// Set to `true` once you add `mouvement` and `objet` columns in Supabase
  /// and backfill them. The service will then filter server-side.
  static const bool useServerSideMouvementObjet = false;

  Future<List<Citation>> fetchCitations({
    String? auteur,
    String? theme,
    String? oeuvre,
    String? objet,
    String? mouvement,
  }) async {
    try {
      // FIX: Build filters as a Map and apply them cleanly without `as dynamic`
      // casts that break Supabase's internal builder state.
      final filters = <String, String>{};

      if (auteur != null && auteur != 'Tous') filters['auteur'] = auteur;
      if (theme != null && theme != 'Tous') filters['theme'] = theme;
      if (oeuvre != null && oeuvre != 'Toutes') filters['oeuvre'] = oeuvre;

      if (useServerSideMouvementObjet) {
        if (mouvement != null && mouvement != 'Tous') filters['mouvement'] = mouvement;
        if (objet != null && objet != 'Tous') filters['objet'] = objet;
      }

      // Build the query step-by-step using the correctly typed builder.
      var query = _client.from('citations').select();
      PostgrestFilterBuilder<List<Map<String, dynamic>>> filtered = query;

      for (final entry in filters.entries) {
        filtered = filtered.eq(entry.key, entry.value);
      }

      final response = await filtered.order('id');

      List<Citation> results =
          (response as List).map((e) => Citation.fromJson(e)).toList();

      // Client-side fallback filtering (only runs while columns don't exist)
      if (!useServerSideMouvementObjet) {
        if (mouvement != null && mouvement != 'Tous') {
          final auteursInMouvement = _auteurMouvement.entries
              .where((e) => e.value == mouvement)
              .map((e) => e.key)
              .toSet();
          results =
              results.where((c) => auteursInMouvement.contains(c.auteur)).toList();
        }
        if (objet != null && objet != 'Tous') {
          final auteursInObjet = _auteurObjet.entries
              .where((e) => e.value == objet)
              .map((e) => e.key)
              .toSet();
          results =
              results.where((c) => auteursInObjet.contains(c.auteur)).toList();
        }
      }

      return results;
    } on PostgrestException catch (e) {
      throw CitationException('Erreur Supabase : ${e.message}');
    } catch (e) {
      throw CitationException('Erreur réseau. Vérifie ta connexion. ($e)');
    }
  }

  /// Fetch only the citations whose ids are in [ids]. Used by the favoris
  /// screen so we don't download the whole table just to filter client-side.
  Future<List<Citation>> fetchByIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    try {
      final response =
          await _client.from('citations').select().inFilter('id', ids);
      return (response as List).map((e) => Citation.fromJson(e)).toList();
    } on PostgrestException catch (e) {
      throw CitationException('Erreur Supabase : ${e.message}');
    } catch (e) {
      throw CitationException('Erreur réseau. Vérifie ta connexion.');
    }
  }

  Future<List<String>> fetchAuteurs() async {
    try {
      final response =
          await _client.from('citations').select('auteur').order('auteur');
      final all =
          (response as List).map((e) => e['auteur'] as String).toSet().toList();
      all.sort();
      return ['Tous', ...all];
    } catch (e) {
      return ['Tous'];
    }
  }
}