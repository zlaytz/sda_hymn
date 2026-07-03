import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../db_helper.dart';
import '../theme_controller.dart';
import 'detail_page.dart';

class HymnHomePage extends StatefulWidget {
  const HymnHomePage({super.key});

  @override
  State<HymnHomePage> createState() => _HymnHomePageState();
}

class _HymnHomePageState extends State<HymnHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> hymns = [];
  List<Map<String, dynamic>> favoriteHymns =
      []; // 🔥 Added Favorites data cache
  List<Map<String, dynamic>> searchResults = [];

  String currentTable = "english";
  final searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
    ); // 🚀 Upgraded length from 3 to 4
    _loadHymns();
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.index == 0) {
      currentTable = "english";
      _loadHymns();
    } else if (_tabController.index == 1) {
      currentTable = "tagalog";
      _loadHymns();
    } else if (_tabController.index == 2) {
      _loadFavorites(); // 🔥 Automatically query favorites when switching tabs
    }
  }

  Future<void> _loadHymns() async {
    final data = await DBHelper.getHymns(currentTable);
    setState(() => hymns = data);
  }

  // 🔥 Fetch favorites cross-table context data
  Future<void> _loadFavorites() async {
    final favData = await DBHelper.getFavorites();
    setState(() => favoriteHymns = favData);
  }

  void _doSearch(String text) async {
    if (text.trim().isEmpty) {
      setState(() => searchResults = []);
      return;
    }

    final eng = await DBHelper.searchHymns("english", text);
    final tag = await DBHelper.searchHymns("tagalog", text);

    setState(() {
      searchResults = [
        ...eng.map((h) => {...h, 'lang': 'english'}),
        ...tag.map((h) => {...h, 'lang': 'tagalog'}),
      ];
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colorScheme.primary.withOpacity(0.25),
                  theme.scaffoldBackgroundColor,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _header(colorScheme),
                _tabs(theme, colorScheme),
                const SizedBox(height: 8),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _list(),
                      _list(),
                      _favoritesView(), // 🔥 Added Favorites Screen View
                      _search(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // MODERN HEADER
  // =========================
  Widget _header(ColorScheme colorScheme) {
    final themeController = context.watch<ThemeController>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(
                themeController.isDark ? 0.05 : 0.6,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorScheme.primary.withOpacity(0.1)),
            ),
            child: Image.asset(
              "assets/logo.png",
              width: 44,
              height: 44,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "SDA Hymnal",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                Text(
                  "Songs of Worship",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(
                      context,
                    ).textTheme.bodySmall?.color?.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              context.read<ThemeController>().toggleTheme();
            },
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).cardColor,
              padding: const EdgeInsets.all(12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: Icon(
              themeController.isDark
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              color: colorScheme.primary,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // PILL TAB BAR
  // =========================
  Widget _tabs(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.02)),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        indicator: BoxDecoration(
          color: colorScheme.primary,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: colorScheme.primary.withOpacity(0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        labelColor: Colors.white,
        unselectedLabelColor: theme.textTheme.bodyMedium?.color?.withOpacity(
          0.5,
        ),
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          letterSpacing: 0.2,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        tabs: const [
          Tab(text: "English"),
          Tab(text: "Tagalog"),
          Tab(
            icon: Icon(Icons.favorite_rounded, size: 19),
          ), // 🔥 Favorite pill icon
          Tab(icon: Icon(Icons.search_rounded, size: 20)),
        ],
      ),
    );
  }

  // =========================
  // MODERN HYMN CARD
  // =========================
  Widget _hymnCard(Map<String, dynamic> hymn, {bool showLanguage = false}) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.dividerColor.withOpacity(0.03)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: Hero(
          tag:
              "hymn-number-${hymn['number']}-${hymn['lang']}", // Appended table lang for shared cross-navigation key safety
          child: CircleAvatar(
            radius: 24,
            backgroundColor: theme.colorScheme.primary.withOpacity(0.09),
            child: Text(
              "${hymn['number']}",
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
        ),
        title: Hero(
          tag: "hymn-title-${hymn['number']}-${hymn['lang']}",
          child: Material(
            color: Colors.transparent,
            child: Text(
              hymn['title'] ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: theme.textTheme.bodyLarge?.color,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if ((hymn['topical_index'] ?? "").toString().isNotEmpty)
                Text(
                  hymn['topical_index'].toString().toUpperCase(),
                  style: const TextStyle(
                    color: Colors.orange,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              if (showLanguage)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: hymn['lang'] == 'english'
                        ? Colors.blue.withOpacity(0.08)
                        : Colors.green.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    hymn['lang'] == 'english' ? "ENGLISH" : "TAGALOG",
                    style: TextStyle(
                      color: hymn['lang'] == 'english'
                          ? Colors.blue[600]
                          : Colors.green[600],
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
            ],
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: theme.textTheme.bodySmall?.color?.withOpacity(0.3),
        ),
        onTap: () async {
          // 🔥 Awaiting route closure handles sync modifications
          // if user flags a saved favorite off inside DetailPage screen context.
          await Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 350),
              pageBuilder: (_, animation, __) {
                return FadeTransition(
                  opacity: animation,
                  child: HymnDetailPage(hymn: hymn),
                );
              },
            ),
          );

          // Refresh list datasets once returning back to home layer
          _loadHymns();
          _loadFavorites();
        },
      ),
    );
  }

  Widget _list() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      itemCount: hymns.length,
      itemBuilder: (_, i) => _hymnCard(hymns[i]),
    );
  }

  // ===================================
  // 🔥 PREMIUM FAVORITES CONTAINER VIEW
  // ===================================
  Widget _favoritesView() {
    final theme = Theme.of(context);

    if (favoriteHymns.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: Colors.pink.withOpacity(0.06),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  size: 50,
                  color: Colors.pinkAccent,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "No Saved Favorites Yet",
                style: TextStyle(
                  color: theme.textTheme.titleMedium?.color,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Tap the heart icon when viewing a hymn to save it here.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      itemCount: favoriteHymns.length,
      itemBuilder: (_, i) {
        // Render favorites cards with language markers enabled since it blends tables
        return _hymnCard(favoriteHymns[i], showLanguage: true);
      },
    );
  }

  // =========================
  // MODERN SEARCH
  // =========================
  Widget _search() {
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: TextField(
            controller: searchCtrl,
            onChanged: _doSearch,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: "Search by title or category...",
              hintStyle: TextStyle(
                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.4),
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: theme.colorScheme.primary.withOpacity(0.6),
              ),
              filled: true,
              fillColor: theme.cardColor,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        if (searchCtrl.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${searchResults.length} hymn(s) found",
                style: TextStyle(
                  fontSize: 13,
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        Expanded(
          child: searchResults.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 64,
                          color: theme.textTheme.bodySmall?.color?.withOpacity(
                            0.15,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          searchCtrl.text.isEmpty
                              ? "Type to discover hymns"
                              : "No results match your search",
                          style: TextStyle(
                            color: theme.textTheme.bodySmall?.color
                                ?.withOpacity(0.4),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  itemCount: searchResults.length,
                  itemBuilder: (_, i) {
                    return _hymnCard(searchResults[i], showLanguage: true);
                  },
                ),
        ),
      ],
    );
  }
}
