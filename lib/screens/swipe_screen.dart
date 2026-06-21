import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/citation.dart';
import '../services/citation_service.dart';
import '../services/likes_service.dart';
import '../services/analytics_service.dart';
import '../services/share_service.dart';
import '../widgets/flippable_card.dart';

class SwipeScreen extends StatefulWidget {
  final String auteur;
  final String theme;
  final String oeuvre;
  final String objet;
  final String mouvement;
  final LikesService likesService;
  final AnalyticsService analyticsService;

  const SwipeScreen({
    super.key,
    required this.auteur,
    required this.theme,
    required this.oeuvre,
    required this.objet,
    required this.mouvement,
    required this.likesService,
    required this.analyticsService,
  });

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  final _service = CitationService();
  final _shareService = ShareService();
  List<Citation> _citations = [];
  bool _loading = true;
  String? _error;
  late PageController _pageController;
  int _currentIndex = 0;

  // Tracks which card is currently showing its back face.
  // Using a Set lets flip state persist if the user scrolls away and back.
  final Set<int> _flippedIds = {};

  DateTime? _currentViewStart;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _load();
  }

  @override
  void didUpdateWidget(SwipeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.auteur != oldWidget.auteur ||
        widget.theme != oldWidget.theme ||
        widget.oeuvre != oldWidget.oeuvre ||
        widget.objet != oldWidget.objet ||
        widget.mouvement != oldWidget.mouvement) {
      _load();
    }
  }

  @override
  void dispose() {
    _recordCurrentView();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _service.fetchCitations(
        auteur: widget.auteur,
        theme: widget.theme,
        oeuvre: widget.oeuvre,
        objet: widget.objet,
        mouvement: widget.mouvement,
      );
      data.shuffle();
      await widget.likesService.getLikedIds();
      if (!mounted) return;
      setState(() {
        _citations = data;
        _loading = false;
        _currentIndex = 0;
        _flippedIds.clear(); // fresh filter = all cards front-side
      });
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
      _currentViewStart = DateTime.now();
    } on CitationException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _recordCurrentView() {
    if (_currentViewStart == null) return;
    if (_currentIndex < 0 || _currentIndex >= _citations.length) return;
    final id = _citations[_currentIndex].id;
    final duration = DateTime.now().difference(_currentViewStart!);
    widget.analyticsService.recordView(id, duration);
    _currentViewStart = null;
  }

  void _onPageChanged(int newIndex) {
    _recordCurrentView();
    // Auto-unflip the card we're leaving, so returning to it shows the quote
    if (_currentIndex < _citations.length) {
      _flippedIds.remove(_citations[_currentIndex].id);
    }
    setState(() => _currentIndex = newIndex);
    _currentViewStart = DateTime.now();
  }

  Future<void> _toggleLike(int id) async {
    HapticFeedback.mediumImpact();
    await widget.likesService.toggleLike(id);
  }

  Future<void> _share(Citation c) async {
    HapticFeedback.selectionClick();
    await _shareService.shareCitation(c, accent: _themeAccent(c.theme));
  }

  void _toggleFlip(int id) {
    HapticFeedback.lightImpact();
    setState(() {
      if (_flippedIds.contains(id)) {
        _flippedIds.remove(id);
      } else {
        _flippedIds.add(id);
      }
    });
  }

  Color _cardGradientTop(String theme) {
    const colors = {
      'Amour': Color(0xFF3D0A0A),
      'Liberté': Color(0xFF0A2A0A),
      'Pouvoir': Color(0xFF1A0A3D),
      'Nature': Color(0xFF0A2A25),
      'Société': Color(0xFF0A1A3D),
      'Temps/Mort': Color(0xFF1A1A1A),
      'Identité': Color(0xFF2A1A0A),
      'Justice': Color(0xFF3D0A1A),
    };
    return colors[theme] ?? const Color(0xFF0F0F1A);
  }

  Color _themeAccent(String theme) {
    const colors = {
      'Amour': Color(0xFFE57373),
      'Liberté': Color(0xFF81C784),
      'Pouvoir': Color(0xFF9575CD),
      'Nature': Color(0xFF4DB6AC),
      'Société': Color(0xFF64B5F6),
      'Temps/Mort': Color(0xFF90A4AE),
      'Identité': Color(0xFFFFB74D),
      'Justice': Color(0xFFF06292),
    };
    return colors[theme] ?? const Color(0xFF80CBC4);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F0F1A),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF))),
      );
    }
    if (_error != null) {
      return _buildError();
    }
    if (_citations.isEmpty) {
      return _buildEmpty();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            onPageChanged: _onPageChanged,
            itemCount: _citations.length,
            itemBuilder: (context, index) {
              final c = _citations[index];
              final isFlipped = _flippedIds.contains(c.id);
              return FlippableCard(
                isFlipped: isFlipped,
                front: _buildFront(c),
                back: _buildBack(c),
              );
            },
          ),
          // Action column (like, share) — hidden when flipped for cleaner reading
          if (!_flippedIds.contains(_citations[_currentIndex].id))
            Positioned(
              right: 20,
              bottom: MediaQuery.of(context).size.height * 0.24,
              child: _buildActionColumn(_citations[_currentIndex]),
            ),
          if (_currentIndex == 0 && !_flippedIds.contains(_citations[0].id))
            const Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Icon(Icons.keyboard_arrow_down, color: Colors.white38, size: 28),
                  Text('Swipe pour continuer',
                      style: TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // -------- FRONT (citation) --------
  Widget _buildFront(Citation c) {
    final accent = _themeAccent(c.theme);
    final gradTop = _cardGradientTop(c.theme);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [gradTop, Colors.black],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 60, 28, 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _themeBadge(c, accent),
              const Spacer(),
              Text('❝',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 60,
                    color: accent.withValues(alpha: 0.3),
                    height: 1,
                  )),
              const SizedBox(height: 8),
              Padding(
                // leave room on the right so action column doesn't overlap
                padding: const EdgeInsets.only(right: 66),
                child: Text(
                  c.citation,
                  style: GoogleFonts.lora(
                    fontSize: 22,
                    color: Colors.white,
                    height: 1.55,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              if (c.hasExplication) ...[
                const SizedBox(height: 20),
                _explicationButton(c, accent),
              ],
              const Spacer(),
              Container(height: 1, color: Colors.white10),
              const SizedBox(height: 20),
              _authorRow(c, accent),
            ],
          ),
        ),
      ),
    );
  }

  // -------- BACK (explication) --------
  Widget _buildBack(Citation c) {
    final accent = _themeAccent(c.theme);
    final gradTop = _cardGradientTop(c.theme);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [gradTop, Colors.black],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 60, 28, 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header — "Analyse" + close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline,
                          color: accent, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'ANALYSE',
                        style: GoogleFonts.playfairDisplay(
                          color: accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => _toggleFlip(c.id),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white70, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Short reminder of the quote (so the user has context)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border(
                    left: BorderSide(color: accent, width: 3),
                  ),
                ),
                child: Text(
                  c.citation,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.lora(
                    fontSize: 14,
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // The explication — scrollable if long
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    c.explication ?? '',
                    style: GoogleFonts.lora(
                      fontSize: 16,
                      color: Colors.white,
                      height: 1.65,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(height: 1, color: Colors.white10),
              const SizedBox(height: 14),
              _authorRow(c, accent),
            ],
          ),
        ),
      ),
    );
  }

  // -------- Shared pieces --------
  Widget _themeBadge(Citation c, Color accent) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withValues(alpha: 0.5)),
          ),
          child: Text(
            c.theme,
            style: TextStyle(
              color: accent,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _explicationButton(Citation c, Color accent) {
    return GestureDetector(
      onTap: () => _toggleFlip(c.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accent.withValues(alpha: 0.4), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lightbulb_outline, color: accent, size: 18),
            const SizedBox(width: 8),
            Text(
              'Voir l\'analyse',
              style: GoogleFonts.lora(
                color: accent,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.flip_camera_android_outlined,
                color: accent.withValues(alpha: 0.7), size: 16),
          ],
        ),
      ),
    );
  }

  Widget _authorRow(Citation c, Color accent) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(color: accent.withValues(alpha: 0.5)),
          ),
          child: Center(
            child: Text(
              c.auteur[0],
              style: GoogleFonts.playfairDisplay(
                color: accent,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.auteur,
                  style: GoogleFonts.playfairDisplay(
                    color: accent,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  )),
              Text(c.oeuvre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.lora(
                    color: Colors.white38,
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                  )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionColumn(Citation c) {
    return Column(
      children: [
        ValueListenableBuilder<Set<int>>(
          valueListenable: widget.likesService.likedNotifier,
          builder: (context, likedIds, _) {
            final isLiked = likedIds.contains(c.id);
            return GestureDetector(
              onTap: () => _toggleLike(c.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isLiked
                      ? Colors.red.withValues(alpha: 0.22)
                      : Colors.black.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isLiked
                        ? Colors.red.withValues(alpha: 0.6)
                        : Colors.white.withValues(alpha: 0.18),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? Colors.redAccent : Colors.white,
                  size: 28,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => _share(c),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              shape: BoxShape.circle,
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.18), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.share, color: Colors.white, size: 24),
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, color: Colors.white54, size: 48),
              const SizedBox(height: 16),
              const Text('Impossible de charger les citations',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(_error ?? '',
                  style: const TextStyle(color: Colors.white54, fontSize: 14),
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _load,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😔', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text('Aucune citation trouvée',
                style: GoogleFonts.playfairDisplay(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Essaie d\'autres filtres dans l\'onglet Filtres',
                style: TextStyle(color: Colors.white54)),
          ],
        ),
      ),
    );
  }
}