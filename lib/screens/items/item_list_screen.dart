import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/borrowbox_service.dart';
import '../../ui/borrowbox_ui.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

class ItemListScreen extends StatefulWidget {
  // Creates a listing browser with optional search, category, and owner filters.
  const ItemListScreen(
      {super.key,
      this.search = '',
      this.category,
      this.ownListings = false,
      this.onClearCategory});
  final String search;
  final String? category;
  final bool ownListings;
  final VoidCallback? onClearCategory;

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  String _condition = 'Any condition';
  String _availability = 'Any availability';
  String _place = 'All places';
  String _categoryFilter = 'All categories';
  String _listingStatus = 'All listings';
  String _sortBy = 'Recently added';
  bool _savedOnly = false;
  bool _usedDefaultPlace = false;
  late final TextEditingController _searchController =
      TextEditingController(text: widget.search);
  late String _search = widget.search;

  @override
  // Releases the listing search controller when the screen closes.
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  // Builds search, filter controls, and the matching item list.
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.ownListings) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _search = value),
              onSubmitted: (value) => FavoritesStore.addSearch(value),
              decoration: InputDecoration(
                hintText: 'Search items',
                prefixIcon: const Icon(Icons.search_rounded,
                    color: BorrowBoxUi.primary),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
            ),
          ),
          ValueListenableBuilder<List<String>>(
            valueListenable: FavoritesStore.recentSearches,
            builder: (_, searches, __) {
              if (searches.isEmpty) {
                return const SizedBox.shrink();
              }
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
                child: Row(
                  children: searches
                      .map((q) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ActionChip(
                              avatar: const Icon(Icons.history_rounded,
                                  size: 15, color: BorrowBoxUi.primary),
                              label: Text(q,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                              onPressed: () {
                                _searchController.text = q;
                                setState(() => _search = q);
                              },
                            ),
                          ))
                      .toList(),
                ),
              );
            },
          ),
        ],
        if (!widget.ownListings && widget.category != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Builder(builder: (context) {
                final style = BorrowBoxUi.categoryStyle(widget.category!);
                return ScaleTap(
                  onTap: widget.onClearCategory,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: style.bg,
                      borderRadius: BorderRadius.circular(99),
                      border:
                          Border.all(color: style.fg.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(style.icon, size: 16, color: style.fg),
                        const SizedBox(width: 6),
                        Text(widget.category!,
                            style: TextStyle(
                                color: style.fg,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(width: 6),
                        Icon(Icons.close_rounded, size: 16, color: style.fg),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('items').snapshots(),
            builder: (context, placesSnapshot) {
              final places = placesSnapshot.data?.docs
                  .map((d) => (d.data()['community'] ?? '').toString().trim())
                  .where((p) => p.isNotEmpty)
                  .toSet()
                  .toList()
                ?..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
              if (!widget.ownListings && !_usedDefaultPlace && places != null) {
                _usedDefaultPlace = true;
                _loadDefaultPlace(places);
              }
              final safePlace =
                  places?.contains(_place) == true ? _place : 'All places';
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    if (!widget.ownListings) ...[
                      FilterMenuChip(
                        value: _condition,
                        label: 'Condition',
                        icon: Icons.auto_awesome_outlined,
                        accentColor: BorrowBoxUi.primary,
                        options: const [
                          'Any condition',
                          'New',
                          'Like New',
                          'Good',
                          'Fair',
                        ],
                        onChanged: (v) => setState(() => _condition = v),
                      ),
                      const SizedBox(width: 8),
                    ],
                    FilterMenuChip(
                      value: safePlace,
                      label: 'Place',
                      icon: Icons.location_on_outlined,
                      accentColor: BorrowBoxUi.secondary,
                      options: ['All places', ...(places ?? const <String>[])],
                      onChanged: (v) => setState(() => _place = v),
                    ),
                    const SizedBox(width: 8),
                    if (widget.ownListings) ...[
                      FilterMenuChip(
                        value: _categoryFilter,
                        label: 'Category',
                        icon: Icons.category_outlined,
                        accentColor: BorrowBoxUi.tertiary,
                        options: ['All categories', ..._categories],
                        onChanged: (v) => setState(() => _categoryFilter = v),
                      ),
                      const SizedBox(width: 8),
                      FilterMenuChip(
                        value: _listingStatus,
                        label: 'Status',
                        icon: Icons.toggle_on_outlined,
                        accentColor: BorrowBoxUi.sky,
                        options: const [
                          'All listings',
                          'Available',
                          'Unavailable'
                        ],
                        onChanged: (v) => setState(() => _listingStatus = v),
                      ),
                      const SizedBox(width: 8),
                    ] else ...[
                      FilterMenuChip(
                        value: _availability,
                        label: 'Availability',
                        icon: Icons.event_available_outlined,
                        accentColor: BorrowBoxUi.sky,
                        options: const ['Any availability', 'Available'],
                        onChanged: (v) => setState(() => _availability = v),
                      ),
                      const SizedBox(width: 8),
                      ScaleTap(
                        onTap: () => setState(() => _savedOnly = !_savedOnly),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 8),
                          decoration: BoxDecoration(
                            color: _savedOnly
                                ? BorrowBoxUi.rose.withValues(alpha: 0.14)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _savedOnly
                                  ? BorrowBoxUi.rose.withValues(alpha: 0.5)
                                  : BorrowBoxUi.line,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _savedOnly
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 15,
                                color: _savedOnly
                                    ? BorrowBoxUi.rose
                                    : BorrowBoxUi.muted,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Saved',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: _savedOnly
                                      ? BorrowBoxUi.rose
                                      : BorrowBoxUi.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    FilterMenuChip(
                      value: _sortBy,
                      label: 'Sort',
                      icon: Icons.sort_rounded,
                      accentColor: BorrowBoxUi.amber,
                      options: const ['Recently added', 'Name A–Z'],
                      onChanged: (v) => setState(() => _sortBy = v),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: BorrowBoxService.instance.watchItems(
              category: widget.category,
              ownerId:
                  widget.ownListings ? BorrowBoxService.instance.uid : null,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: SoftPanel(
                      color: const Color(0xFFFFECEA),
                      borderColor: const Color(0xFFFFC8C2),
                      child: Text(
                        'Could not load listings. Check Firestore rules and connection.\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFB3322A)),
                      ),
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: ShimmerItemList(count: 4),
                );
              }
              final query = _search.trim().toLowerCase();
              final docs = snapshot.data!.docs.where((doc) {
                final data = doc.data();
                final isOtherOwner =
                    data['ownerId'] != BorrowBoxService.instance.uid;
                final conditionMatches = _condition == 'Any condition' ||
                    data['condition'] == _condition;
                final community = (data['community'] ?? '').toString().trim();
                final placeMatches =
                    _place == 'All places' || community == _place;
                final availabilityMatches =
                    _availability == 'Any availability' ||
                        data['available'] == true;
                final categoryMatches = _categoryFilter == 'All categories' ||
                    data['category'] == _categoryFilter;
                final statusMatches = _listingStatus == 'All listings' ||
                    (_listingStatus == 'Available' &&
                        data['available'] == true) ||
                    (_listingStatus == 'Unavailable' &&
                        data['available'] != true);
                final queryMatches = query.isEmpty ||
                    (data['nameLower'] ?? '').toString().contains(query);
                final savedMatches =
                    !_savedOnly || FavoritesStore.isFavorite(doc.id);
                return (widget.ownListings ||
                        (isOtherOwner && data['available'] == true)) &&
                    conditionMatches &&
                    placeMatches &&
                    availabilityMatches &&
                    categoryMatches &&
                    statusMatches &&
                    savedMatches &&
                    queryMatches;
              }).toList();
              if (_sortBy == 'Name A–Z') {
                docs.sort((a, b) => (a.data()['name'] ?? '')
                    .toString()
                    .toLowerCase()
                    .compareTo(
                        (b.data()['name'] ?? '').toString().toLowerCase()));
              } else {
                docs.sort((a, b) => ((b.data()['createdAt'] as Timestamp?)
                            ?.millisecondsSinceEpoch ??
                        0)
                    .compareTo((a.data()['createdAt'] as Timestamp?)
                            ?.millisecondsSinceEpoch ??
                        0));
              }
              if (docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: SoftPanel(
                      color: const Color(0xFFEAF7F1),
                      borderColor: const Color(0xFFC5E8D8),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                              widget.ownListings
                                  ? Icons.add_box_outlined
                                  : Icons.search_off_rounded,
                              size: 30,
                              color: BorrowBoxUi.primary),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          widget.ownListings
                              ? 'No listings yet. Tap + to share an item.'
                              : 'No matching items found.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: BorrowBoxUi.ink),
                        ),
                      ]),
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                itemCount: docs.length,
                itemBuilder: (context, index) => FadeSlideIn(
                  delay: (index.clamp(0, 6)) * 45,
                  child: _itemCard(context, docs[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  static const _categories = [
    'Books and Stationery',
    'Sports Equipment',
    'Electronics',
    'Kitchen Equipment',
    'Tools and Accessories',
    'Travel Accessories',
    'Other'
  ];

  // Loads the signed-in user's community as the initial location filter.
  Future<void> _loadDefaultPlace(List<String> places) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return;
      }
      final profile = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final community = (profile.data()?['community'] ?? '').toString().trim();
      if (mounted &&
          places.any((p) => p.toLowerCase() == community.toLowerCase())) {
        final matched = places
            .firstWhere((p) => p.toLowerCase() == community.toLowerCase());
        setState(() => _place = matched);
      }
    } catch (_) {
      // Keep the unfiltered place choice when profile defaults are unavailable.
    }
  }

  // Builds one listing card with navigation and owner actions.
  Widget _itemCard(
      BuildContext context, QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final category = (data['category'] ?? 'Other').toString();
    final image = (data['imageUrl'] ?? '').toString();
    final place = (data['community'] ?? '').toString();
    final available = data['available'] == true;
    final style = BorrowBoxUi.categoryStyle(category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ScaleTap(
        scaleDown: 0.98,
        onTap: () => Navigator.push(
            context,
            borrowBoxRoute(ItemDetailScreen(
                itemId: doc.id, item: data, ownerMode: widget.ownListings))),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
              color: BorrowBoxUi.cardColor(context),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: BorrowBoxUi.line),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x0A0D493E),
                    blurRadius: 12,
                    offset: Offset(0, 4))
              ]),
          child: Row(children: [
            Hero(
                tag:
                    'home-item-${data['name'] ?? 'item'}-${data['ownerId'] ?? ''}',
                child: Container(
                  width: 76,
                  height: 76,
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
                                      color:
                                          style.fg.withValues(alpha: 0.12)))),
                          Icon(style.icon, size: 34, color: style.fg),
                        ]),
                )),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(data['name'] ?? 'Item',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 15.5, fontWeight: FontWeight.w800)),
                      ),
                      if (widget.ownListings) ...[
                        const SizedBox(width: 6),
                        StatusPill(
                            label: available ? 'Available' : 'Unavailable'),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: style.fg)),
                  const SizedBox(height: 7),
                  Wrap(spacing: 6, runSpacing: 4, children: [
                    _pill((data['condition'] ?? 'Good').toString(),
                        const Color(0xFFEAF6F0), BorrowBoxUi.primary),
                    if (place.isNotEmpty)
                      _pill(place, const Color(0xFFFFEFE6),
                          const Color(0xFFD15334)),
                  ]),
                ])),
            if (widget.ownListings)
              PopupMenuButton<String>(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                onSelected: (choice) async {
                  if (choice == 'edit') {
                    await Navigator.push(
                        context,
                        borrowBoxRoute(
                            ItemFormScreen(itemId: doc.id, initial: data)));
                  } else {
                    final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                              title: const Text('Delete listing?'),
                              content: const Text('This cannot be undone.'),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, false),
                                    child: const Text('Cancel')),
                                FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFFD6453D),
                                    ),
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, true),
                                    child: const Text('Delete'))
                              ],
                            ));
                    if (confirmed == true) {
                      await BorrowBoxService.instance.deleteItem(doc.id);
                    }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: 'edit',
                      child: Row(children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ])),
                  PopupMenuItem(
                      value: 'delete',
                      child: Row(children: [
                        Icon(Icons.delete_outline,
                            size: 18, color: Color(0xFFD6453D)),
                        SizedBox(width: 8),
                        Text('Delete',
                            style: TextStyle(color: Color(0xFFD6453D))),
                      ])),
                ],
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueListenableBuilder<Set<String>>(
                    valueListenable: FavoritesStore.ids,
                    builder: (_, favs, __) {
                      final isFav = favs.contains(doc.id);
                      return IconButton(
                        tooltip: isFav ? 'Remove from saved' : 'Save item',
                        onPressed: () => FavoritesStore.toggle(doc.id),
                        icon: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 20,
                          color: isFav ? BorrowBoxUi.rose : BorrowBoxUi.muted,
                        ),
                      );
                    },
                  ),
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
                ],
              ),
          ]),
        ),
      ),
    );
  }

  // Builds a small colored detail label on a listing card.
  Widget _pill(String text, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
        child: Text(text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)),
      );
}
