import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/citation_service.dart';
import '../main.dart' show themeNotifier;

class HomeScreen extends StatefulWidget {
  final String selectedAuteur;
  final String selectedOeuvre;
  final String selectedTheme;
  final String selectedObjet;
  final String selectedMouvement;
  final void Function({
    required String auteur,
    required String oeuvre,
    required String theme,
    required String objet,
    required String mouvement,
  }) onFiltersChanged;
  final VoidCallback onGoToSwipe;

  const HomeScreen({
    super.key,
    required this.selectedAuteur,
    required this.selectedOeuvre,
    required this.selectedTheme,
    required this.selectedObjet,
    required this.selectedMouvement,
    required this.onFiltersChanged,
    required this.onGoToSwipe,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _service = CitationService();

  List<String> _auteurs = ['Tous'];
  bool _loading = true;

  late TabController _tabController;

  late String _selectedAuteur;
  late String _selectedOeuvre;
  late String _selectedTheme;
  late String _selectedObjet;
  late String _selectedMouvement;

  final List<String> _themes = [
    'Tous', 'Liberté', 'Amour', 'Pouvoir', 'Nature',
    'Société', 'Temps/Mort', 'Identité', 'Justice',
  ];

  final List<Map<String, Object>> _objets = [
    {'label': 'Tous', 'icon': Icons.grid_view},
    {'label': 'Poésie', 'icon': Icons.auto_awesome_outlined},
    {'label': 'Littérature d\'idées', 'icon': Icons.lightbulb_outline},
    {'label': 'Roman & Récit', 'icon': Icons.menu_book_outlined},
    {'label': 'Théâtre', 'icon': Icons.theater_comedy_outlined},
  ];

  final List<Map<String, Object>> _mouvements = [
    {'label': 'Tous', 'icon': Icons.grid_view},
    {'label': 'Humanisme', 'icon': Icons.account_balance_outlined},
    {'label': 'Classicisme', 'icon': Icons.balance},
    {'label': 'Lumières', 'icon': Icons.lightbulb_outline},
    {'label': 'Romantisme', 'icon': Icons.favorite_border},
    {'label': 'Réalisme', 'icon': Icons.search},
    {'label': 'Symbolisme', 'icon': Icons.blur_on_outlined},
    {'label': 'Existentialisme', 'icon': Icons.psychology_outlined},
  ];

  final Map<String, List<String>> _oeuvresParAuteur = {
    'Molière': ['Toutes', 'Le Misanthrope', 'Dom Juan', 'Tartuffe', 'L\'Avare', 'Le Bourgeois gentilhomme', 'Les Femmes savantes', 'Le Malade imaginaire', 'L\'École des femmes'],
    'Voltaire': ['Toutes', 'Candide', 'Zadig', 'Dictionnaire philosophique', 'L\'Ingénu', 'Micromégas', 'Lettres philosophiques', 'Traité sur la tolérance'],
    'Victor Hugo': ['Toutes', 'Les Misérables', 'Les Contemplations', 'Notre-Dame de Paris', 'Hernani', 'Ruy Blas', 'Les Châtiments'],
    'Baudelaire': ['Toutes', 'Les Fleurs du Mal', 'Le Spleen de Paris'],
    'Camus': ['Toutes', 'L\'Étranger', 'La Peste', 'Le Mythe de Sisyphe', 'L\'Homme révolté', 'La Chute', 'Noces', 'Le Premier Homme'],
    'Sartre': ['Toutes', 'Huis Clos', 'La Nausée', 'Les Mains sales', 'Les Mots', 'L\'Être et le Néant', 'L\'Existentialisme est un humanisme'],
    'Flaubert': ['Toutes', 'Madame Bovary', 'L\'Éducation sentimentale', 'Bouvard et Pécuchet', 'Salammbô', 'Un cœur simple'],
    'Zola': ['Toutes', 'Germinal', 'Nana', 'L\'Assommoir', 'Au Bonheur des Dames', 'La Bête humaine', 'Thérèse Raquin', 'J\'Accuse'],
    'Racine': ['Toutes', 'Phèdre', 'Andromaque', 'Britannicus', 'Bérénice', 'Iphigénie', 'Athalie', 'Bajazet'],
    'Montaigne': ['Toutes', 'Essais'],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _selectedAuteur = widget.selectedAuteur;
    _selectedOeuvre = widget.selectedOeuvre;
    _selectedTheme = widget.selectedTheme;
    _selectedObjet = widget.selectedObjet;
    _selectedMouvement = widget.selectedMouvement;
    _loadFilters();
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedAuteur != oldWidget.selectedAuteur ||
        widget.selectedOeuvre != oldWidget.selectedOeuvre ||
        widget.selectedTheme != oldWidget.selectedTheme ||
        widget.selectedObjet != oldWidget.selectedObjet ||
        widget.selectedMouvement != oldWidget.selectedMouvement) {
      setState(() {
        _selectedAuteur = widget.selectedAuteur;
        _selectedOeuvre = widget.selectedOeuvre;
        _selectedTheme = widget.selectedTheme;
        _selectedObjet = widget.selectedObjet;
        _selectedMouvement = widget.selectedMouvement;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFilters() async {
    final auteurs = await _service.fetchAuteurs();
    if (!mounted) return;
    setState(() {
      _auteurs = auteurs;
      _loading = false;
    });
  }

  void _updateFilter({
    String? auteur,
    String? oeuvre,
    String? theme,
    String? objet,
    String? mouvement,
  }) {
    setState(() {
      if (auteur != null) _selectedAuteur = auteur;
      if (oeuvre != null) _selectedOeuvre = oeuvre;
      if (theme != null) _selectedTheme = theme;
      if (objet != null) _selectedObjet = objet;
      if (mouvement != null) _selectedMouvement = mouvement;
    });
    widget.onFiltersChanged(
      auteur: auteur ?? _selectedAuteur,
      oeuvre: oeuvre ?? _selectedOeuvre,
      theme: theme ?? _selectedTheme,
      objet: objet ?? _selectedObjet,
      mouvement: mouvement ?? _selectedMouvement,
    );
  }

  bool get _hasActiveFilters =>
      _selectedAuteur != 'Tous' ||
      _selectedOeuvre != 'Toutes' ||
      _selectedTheme != 'Tous' ||
      _selectedObjet != 'Tous' ||
      _selectedMouvement != 'Tous';

  String _buildFilterSummary() {
    List<String> parts = [];
    if (_selectedAuteur != 'Tous') parts.add(_selectedAuteur);
    if (_selectedOeuvre != 'Toutes') parts.add(_selectedOeuvre);
    if (_selectedTheme != 'Tous') parts.add(_selectedTheme);
    if (_selectedObjet != 'Tous') parts.add(_selectedObjet);
    if (_selectedMouvement != 'Tous') parts.add(_selectedMouvement);
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F0F1A) : const Color(0xFFF5F1E8);
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final muted =
        isDark ? const Color(0xFF8888AA) : const Color(0xFF6B6B7B);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Citations',
                          style: GoogleFonts.playfairDisplay(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: fg,
                              letterSpacing: -1)),
                      Text('Bac de Français 2026',
                          style: GoogleFonts.lora(
                              fontSize: 14, color: muted, letterSpacing: 1)),
                    ],
                  ),
                  Row(
                    children: [
                      // Theme toggle
                      ValueListenableBuilder<ThemeMode>(
                        valueListenable: themeNotifier,
                        builder: (context, mode, _) {
                          return GestureDetector(
                            onTap: () => themeNotifier.toggle(),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: (isDark ? Colors.white : Colors.black)
                                    .withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isDark
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                size: 20,
                                color: muted,
                              ),
                            ),
                          );
                        },
                      ),
                      if (_hasActiveFilters) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedAuteur = 'Tous';
                              _selectedOeuvre = 'Toutes';
                              _selectedTheme = 'Tous';
                              _selectedObjet = 'Tous';
                              _selectedMouvement = 'Tous';
                            });
                            widget.onFiltersChanged(
                              auteur: 'Tous',
                              oeuvre: 'Toutes',
                              theme: 'Tous',
                              objet: 'Tous',
                              mouvement: 'Tous',
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.red.withValues(alpha: 0.4)),
                            ),
                            child: const Text('Reset',
                                style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF6C63FF),
              indicatorWeight: 2,
              labelColor: fg,
              unselectedLabelColor: muted,
              labelStyle:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              tabs: const [
                Tab(text: 'BAC 2026'),
                Tab(text: 'THÈME'),
                Tab(text: 'MOUVEMENT'),
                Tab(text: 'AUTEUR'),
              ],
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildBac2026Tab(isDark, muted),
                        _buildThemeTab(isDark, muted),
                        _buildMouvementTab(isDark, muted),
                        _buildAuteurTab(isDark, muted),
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                children: [
                  if (_hasActiveFilters)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(_buildFilterSummary(),
                          style: TextStyle(color: muted, fontSize: 12),
                          textAlign: TextAlign.center),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: widget.onGoToSwipe,
                      child: Text('Commencer →',
                          style: GoogleFonts.lora(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuteurTab(bool isDark, Color muted) {
    final oeuvres = _selectedAuteur != 'Tous'
        ? (_oeuvresParAuteur[_selectedAuteur] ?? ['Toutes'])
        : <String>[];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('Auteur', muted),
          const SizedBox(height: 16),
          ..._auteurs.map((a) => _rowOption(
                a,
                _auteurIcon(a),
                _selectedAuteur == a,
                const Color(0xFF6C63FF),
                () => _updateFilter(auteur: a, oeuvre: 'Toutes'),
                isDark,
                muted,
              )),
          if (_selectedAuteur != 'Tous') ...[
            const SizedBox(height: 8),
            _sectionLabel('Œuvre', muted),
            const SizedBox(height: 16),
            ...oeuvres.map((o) {
              final IconData oeuvreIcon =
                  o == 'Toutes' ? Icons.library_books : Icons.menu_book;
              return _rowOption(
                o,
                oeuvreIcon,
                _selectedOeuvre == o,
                const Color(0xFF00B4D8),
                () => _updateFilter(oeuvre: o),
                isDark,
                muted,
              );
            }),
          ],
        ],
      ),
    );
  }

  IconData _auteurIcon(String auteur) {
    const icons = {
      'Tous': Icons.people,
      'Molière': Icons.theater_comedy,
      'Voltaire': Icons.lightbulb_outline,
      'Victor Hugo': Icons.history_edu,
      'Baudelaire': Icons.auto_stories,
      'Camus': Icons.psychology,
      'Sartre': Icons.self_improvement,
      'Flaubert': Icons.edit_note,
      'Zola': Icons.search,
      'Racine': Icons.balance,
      'Montaigne': Icons.school,
    };
    return icons[auteur] ?? Icons.person_outline;
  }

  Widget _buildThemeTab(bool isDark, Color muted) {
    const themeIcons = {
      'Tous': Icons.grid_view,
      'Liberté': Icons.open_in_full,
      'Amour': Icons.favorite_border,
      'Pouvoir': Icons.shield_outlined,
      'Nature': Icons.park_outlined,
      'Société': Icons.groups_outlined,
      'Temps/Mort': Icons.hourglass_empty,
      'Identité': Icons.person_search_outlined,
      'Justice': Icons.balance,
    };
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('Thème', muted),
          const SizedBox(height: 16),
          ..._themes.map((t) => _rowOption(
                t,
                themeIcons[t] ?? Icons.label_outline,
                _selectedTheme == t,
                _themeColor(t),
                () => _updateFilter(theme: t),
                isDark,
                muted,
              )),
        ],
      ),
    );
  }

  Widget _buildBac2026Tab(bool isDark, Color muted) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('Objet d\'étude — Bac 2026', muted),
          const SizedBox(height: 6),
          Text('Les 4 objets d\'étude officiels du programme',
              style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 16),
          ..._objets.map((o) {
            final String label = o['label']! as String;
            final IconData icon = o['icon']! as IconData;
            return _rowOption(
              label,
              icon,
              _selectedObjet == label,
              const Color(0xFF6C63FF),
              () => _updateFilter(objet: label),
              isDark,
              muted,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMouvementTab(bool isDark, Color muted) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('Mouvement littéraire', muted),
          const SizedBox(height: 16),
          ..._mouvements.map((m) {
            final String label = m['label']! as String;
            final IconData icon = m['icon']! as IconData;
            return _rowOption(
              label,
              icon,
              _selectedMouvement == label,
              const Color(0xFFFF6584),
              () => _updateFilter(mouvement: label),
              isDark,
              muted,
            );
          }),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label, Color muted) => Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: muted,
          letterSpacing: 2,
        ),
      );

  Widget _rowOption(
    String label,
    IconData icon,
    bool selected,
    Color color,
    VoidCallback onTap,
    bool isDark,
    Color muted,
  ) {
    final rowBg =
        isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08);
    final labelColor = selected
        ? (isDark ? Colors.white : const Color(0xFF1A1A2E))
        : muted;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : rowBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : borderColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          Icon(icon, color: selected ? color : muted, size: 20),
          const SizedBox(width: 14),
          Text(label,
              style: TextStyle(
                  color: labelColor,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 15)),
          const Spacer(),
          if (selected) Icon(Icons.check_circle, color: color, size: 20),
        ]),
      ),
    );
  }

  Color _themeColor(String theme) {
    const colors = {
      'Amour': Color(0xFFE57373),
      'Liberté': Color(0xFF81C784),
      'Pouvoir': Color(0xFF9575CD),
      'Nature': Color(0xFF4DB6AC),
      'Société': Color(0xFF64B5F6),
      'Temps/Mort': Color(0xFF90A4AE),
      'Identité': Color(0xFFFFB74D),
      'Justice': Color(0xFFF06292),
      'Tous': Color(0xFF6C63FF),
    };
    return colors[theme] ?? const Color(0xFF6C63FF);
  }
}