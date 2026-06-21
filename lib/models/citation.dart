class Citation {
  final int id;
  final String auteur;
  // FIX: `oeuvre text` in SQL has no NOT NULL constraint, so it can be null.
  // Storing it as non-null with a fallback keeps the rest of the UI simple.
  final String oeuvre;
  final String citation;
  // FIX: `theme text` also has no NOT NULL constraint in the SQL schema.
  final String theme;
  // Optional — populated when the columns exist in Supabase.
  final String? mouvement;
  final String? objet;
  final String? explication;

  Citation({
    required this.id,
    required this.auteur,
    required this.oeuvre,
    required this.citation,
    required this.theme,
    this.mouvement,
    this.objet,
    this.explication,
  });

  factory Citation.fromJson(Map<String, dynamic> json) {
    return Citation(
      id: json['id'] as int,
      auteur: json['auteur'] as String,
      // FIX: Fallback to empty string if oeuvre is null in DB.
      oeuvre: (json['oeuvre'] as String?) ?? '',
      citation: json['citation'] as String,
      // FIX: Fallback to empty string if theme is null in DB.
      theme: (json['theme'] as String?) ?? '',
      // These columns don't exist yet — will always be null until you add them.
      mouvement: json['mouvement'] as String?,
      objet: json['objet'] as String?,
      explication: json['explication'] as String?,
    );
  }

  bool get hasExplication =>
      explication != null && explication!.trim().isNotEmpty;
}