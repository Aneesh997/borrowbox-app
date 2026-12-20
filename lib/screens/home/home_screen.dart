import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/borrowbox_service.dart';
import '../../theme_mode_controller.dart';
import '../../ui/borrowbox_ui.dart';
import '../items/item_form_screen.dart';
import '../items/item_list_screen.dart';
import '../profile/profile_screen.dart';
import '../requests/borrowings_screen.dart';

class HomeScreen extends StatefulWidget {
  // Creates the main screen with tabs for BorrowBox features.
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  String? _category;
  final _search = TextEditingController();
  final _categories = const [
    'Books and Stationery',
    'Sports Equipment',
    'Electronics',
    'Kitchen Equipment',
    'Tools and Accessories',
    'Travel Accessories',
    'Other',
  ];

  @override
  // Releases the home search controller when the screen closes.
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  // Builds the app bar, active page, theme control, and bottom navigation.
  Widget build(BuildContext context) {
    final themeController = ThemeModeScope.of(context);
    final screens = [
      _homeBody(context),
      ItemListScreen(
          search: _search.text,
          category: _category,
          onClearCategory: () => setState(() => _category = null)),
      const BorrowingsScreen(),
      const ItemListScreen(ownListings: true),
      const ProfileScreen(),
    ];
    return ColorfulBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
            titleSpacing: 18,
            title: const AppLogo(size: 36, showName: true),
            actions: [
              IconButton(
                tooltip: _themeTooltip(themeController.mode),
                onPressed: themeController.cycleMode,
                icon: Icon(_themeIcon(themeController.mode)),
              ),
              if (_index == 3)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: IconButton.filledTonal(
                    tooltip: 'Add a listing',
                    style: IconButton.styleFrom(
                      backgroundColor: BorrowBoxUi.mint,
                      foregroundColor: BorrowBoxUi.primary,
                    ),
                    onPressed: () => _openForm(context),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: IconButton(
                  tooltip: 'Sign out',
                  onPressed: () => AuthService.instance.signOut(),
                  icon: const Icon(Icons.logout_rounded),
                ),
              ),
            ]),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          reverseDuration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                      begin: const Offset(0.02, 0.015), end: Offset.zero)
                  .animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(key: ValueKey(_index), child: screens[_index]),
        ),
        floatingActionButton: _index == 3
            ? FloatingActionButton.extended(
                onPressed: () => _openForm(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('List an item',
                    style: TextStyle(fontWeight: FontWeight.w800)))
            : null,
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: BorrowBoxUi.line),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x12143C31),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: (i) {
                    if (i != _index) {
                      setState(() => _index = i);
                    }
                  },
                  destinations: [
                    NavigationDestination(
                        icon: _NavIcon(
                            icon: Icons.home_outlined, selected: _index == 0),
                        selectedIcon: const _NavIcon(
                            icon: Icons.home_rounded, selected: true),
                        label: 'Home'),
                    NavigationDestination(
                        icon: _NavIcon(
                            icon: Icons.explore_outlined,
                            selected: _index == 1),
                        selectedIcon: const _NavIcon(
                            icon: Icons.explore_rounded, selected: true),
                        label: 'Explore'),
                    NavigationDestination(
                        icon: _NavIcon(
                            icon: Icons.inventory_2_outlined,
                            selected: _index == 2),
                        selectedIcon: const _NavIcon(
                            icon: Icons.inventory_2_rounded, selected: true),
                        label: 'Borrowings'),
                    NavigationDestination(
                        icon: _NavIcon(
                            icon: Icons.list_alt_outlined,
                            selected: _index == 3),
                        selectedIcon: const _NavIcon(
                            icon: Icons.list_alt_rounded, selected: true),
                        label: 'Listings'),
                    NavigationDestination(
                        icon: _NavIcon(
                            icon: Icons.person_outline_rounded,
                            selected: _index == 4),
                        selectedIcon: const _NavIcon(
                            icon: Icons.person_rounded, selected: true),
                        label: 'Profile'),
                  ]),
            ),
          ),
        ),
      ),
    );
  }

  // Chooses the icon that represents the current appearance mode.
  IconData _themeIcon(ThemeMode mode) => switch (mode) {
        ThemeMode.system => Icons.brightness_auto_rounded,
        ThemeMode.light => Icons.light_mode_rounded,
        ThemeMode.dark => Icons.dark_mode_rounded,
      };

  // Explains the active mode and the mode selected by the next tap.
  String _themeTooltip(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'Theme: System default. Switch to light mode',
        ThemeMode.light => 'Theme: Light mode. Switch to dark mode',
        ThemeMode.dark => 'Theme: Dark mode. Switch to system default',
      };

  // Builds home content, categories, search, and recently added items.
  Widget _homeBody(BuildContext context) {
    final name =
        AuthService.instance.currentUser?.displayName?.split(' ').first ??
            'neighbor';
    return ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        children: [
          FadeSlideIn(
            child: _WelcomeHero(
                name: name, onShare: () => setState(() => _index = 3)),
          ),
          const SizedBox(height: 18),
          FadeSlideIn(
            delay: 40,
            child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                onTap: () => setState(() => _index = 1),
                decoration: InputDecoration(
                    hintText: 'Search items in your community',
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: BorrowBoxUi.primary),
                    suffixIcon: IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear_rounded)))),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text('Browse categories',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
              TextButton(
                onPressed: () => setState(() => _index = 1),
                child: const Text('See all',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 520 ? 4 : 3;
              const spacing = 10.0;
              final cardWidth =
                  (constraints.maxWidth - (spacing * (columns - 1))) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: _categories
                    .map((category) => SizedBox(
                          width: cardWidth,
                          child: _CategoryCard(
                            name: category,
                            onTap: () {
                              setState(() {
                                _category = category;
                                _index = 1;
                              });
                            },
                          ),
                        ))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: Text('Recently added',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEAE3),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text('Nearby',
                    style: TextStyle(
                        color: BorrowBoxUi.secondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: BorrowBoxService.instance.watchItems(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _ErrorCard(
                      message: 'Could not load items: ${snapshot.error}');
                }
                if (!snapshot.hasData) {
                  return const ShimmerItemList(count: 3);
                }
                final docs = snapshot.data!.docs
                    .where((d) =>
                        d.data()['ownerId'] != BorrowBoxService.instance.uid &&
                        d.data()['available'] == true)
                    .toList()
                  ..sort((a, b) => ((b.data()['createdAt'] as Timestamp?)
                              ?.millisecondsSinceEpoch ??
                          0)
                      .compareTo((a.data()['createdAt'] as Timestamp?)
                              ?.millisecondsSinceEpoch ??
                          0));
                if (docs.isEmpty) {
                  return const _EmptyCard(
                      message:
                          'No items listed yet. Be the first to share something with your community.');
                }
                return Column(children: [
                  for (var i = 0; i < docs.take(5).length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FadeSlideIn(
                        delay: i * 60,
                        child: _HomeItemCard(
                            data: docs[i].data(),
                            onTap: () => setState(() => _index = 1)),
                      ),
                    ),
                ]);
              }),
          const SizedBox(height: 10),
          OutlinedButton.icon(
              onPressed: () => setState(() => _index = 3),
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: const Text('Share an item')),
        ]);
  }

  // Opens the listing form and refreshes the page when it closes.
  Future<void> _openForm(BuildContext context) async {
    await Navigator.push(context, borrowBoxRoute(const ItemFormScreen()));
    setState(() {});
  }
}

class _CategoryCard extends StatelessWidget {
  // Creates a tappable card for one item category.
  const _CategoryCard({required this.name, required this.onTap});
  final String name;
  final VoidCallback onTap;

  @override
  // Builds the category icon and label with a tap animation.
  Widget build(BuildContext context) {
    final style = BorrowBoxUi.categoryStyle(name);
    final shortName = name.split(' ').first;
    return ScaleTap(
      onTap: onTap,
      scaleDown: 0.94,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
        decoration: BoxDecoration(
          color: BorrowBoxUi.cardColor(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: style.bg, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: style.fg.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: style.bg,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(style.icon, color: style.fg, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              shortName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  // Creates an icon that grows slightly when its tab is selected.
  const _NavIcon({required this.icon, required this.selected});
  final IconData icon;
  final bool selected;
  @override
  // Builds the selected or unselected navigation icon.
  Widget build(BuildContext context) => AnimatedScale(
      scale: selected ? 1.14 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: Icon(icon));
}

class _WelcomeHero extends StatelessWidget {
  // Creates the colorful welcome banner and its listing action.
  const _WelcomeHero({required this.name, required this.onShare});
  final String name;
  final VoidCallback onShare;

  @override
  // Builds the welcome banner with greeting text and decorative shapes.
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 198),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            gradient: BorrowBoxUi.heroGradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x2E087F69),
                  blurRadius: 24,
                  offset: Offset(0, 10))
            ]),
        child: Stack(children: [
          Positioned(
              right: -24,
              top: -36,
              child:
                  _Orb(size: 155, color: Colors.white.withValues(alpha: 0.09))),
          Positioned(
              right: 68,
              bottom: -70,
              child:
                  _Orb(size: 145, color: Colors.white.withValues(alpha: 0.08))),
          const Positioned(right: 6, top: 14, child: _HeroArtwork()),
          Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 134, 20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text('YOUR COMMUNITY, SHARED',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              letterSpacing: 1.0,
                              fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 12),
                    Text('Hello, $name 👋',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    const Text('Good things are better shared.',
                        style: TextStyle(
                            color: Color(0xFFE5FDF4),
                            fontSize: 13.5,
                            height: 1.35)),
                    const SizedBox(height: 18),
                    ScaleTap(
                      onTap: onShare,
                      scaleDown: 0.95,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(99),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_rounded,
                                size: 18, color: BorrowBoxUi.primary),
                            SizedBox(width: 5),
                            Text('Share an item',
                                style: TextStyle(
                                    color: BorrowBoxUi.primary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                  ])),
        ]),
      );
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color));
}

class _HeroArtwork extends StatefulWidget {
  const _HeroArtwork();
  @override
  State<_HeroArtwork> createState() => _HeroArtworkState();
}

class _HeroArtworkState extends State<_HeroArtwork>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2100))
    ..repeat(reverse: true);
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.translate(
          offset: Offset(0, -5 * _controller.value), child: child),
      child: SizedBox(
          width: 136,
          height: 168,
          child: Stack(alignment: Alignment.center, children: [
            Positioned(
                top: 10,
                right: 8,
                child: _bubble(Icons.menu_book_rounded, const Color(0xFFEDE9FE),
                    const Color(0xFF5B46E5), -.16)),
            Positioned(
                top: 54,
                right: 0,
                child: _bubble(Icons.sports_basketball_rounded,
                    const Color(0xFFFFEAE3), const Color(0xFFE25331), .18)),
            Positioned(
                bottom: 10,
                right: 22,
                child: _bubble(Icons.handyman_rounded, const Color(0xFFFEF3C7),
                    const Color(0xFFD97706), -.12)),
            Container(
                width: 74,
                height: 68,
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD89B), Color(0xFFFFB86C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x38193B31),
                          blurRadius: 16,
                          offset: Offset(0, 8))
                    ]),
                child: const Icon(Icons.inventory_2_rounded,
                    size: 40, color: Color(0xFF8C4A19))),
            Positioned(
                left: 0,
                bottom: 20,
                child: _bubble(Icons.favorite_rounded, const Color(0xFFFCE7F3),
                    const Color(0xFFDB2777), .1)),
          ])));

  Widget _bubble(IconData icon, Color bg, Color fg, double angle) =>
      Transform.rotate(
          angle: angle,
          child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x1E000000),
                        blurRadius: 10,
                        offset: Offset(0, 4))
                  ]),
              child: Icon(icon, color: fg, size: 20)));
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => SoftPanel(
      color: BorrowBoxUi.isDark(context)
          ? BorrowBoxUi.darkCard
          : const Color(0xFFEAF7F1),
      borderColor: BorrowBoxUi.isDark(context)
          ? BorrowBoxUi.darkLine
          : const Color(0xFFC5E8D8),
      child: Row(children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: BorrowBoxUi.cardColor(context),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.volunteer_activism_rounded,
              size: 26, color: BorrowBoxUi.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
            child: Text(message,
                style: TextStyle(
                    height: 1.4,
                    color: Theme.of(context).colorScheme.onSurface)))
      ]));
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => SoftPanel(
        color: const Color(0xFFFFECEA),
        borderColor: const Color(0xFFFFC8C2),
        child: Text(message, style: const TextStyle(color: Color(0xFFB3322A))),
      );
}

class _HomeItemCard extends StatelessWidget {
  // Creates a compact card displaying an item on the home page.
  const _HomeItemCard({required this.data, required this.onTap});
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  @override
  // Builds the item's image, name, category, and location labels.
  Widget build(BuildContext context) {
    final category = (data['category'] ?? 'Other').toString();
    final place = (data['community'] ?? '').toString();
    final image = (data['imageUrl'] ?? '').toString();
    final style = BorrowBoxUi.categoryStyle(category);
    return ScaleTap(
      onTap: onTap,
      scaleDown: 0.98,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
            color: BorrowBoxUi.cardColor(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: BorrowBoxUi.line),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x0A0D493E),
                  blurRadius: 14,
                  offset: Offset(0, 5))
            ]),
        child: Row(children: [
          Hero(
            tag: 'home-item-${data['name'] ?? 'item'}-${data['ownerId'] ?? ''}',
            child: Container(
              width: 78,
              height: 78,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                  color: style.bg, borderRadius: BorderRadius.circular(18)),
              child: image.isNotEmpty
                  ? Image.network(image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Icon(style.icon, size: 34, color: style.fg))
                  : Stack(alignment: Alignment.center, children: [
                      Positioned(
                          right: -12,
                          top: -12,
                          child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: style.fg.withValues(alpha: 0.12)))),
                      Icon(style.icon, size: 34, color: style.fg),
                    ]),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(data['name'] ?? 'Item',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: style.fg)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  _itemPill((data['condition'] ?? 'Good').toString(),
                      const Color(0xFFEAF6F0), BorrowBoxUi.primary),
                  if (place.isNotEmpty)
                    _itemPill(place, const Color(0xFFFFEFE6),
                        const Color(0xFFD15334)),
                ]),
              ])),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: BorrowBoxUi.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.chevron_right_rounded,
                size: 20, color: BorrowBoxUi.muted),
          ),
        ]),
      ),
    );
  }

  // Builds a small colored label for an item's condition or location.
  Widget _itemPill(String label, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)),
      );
}
