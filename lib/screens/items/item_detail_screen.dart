import 'package:flutter/material.dart';
import '../../ui/borrowbox_ui.dart';
import '../requests/borrow_request_screen.dart';
import 'item_form_screen.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen(
      {super.key,
      required this.itemId,
      required this.item,
      this.ownerMode = false});
  final String itemId;
  final Map<String, dynamic> item;
  final bool ownerMode;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  int _photoIndex = 0;

  // Collects the item's image URLs for the gallery.
  List<String> get _images {
    final rawList = widget.item['imageUrls'];
    if (rawList is List) {
      final urls = rawList
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (urls.isNotEmpty) {
        return urls;
      }
    }
    final single = (widget.item['imageUrl'] ?? '').toString().trim();
    return single.isNotEmpty ? [single] : const [];
  }

  // Opens the item photos in a full-screen, swipeable viewer.
  void _openFullScreenViewer(BuildContext context, int initialIndex) {
    final images = _images;
    if (images.isEmpty) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenImageViewer(
          images: images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  // Builds the item details, owner actions, and borrow request entry point.
  Widget build(BuildContext context) {
    final item = widget.item;
    final available = item['available'] == true;
    final images = _images;
    final category = (item['category'] ?? 'Other').toString();
    final style = BorrowBoxUi.categoryStyle(category);

    return ColorfulBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Item details'), actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: FavoritesStore.ids,
            builder: (_, favs, __) {
              final isFav = favs.contains(widget.itemId);
              return IconButton(
                tooltip: isFav ? 'Remove from saved' : 'Save item',
                onPressed: () => FavoritesStore.toggle(widget.itemId),
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? BorrowBoxUi.rose : null,
                ),
              );
            },
          ),
          if (widget.ownerMode)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: IconButton.filledTonal(
                  tooltip: 'Edit listing',
                  style: IconButton.styleFrom(
                    backgroundColor: BorrowBoxUi.mint,
                    foregroundColor: BorrowBoxUi.primary,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.push(
                      context,
                      borrowBoxRoute(ItemFormScreen(
                          itemId: widget.itemId, initial: item)))),
            ),
        ]),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
          children: [
            FadeSlideIn(
                child: Hero(
              tag:
                  'home-item-${item['name'] ?? 'item'}-${item['ownerId'] ?? ''}',
              child: Container(
                height: 240,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      style.bg,
                      style.bg.withValues(alpha: 0.45),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: style.fg.withValues(alpha: 0.16)),
                ),
                child: images.isNotEmpty
                    ? Stack(
                        children: [
                          PageView.builder(
                            itemCount: images.length,
                            onPageChanged: (i) =>
                                setState(() => _photoIndex = i),
                            itemBuilder: (_, i) => GestureDetector(
                              onTap: () => _openFullScreenViewer(context, i),
                              child: Image.network(images[i],
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(style.icon,
                                      size: 88, color: style.fg)),
                            ),
                          ),
                          Positioned(
                            right: 12,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.zoom_in_rounded,
                                      size: 15, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text('Tap to zoom',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                          ),
                          if (images.length > 1)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 14,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  images.length,
                                  (i) => AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 3),
                                    width: _photoIndex == i ? 18 : 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: _photoIndex == i
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      )
                    : Stack(alignment: Alignment.center, children: [
                        Positioned(
                            right: -35,
                            top: -28,
                            child: _orb(148, style.fg.withValues(alpha: 0.14))),
                        Positioned(
                            left: -35,
                            bottom: -55,
                            child: _orb(155, style.fg.withValues(alpha: 0.10))),
                        Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: style.fg.withValues(alpha: 0.15),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Icon(style.icon, size: 62, color: style.fg),
                        ),
                      ]),
              ),
            )),
            const SizedBox(height: 20),
            FadeSlideIn(
                delay: 60,
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: Text(item['name'] ?? 'Item',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.5))),
                      const SizedBox(width: 10),
                      StatusPill(label: available ? 'Available' : 'Unavailable'),
                    ])),
            const SizedBox(height: 12),
            FadeSlideIn(
                delay: 100,
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  _detailChip(style.icon, category, style.bg, style.fg),
                  _detailChip(
                      Icons.auto_awesome_outlined,
                      item['condition'] ?? 'Good',
                      const Color(0xFFEAF6F0),
                      BorrowBoxUi.primary),
                ])),
            const SizedBox(height: 20),
            FadeSlideIn(
                delay: 140,
                child: SoftPanel(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: BorrowBoxUi.mint,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(Icons.description_outlined,
                                size: 18, color: BorrowBoxUi.primary),
                          ),
                          const SizedBox(width: 10),
                          Text('About this item',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(item['description'] ?? 'No description provided.',
                          style: const TextStyle(
                              color: BorrowBoxUi.muted, height: 1.55)),
                    ]))),
            const SizedBox(height: 12),
            FadeSlideIn(
                delay: 180,
                child: SoftPanel(
                    child: Row(children: [
                  Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                          gradient: BorrowBoxUi.primaryGradient,
                          shape: BoxShape.circle),
                      child: const Icon(Icons.person_outline_rounded,
                          color: Colors.white)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(item['ownerName'] ?? 'Community member',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15)),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined,
                                size: 14, color: BorrowBoxUi.secondary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(item['community'] ?? 'Your community',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: BorrowBoxUi.muted, fontSize: 13)),
                            ),
                          ],
                        ),
                      ])),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: BorrowBoxUi.mint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.verified_rounded,
                        size: 18, color: BorrowBoxUi.primary),
                  ),
                ]))),
            if (!widget.ownerMode) ...[
              const SizedBox(height: 22),
              FadeSlideIn(
                delay: 220,
                child: GradientButton(
                  onPressed: available
                      ? () => Navigator.push(
                          context,
                          borrowBoxRoute(BorrowRequestScreen(
                              itemId: widget.itemId, item: item)))
                      : null,
                  icon: Icons.calendar_month_outlined,
                  label: available
                      ? 'Request to borrow'
                      : 'Currently unavailable',
                ),
              ),
            ],
          ]),
      ),
    );
  }

  Widget _orb(double size, Color color) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color));

  Widget _detailChip(IconData icon, Object label, Color bg, Color fg) =>
      Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration:
              BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 6),
            Text(label.toString(),
                style: TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w700, color: fg)),
          ]));
}

class _FullScreenImageViewer extends StatefulWidget {
  const _FullScreenImageViewer({
    required this.images,
    required this.initialIndex,
  });
  final List<String> images;
  final int initialIndex;

  @override
  State<_FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<_FullScreenImageViewer> {
  late final PageController _controller =
      PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  // Releases the photo viewer's page controller.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  // Builds the swipeable full-screen image gallery.
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_index + 1} / ${widget.images.length}'),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) => InteractiveViewer(
          minScale: 0.8,
          maxScale: 4.0,
          child: Center(
            child: Image.network(widget.images[i], fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
