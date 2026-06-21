import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'home_screen.dart';
import 'swipe_screen.dart';
import 'favoris_screen.dart';
import '../services/likes_service.dart';
import '../services/analytics_service.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // Filter state lives here so it persists across tab switches
  String _selectedAuteur = 'Tous';
  String _selectedOeuvre = 'Toutes';
  String _selectedTheme = 'Tous';
  String _selectedObjet = 'Tous';
  String _selectedMouvement = 'Tous';

  // Shared services
  final _likesService = LikesService();
  final _analyticsService = AnalyticsService();

  void _onTabTapped(int index) {
    HapticFeedback.lightImpact();
    setState(() => _currentIndex = index);
  }

  void _onFiltersChanged({
    required String auteur,
    required String oeuvre,
    required String theme,
    required String objet,
    required String mouvement,
  }) {
    setState(() {
      _selectedAuteur = auteur;
      _selectedOeuvre = oeuvre;
      _selectedTheme = theme;
      _selectedObjet = objet;
      _selectedMouvement = mouvement;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F1A) : const Color(0xFFF5F1E8),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Tab 0 — Filtres
          HomeScreen(
            selectedAuteur: _selectedAuteur,
            selectedOeuvre: _selectedOeuvre,
            selectedTheme: _selectedTheme,
            selectedObjet: _selectedObjet,
            selectedMouvement: _selectedMouvement,
            onFiltersChanged: _onFiltersChanged,
            onGoToSwipe: () => _onTabTapped(1),
          ),
          // Tab 1 — Swipe. No ValueKey: the screen refetches via didUpdateWidget
          // when any filter prop changes, preserving state and scroll position.
          SwipeScreen(
            auteur: _selectedAuteur,
            theme: _selectedTheme,
            oeuvre: _selectedOeuvre,
            objet: _selectedObjet,
            mouvement: _selectedMouvement,
            likesService: _likesService,
            analyticsService: _analyticsService,
          ),
          // Tab 2 — Favoris
          FavorisScreen(likesService: _likesService),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(isDark),
    );
  }

  Widget _buildBottomNav(bool isDark) {
    final bg = isDark ? const Color(0xFF0A0A14) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.08);
    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: borderColor, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              _navItem(0, Icons.tune_rounded, 'Filtres', isDark),
              _navItem(1, Icons.play_circle_fill_rounded, 'Swipe', isDark),
              _navItem(2, Icons.favorite_rounded, 'Favoris', isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label, bool isDark) {
    final isSelected = _currentIndex == index;
    const activeColor = Color(0xFF6C63FF);
    final inactiveColor =
        isDark ? const Color(0xFF555570) : const Color(0xFF999999);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTabTapped(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? activeColor.withValues(alpha: 0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? activeColor : inactiveColor,
                size: isSelected ? 26 : 24,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? activeColor : inactiveColor,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}