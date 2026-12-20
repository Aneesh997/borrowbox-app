import 'package:flutter/material.dart';

/// Shared visual tokens and presentational components for BorrowBox.
/// These widgets are purely presentational and hold no business logic.
class BorrowBoxUi {
  static const ink = Color(0xFF15322A);
  static const muted = Color(0xFF5F756D);
  static const primary = Color(0xFF087F69);
  static const primaryLight = Color(0xFF1EB08E);
  static const secondary = Color(0xFFFF6B4A);
  static const tertiary = Color(0xFF6956E8);
  static const amber = Color(0xFFF59E0B);
  static const sky = Color(0xFF0EA5E9);
  static const rose = Color(0xFFEC4899);
  static const surface = Color(0xFFEAF6F2);
  static const darkSurface = Color(0xFF0F1D19);
  static const darkCard = Color(0xFF172B25);
  static const darkLine = Color(0xFF26423A);
  static const mint = Color(0xFFD9F5EA);
  static const line = Color(0xFFD7E8E2);
  static const radius = 24.0;

  /// Keeps locally coloured surfaces readable when the app uses dark mode.
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color cardColor(BuildContext context) =>
      isDark(context) ? darkCard : Colors.white;

  static Color inputFillColor(BuildContext context) =>
      isDark(context) ? darkCard : const Color(0xFFF5F9F8);

  static const heroGradient = LinearGradient(
    colors: [Color(0xFF076B59), Color(0xFF0E967B), Color(0xFF28B894)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF087F69), Color(0xFF18A988)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static CategoryVisual categoryStyle(String category) {
    final c = category.toLowerCase();
    if (c.contains('book')) {
      return const CategoryVisual(
        icon: Icons.menu_book_rounded,
        bg: Color(0xFFEDE9FE),
        fg: Color(0xFF5B46E5),
        gradient: [Color(0xFF6956E8), Color(0xFF8E7DF5)],
      );
    }
    if (c.contains('sport')) {
      return const CategoryVisual(
        icon: Icons.sports_basketball_rounded,
        bg: Color(0xFFFFEAE3),
        fg: Color(0xFFE25331),
        gradient: [Color(0xFFFF6B4A), Color(0xFFFF9472)],
      );
    }
    if (c.contains('elect')) {
      return const CategoryVisual(
        icon: Icons.devices_rounded,
        bg: Color(0xFFE0F2FE),
        fg: Color(0xFF0284C7),
        gradient: [Color(0xFF0EA5E9), Color(0xFF38BDF8)],
      );
    }
    if (c.contains('kitchen')) {
      return const CategoryVisual(
        icon: Icons.kitchen_rounded,
        bg: Color(0xFFFEF3C7),
        fg: Color(0xFFD97706),
        gradient: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
      );
    }
    if (c.contains('tool')) {
      return const CategoryVisual(
        icon: Icons.handyman_rounded,
        bg: Color(0xFFDDF6EC),
        fg: Color(0xFF087F69),
        gradient: [Color(0xFF087F69), Color(0xFF24AE8A)],
      );
    }
    if (c.contains('travel')) {
      return const CategoryVisual(
        icon: Icons.luggage_rounded,
        bg: Color(0xFFFCE7F3),
        fg: Color(0xFFDB2777),
        gradient: [Color(0xFFEC4899), Color(0xFFF472B6)],
      );
    }
    return const CategoryVisual(
      icon: Icons.category_rounded,
      bg: Color(0xFFE0F7F4),
      fg: Color(0xFF0D9488),
      gradient: [Color(0xFF14B8A6), Color(0xFF4FD1C5)],
    );
  }
}

class CategoryVisual {
  const CategoryVisual({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.gradient,
  });
  final IconData icon;
  final Color bg;
  final Color fg;
  final List<Color> gradient;
}

/// Smooth fade + subtle upward slide route transition used across screens.
Route<T> borrowBoxRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position:
                Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
                    .animate(curved),
            child: child,
          ),
        );
      },
    );

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 58, this.showName = false});
  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * .32),
              gradient: const LinearGradient(
                colors: [Color(0xFF087F69), Color(0xFF25B893)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x38087F69),
                    blurRadius: 16,
                    offset: Offset(0, 7)),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: -size * 0.15,
                  right: -size * 0.15,
                  child: Container(
                    width: size * 0.55,
                    height: size * 0.55,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                ),
                Icon(Icons.all_inbox_rounded,
                    color: Colors.white, size: size * .48),
              ],
            ),
          ),
          if (showName) ...[
            const SizedBox(width: 10),
            const Text('BorrowBox',
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.5)),
          ],
        ],
      );
}

class SoftPanel extends StatelessWidget {
  const SoftPanel({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.borderColor,
    this.gradient,
  });
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: gradient == null
            ? (color ?? (isDark ? BorrowBoxUi.darkCard : Colors.white))
            : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(BorrowBoxUi.radius),
        border: Border.all(
            color: borderColor ??
                (isDark ? BorrowBoxUi.darkLine : BorrowBoxUi.line)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0D143C31), blurRadius: 20, offset: Offset(0, 7)),
        ],
      ),
      child: child,
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final status = label.toLowerCase();
    final (Color bg, Color fg) =
        status == 'available' || status == 'approved' || status == 'active'
            ? (const Color(0xFFD8F5E8), const Color(0xFF0E744B))
            : status == 'pending'
                ? (const Color(0xFFFEF0D4), const Color(0xFFB45309))
                : status == 'returned'
                    ? (const Color(0xFFE0F2FE), const Color(0xFF0369A1))
                    : status == 'overdue' ||
                            status == 'rejected' ||
                            status == 'unavailable'
                        ? (const Color(0xFFFFE2E0), const Color(0xFFC83A32))
                        : (const Color(0xFFEAEFF2), const Color(0xFF4E605B));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  color: fg, fontSize: 11, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// Subtle tactile scale animation for cards and interactive surfaces.
class ScaleTap extends StatefulWidget {
  const ScaleTap({
    super.key,
    required this.child,
    this.onTap,
    this.scaleDown = 0.96,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  @override
  State<ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<ScaleTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap?.call();
        },
        child: AnimatedScale(
          scale: _pressed ? widget.scaleDown : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      );
}

class FadeSlideIn extends StatelessWidget {
  // Creates an entrance animation around the supplied child widget.
  const FadeSlideIn({super.key, required this.child, this.delay = 0});

  // The widget that will fade and slide into view.
  final Widget child;

  // Extra milliseconds added to the animation duration.
  final int delay;

  // Builds the fade-and-slide animation.
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        // Animate a numeric value from invisible (0) to fully visible (1).
        tween: Tween(begin: 0, end: 1),
        // Make the animation slightly longer when a delay is supplied.
        duration: Duration(milliseconds: 380 + delay),
        // Starts and finishes smoothly instead of moving at a constant speed.
        curve: Curves.easeOutCubic,
        // Rebuild the child as the animation value changes.
        builder: (_, value, child) => Opacity(
          // Uses the animated value to fade the child in.
          opacity: value,
          // Moves the child upward from 16 pixels below its final position.
          child: Transform.translate(
              offset: Offset(0, 16 * (1 - value)), child: child),
        ),
        // Supplies the widget being animated.
        child: child,
      );
}

/// Full-screen colorful gradient + soft ambient orbs backdrop.
class ColorfulBackdrop extends StatelessWidget {
  // Creates a decorative background around the supplied page content.
  const ColorfulBackdrop({super.key, required this.child});

  // The page or widget displayed above the background.
  final Widget child;

  // Builds the gradient and decorative circles behind the child.
  @override
  Widget build(BuildContext context) {
    // Checks whether the app is currently using its dark color theme.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // A container paints the background gradient and holds the layers.
    return Container(
      // Sets the background's visual decoration.
      decoration: BoxDecoration(
        // Uses darker or lighter gradient colors based on the selected theme.
        gradient: LinearGradient(
          colors: isDark
              ? const [
                  Color(0xFF0C1E19),
                  Color(0xFF121A2B),
                  Color(0xFF1F1619),
                ]
              : const [
                  Color(0xFFCFF3E6),
                  Color(0xFFE3EAFF),
                  Color(0xFFFFE6D6),
                ],
          // Starts the gradient in the top-left corner.
          begin: Alignment.topLeft,
          // Ends the gradient in the bottom-right corner.
          end: Alignment.bottomRight,
          // Controls where the gradient colors transition.
          stops: const [0.0, 0.52, 1.0],
        ),
      ),
      // Stack layers the decorative orbs and page content.
      child: Stack(
        // Fills all available space with the layered background.
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -70,
            right: -60,
            child: IgnorePointer(
              child: _BackdropOrb(
                  size: 220,
                  color: isDark
                      ? const Color(0x331EB08E)
                      : const Color(0x4D1EB08E)),
            ),
          ),
          Positioned(
            top: 210,
            left: -80,
            child: IgnorePointer(
              child: _BackdropOrb(
                  size: 200,
                  color: isDark
                      ? const Color(0x28FF6B4A)
                      : const Color(0x45FF6B4A)),
            ),
          ),
          Positioned(
            bottom: -70,
            right: -40,
            child: IgnorePointer(
              child: _BackdropOrb(
                  size: 210,
                  color: isDark
                      ? const Color(0x2A6956E8)
                      : const Color(0x406956E8)),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _BackdropOrb extends StatelessWidget {
  const _BackdropOrb({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// Compact, colorful filter chip that opens a clean selection menu.
class FilterMenuChip extends StatelessWidget {
  const FilterMenuChip({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.icon = Icons.tune_rounded,
    this.accentColor = BorrowBoxUi.primary,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final safeValue = options.contains(value) ? value : options.first;
    final lower = safeValue.toLowerCase();
    final isDefault = lower.startsWith('all ') ||
        lower.startsWith('any ') ||
        safeValue == 'Recently added';

    return PopupMenuButton<String>(
      tooltip: 'Filter by $label',
      elevation: 8,
      offset: const Offset(0, 44),
      color: BorrowBoxUi.cardColor(context),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: BorrowBoxUi.line),
      ),
      onSelected: onChanged,
      itemBuilder: (_) => options
          .map(
            (option) => PopupMenuItem<String>(
              value: option,
              height: 44,
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: option == safeValue
                          ? accentColor.withValues(alpha: 0.14)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      option == safeValue
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 18,
                      color: option == safeValue
                          ? accentColor
                          : const Color(0xFF9FB0A9),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      option,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: option == safeValue
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: option == safeValue
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(11, 8, 9, 8),
        decoration: BoxDecoration(
          color: isDefault
              ? BorrowBoxUi.cardColor(context)
              : accentColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDefault
                ? BorrowBoxUi.line
                : accentColor.withValues(alpha: 0.45),
            width: isDefault ? 1 : 1.3,
          ),
          boxShadow: isDefault
              ? const [
                  BoxShadow(
                    color: Color(0x07143C31),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 15, color: isDefault ? BorrowBoxUi.muted : accentColor),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 136),
              child: Text(
                isDefault ? label : safeValue,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDefault
                      ? Theme.of(context).colorScheme.onSurface
                      : accentColor,
                ),
              ),
            ),
            const SizedBox(width: 3),
            Icon(Icons.keyboard_arrow_down_rounded,
                size: 18, color: isDefault ? BorrowBoxUi.muted : accentColor),
          ],
        ),
      ),
    );
  }
}

/// Vibrant gradient primary button with smooth loading and press feedback.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.busy = false,
    this.gradient = BorrowBoxUi.primaryGradient,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;
  final bool busy;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return ScaleTap(
      onTap: enabled ? onPressed : null,
      scaleDown: 0.97,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.6,
        duration: const Duration(milliseconds: 180),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: enabled
                ? const [
                    BoxShadow(
                      color: Color(0x33087F69),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Session-wide favorites store for quick bookmarking without extra setup.
class FavoritesStore {
  FavoritesStore._();
  static final ValueNotifier<Set<String>> ids = ValueNotifier<Set<String>>({});
  static final ValueNotifier<List<String>> recentSearches =
      ValueNotifier<List<String>>([]);

  static bool isFavorite(String id) => ids.value.contains(id);

  static void toggle(String id) {
    final next = Set<String>.from(ids.value);
    if (!next.add(id)) {
      next.remove(id);
    }
    ids.value = next;
  }

  static void addSearch(String query) {
    final q = query.trim();
    if (q.length < 2) {
      return;
    }
    final next = [q, ...recentSearches.value.where((e) => e != q)];
    recentSearches.value = next.take(5).toList();
  }
}

/// Animated skeleton shimmer placeholder list for loading states.
class ShimmerItemList extends StatefulWidget {
  const ShimmerItemList({super.key, this.count = 4});
  final int count;

  @override
  State<ShimmerItemList> createState() => _ShimmerItemListState();
}

class _ShimmerItemListState extends State<ShimmerItemList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF1F352E) : const Color(0xFFE7F0EC);
    final highlight =
        isDark ? const Color(0xFF2B4940) : const Color(0xFFF5FAF8);
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => Column(
        children: List.generate(widget.count, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SoftPanel(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  _shimmerBox(76, 76, 18, base, highlight),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _shimmerBox(double.infinity, 16, 8, base, highlight),
                        const SizedBox(height: 8),
                        _shimmerBox(120, 12, 6, base, highlight),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _shimmerBox(64, 22, 99, base, highlight),
                            const SizedBox(width: 8),
                            _shimmerBox(72, 22, 99, base, highlight),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _shimmerBox(
      double width, double height, double radius, Color base, Color highlight) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          colors: [base, highlight, base],
          stops: const [0.1, 0.5, 0.9],
          begin: Alignment(-1.5 + 3.0 * _controller.value, 0),
          end: Alignment(-0.5 + 3.0 * _controller.value, 0),
        ),
      ),
    );
  }
}

/// Visual 4-step borrowing progress timeline.
class BorrowTimeline extends StatelessWidget {
  const BorrowTimeline({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    if (s == 'rejected' || s == 'cancelled') {
      return const SizedBox.shrink();
    }
    final step = s == 'returned'
        ? 4
        : s == 'active' || s == 'overdue'
            ? 3
            : s == 'approved'
                ? 2
                : 1;
    const labels = ['Requested', 'Approved', 'Handed Over', 'Returned'];
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 2),
      child: Row(
        children: List.generate(labels.length * 2 - 1, (i) {
          if (i.isOdd) {
            final lineDone = (i ~/ 2) + 1 < step;
            return Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: lineDone
                      ? BorrowBoxUi.primary
                      : BorrowBoxUi.line.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            );
          }
          final idx = i ~/ 2;
          final done = idx + 1 <= step;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: done ? BorrowBoxUi.primary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: done ? BorrowBoxUi.primary : const Color(0xFFAEC2BA),
                    width: 2,
                  ),
                ),
                child: done
                    ? const Icon(Icons.check_rounded,
                        size: 12, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 4),
              Text(
                labels[idx],
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: done ? FontWeight.w800 : FontWeight.w600,
                  color: done ? BorrowBoxUi.primary : BorrowBoxUi.muted,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
