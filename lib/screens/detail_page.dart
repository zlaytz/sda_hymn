import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import '../db_helper.dart';
import 'sheet_viewer.dart';

class HymnDetailPage extends StatefulWidget {
  final Map<String, dynamic> hymn;

  const HymnDetailPage({super.key, required this.hymn});

  @override
  State<HymnDetailPage> createState() => _HymnDetailPageState();
}

class _HymnDetailPageState extends State<HymnDetailPage> {
  final AudioPlayer _player = AudioPlayer();

  bool isPlaying = false;
  bool isPaused = false;
  bool isFavorite = false; // 🔥 Track favorite state dynamically

  Map<String, dynamic>? currentHymn;
  Map<String, dynamic>? counterpartHymn;

  String currentLang = 'english';
  bool _loadingCounterpart = true;

  @override
  void initState() {
    super.initState();

    currentHymn = {...widget.hymn};
    currentLang = (widget.hymn['lang']?.toString() ?? 'english').toLowerCase();

    // 🔥 Read initial favorite state from DB query snapshot data
    // Handles integer '1' or boolean format variations safely
    isFavorite =
        widget.hymn['is_favorite'] == 1 || widget.hymn['is_favorite'] == true;

    _fetchCounterpart();

    _player.onPlayerComplete.listen((_) {
      setState(() {
        isPlaying = false;
        isPaused = false;
      });
    });
  }

  @override
  void dispose() {
    _player.stop();
    _player.dispose();
    super.dispose();
  }

  // =========================
  // 🎼 BUILD CONTENT
  // =========================
  List<Widget> _buildHymnContent(Map<String, dynamic> hymn) {
    final List<Widget> content = [];

    final chorusText = hymn['chorus']?.toString().trim();
    final hasChorus = chorusText != null && chorusText.isNotEmpty;

    final verses = <String>[];

    for (int i = 1; i <= 6; i++) {
      final text = hymn['stanza$i']?.toString().trim();
      if (text != null && text.isNotEmpty) {
        verses.add(text);
      }
    }

    int stanzaNumber = 1;

    for (final verse in verses) {
      content.add(_buildVerseCard(stanzaNumber, verse));
      stanzaNumber++;

      if (hasChorus) {
        content.add(_buildChorusCard(chorusText!));
      }
    }

    return content;
  }

  // =========================
  // 🔄 COUNTERPART
  // =========================
  Future<void> _fetchCounterpart() async {
    setState(() => _loadingCounterpart = true);

    final rawNumber = currentHymn?['number'];
    final int? number = rawNumber is int
        ? rawNumber
        : int.tryParse(rawNumber?.toString() ?? '');

    if (number == null) {
      setState(() {
        counterpartHymn = null;
        _loadingCounterpart = false;
      });
      return;
    }

    final other = await DBHelper.getCounterpartHymnByNumber(
      number,
      currentLang,
    );

    setState(() {
      counterpartHymn = other;
      _loadingCounterpart = false;
    });
  }

  Future<void> _openCounterpart() async {
    await _stopAudio();

    if (counterpartHymn == null) return;

    // Uses custom PageRouteBuilder for a premium cross-fade experience
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, animation, __) {
          return FadeTransition(
            opacity: animation,
            child: HymnDetailPage(hymn: counterpartHymn!),
          );
        },
      ),
    );
  }

  // =========================
  // ❤️ FAVORITE TOGGLE ACTION
  // =========================
  Future<void> _toggleFavorite() async {
    final rawNumber = currentHymn?['number'];
    final int? hymnNumber = rawNumber is int
        ? rawNumber
        : int.tryParse(rawNumber?.toString() ?? '');

    if (hymnNumber == null) return;

    final newFavoriteState = !isFavorite;

    try {
      // Update data locally within SQLite via helper implementation
      await DBHelper.toggleFavorite(currentLang, hymnNumber, newFavoriteState);

      setState(() {
        isFavorite = newFavoriteState;
      });

      // Subtle, premium responsive notification toast
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newFavoriteState ? "Added to Favorites" : "Removed from Favorites",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: newFavoriteState
              ? Colors.pinkAccent
              : Colors.grey[800],
        ),
      );
    } catch (e) {
      debugPrint("Error updating favorite: $e");
    }
  }

  // =========================
  // 🎧 AUDIO
  // =========================
  Future<void> _toggleAudio() async {
    try {
      final rawNumber = currentHymn?['number'];

      int? hymnNumber = rawNumber is int
          ? rawNumber
          : int.tryParse(rawNumber?.toString() ?? '');

      if (hymnNumber == null) return;

      if (currentLang == 'tagalog') hymnNumber--;

      final assetPath = "audio/s$hymnNumber.mp3";

      if (!isPlaying && !isPaused) {
        await _player.play(AssetSource(assetPath));
        setState(() {
          isPlaying = true;
          isPaused = false;
        });
      } else if (isPlaying) {
        await _player.pause();
        setState(() {
          isPlaying = false;
          isPaused = true;
        });
      } else {
        await _player.resume();
        setState(() {
          isPlaying = true;
          isPaused = false;
        });
      }
    } catch (e) {
      debugPrint("Audio error: $e");
    }
  }

  Future<void> _stopAudio() async {
    await _player.stop();
    setState(() {
      isPlaying = false;
      isPaused = false;
    });
  }

  Future<void> _openHymnSheetPage() async {
    await _stopAudio();

    final rawNumber = currentHymn?['number'];
    int? hymnNumber = rawNumber is int
        ? rawNumber
        : int.tryParse(rawNumber?.toString() ?? '');

    if (hymnNumber == null) return;

    if (currentLang == 'tagalog' && counterpartHymn != null) {
      final rawEngNumber = counterpartHymn!['number'];
      final int? engHymnNumber = rawEngNumber is int
          ? rawEngNumber
          : int.tryParse(rawEngNumber?.toString() ?? '');

      if (engHymnNumber != null) {
        hymnNumber = engHymnNumber;
      }
    }

    // Uses custom PageRouteBuilder instead of MaterialPageRoute
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, animation, __) {
          return FadeTransition(
            opacity: animation,
            child: SheetViewerPage(hymnNumber: hymnNumber.toString()),
          );
        },
      ),
    );
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    final hymn = currentHymn ?? widget.hymn;
    final stanzas = _buildHymnContent(hymn);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      // =========================
      // MODERN SPEED DIAL FAB
      // =========================
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: SpeedDial(
        icon: isPlaying ? Icons.music_note : Icons.menu_rounded,
        activeIcon: Icons.close_rounded,
        spacing: 14,
        spaceBetweenChildren: 12,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        activeBackgroundColor: Colors.grey[900],
        activeForegroundColor: Colors.white,
        elevation: 6.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        animationCurve: Curves.easeInOutCubic,
        children: [
          // 1. Play / Pause Action
          SpeedDialChild(
            child: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 26,
            ),
            backgroundColor: const Color(0xFF2E5EAA),
            foregroundColor: Colors.white,
            label: isPlaying ? 'Pause Audio' : 'Play Audio',
            labelStyle: const TextStyle(
              fontSize: 13.0,
              fontWeight: FontWeight.w600,
            ),
            labelBackgroundColor: Theme.of(context).cardColor,
            labelShadow: const [],
            onTap: _toggleAudio,
          ),

          // 2. Stop Action
          SpeedDialChild(
            child: const Icon(Icons.stop_rounded, size: 26),
            backgroundColor: Colors.redAccent.withOpacity(0.9),
            foregroundColor: Colors.white,
            label: 'Stop Audio',
            labelStyle: const TextStyle(
              fontSize: 13.0,
              fontWeight: FontWeight.w600,
            ),
            labelBackgroundColor: Theme.of(context).cardColor,
            labelShadow: const [],
            onTap: _stopAudio,
          ),

          // 🔥 3. NEW: Modern Favorites Toggle Button Action
          SpeedDialChild(
            child: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite
                  ? Colors.pinkAccent
                  : Theme.of(context).textTheme.bodyLarge?.color,
              size: 22,
            ),
            backgroundColor: Theme.of(context).cardColor,
            label: isFavorite ? 'Unfavorite' : 'Add Favorite',
            labelStyle: const TextStyle(
              fontSize: 13.0,
              fontWeight: FontWeight.w600,
            ),
            labelBackgroundColor: Theme.of(context).cardColor,
            labelShadow: const [],
            onTap: _toggleFavorite,
          ),

          // 4. Music Sheet Action
          SpeedDialChild(
            child: const Icon(Icons.library_music_rounded, size: 22),
            backgroundColor: Theme.of(context).cardColor,
            foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
            label: 'Sheet Music',
            labelStyle: const TextStyle(
              fontSize: 13.0,
              fontWeight: FontWeight.w600,
            ),
            labelBackgroundColor: Theme.of(context).cardColor,
            labelShadow: const [],
            onTap: _openHymnSheetPage,
          ),

          // 5. Language Switch Action
          if (!_loadingCounterpart && counterpartHymn != null)
            SpeedDialChild(
              child: const Icon(Icons.translate_rounded, size: 22),
              backgroundColor: Theme.of(context).cardColor,
              foregroundColor: Colors.blueAccent,
              label: currentLang == 'english'
                  ? 'Switch to Tagalog'
                  : 'Switch to English',
              labelStyle: const TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.w600,
              ),
              labelBackgroundColor: Theme.of(context).cardColor,
              labelShadow: const [],
              onTap: _openCounterpart,
            ),
        ],
      ),

      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // =========================
          // PREMIUM GRADIENT COLLAPSING BAR
          // =========================
          SliverAppBar(
            elevation: 0,
            backgroundColor: primaryColor,
            pinned: true,
            expandedHeight: 210.0,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.2),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            centerTitle: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(
                bottom: 16,
                left: 60,
                right: 60,
              ),
              centerTitle: true,
              title: Text(
                "Hymn ${hymn['number'] ?? ''}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      primaryColor,
                      Theme.of(context).scaffoldBackgroundColor,
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 85, left: 24, right: 24),
                  child: Column(
                    children: [
                      Text(
                        hymn['title']?.toString() ?? '',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (hymn['topical_index'] != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                          child: Text(
                            hymn['topical_index'].toString().toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // =========================
          // LYRICS (SLIVER LIST)
          // =========================
          SliverPadding(
            padding: const EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: 110,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => stanzas[index],
                childCount: stanzas.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // MODERN VERSE CARD
  // =========================
  Widget _buildVerseCard(int number, String text) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.03),
        ),
      ),
      child: Column(
        children: [
          Text(
            "VERSE $number",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: Theme.of(
                context,
              ).textTheme.bodySmall?.color?.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              height: 1.8,
              letterSpacing: 0.1,
              fontWeight: FontWeight.w500,
              color: Theme.of(
                context,
              ).textTheme.bodyLarge?.color?.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // MODERN CHORUS CARD
  // =========================
  Widget _buildChorusCard(String text) {
    final accentColor = Theme.of(context).colorScheme.secondary;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accentColor.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Text(
            "CHORUS",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              height: 1.8,
              letterSpacing: 0.1,
              fontWeight: FontWeight.w600,
              color: Theme.of(
                context,
              ).textTheme.bodyLarge?.color?.withOpacity(0.95),
            ),
          ),
        ],
      ),
    );
  }
}
