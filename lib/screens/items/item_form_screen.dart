import 'package:flutter/material.dart';
import '../../services/borrowbox_service.dart';
import '../../ui/borrowbox_ui.dart';

class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.itemId, this.initial});
  final String? itemId;
  final Map<String, dynamic>? initial;
  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?['name'] ?? '');
  late final _description =
      TextEditingController(text: widget.initial?['description'] ?? '');
  late final _community =
      TextEditingController(text: widget.initial?['community'] ?? '');
  final _categories = const [
    'Books and Stationery',
    'Sports Equipment',
    'Electronics',
    'Kitchen Equipment',
    'Tools and Accessories',
    'Travel Accessories',
    'Other'
  ];
  final _conditions = const ['New', 'Like New', 'Good', 'Fair'];
  late String _category = widget.initial?['category'] ?? _categories.first;
  late String _condition = widget.initial?['condition'] ?? 'Good';
  late bool _available = widget.initial?['available'] ?? true;
  bool _busy = false;

  @override
  // Releases the listing form's text controllers.
  void dispose() {
    _name.dispose();
    _description.dispose();
    _community.dispose();
    super.dispose();
  }

  // Validates and saves the item listing through BorrowBoxService.
  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await BorrowBoxService.instance.saveItem(
          id: widget.itemId,
          name: _name.text,
          category: _category,
          description: _description.text,
          condition: _condition,
          community: _community.text,
          available: _available);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  // Builds the form used to create or edit an item listing.
  Widget build(BuildContext context) {
    final style = BorrowBoxUi.categoryStyle(_category);
    final inputFill = BorrowBoxUi.inputFillColor(context);
    final isDark = BorrowBoxUi.isDark(context);
    return ColorfulBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
            title:
                Text(widget.itemId == null ? 'List an item' : 'Edit listing')),
        body: Form(
            key: _key,
            child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
                children: [
                  FadeSlideIn(
                      child: SoftPanel(
                    gradient: BorrowBoxUi.heroGradient,
                    borderColor: Colors.transparent,
                    child: Row(children: [
                      Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(16)),
                          child:
                              Icon(style.icon, color: Colors.white, size: 26)),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(
                                widget.itemId == null
                                    ? 'Share something useful'
                                    : 'Keep your listing up to date',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 3),
                            const Text(
                                'A clear listing helps neighbours borrow with confidence.',
                                style: TextStyle(
                                    fontSize: 12.5, color: Color(0xFFE0FBF1))),
                          ])),
                    ]),
                  )),
                  const SizedBox(height: 18),
                  FadeSlideIn(
                    delay: 60,
                    child: SoftPanel(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Listing details',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          const Text(
                              'Add accurate info so neighbours know what to expect.',
                              style: TextStyle(
                                  color: BorrowBoxUi.muted, fontSize: 13)),
                          const SizedBox(height: 18),
                          TextFormField(
                              controller: _name,
                              decoration: InputDecoration(
                                  fillColor: inputFill,
                                  labelText: 'Item name',
                                  prefixIcon: Icon(Icons.inventory_2_outlined,
                                      color: BorrowBoxUi.primary)),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Enter an item name'
                                  : null),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                              initialValue: _category,
                              decoration: InputDecoration(
                                  fillColor: inputFill,
                                  labelText: 'Category',
                                  prefixIcon:
                                      Icon(style.icon, color: style.fg)),
                              items: _categories
                                  .map((e) => DropdownMenuItem(
                                      value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (v) => setState(() => _category = v!)),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                              initialValue: _condition,
                              decoration: InputDecoration(
                                  fillColor: inputFill,
                                  labelText: 'Condition',
                                  prefixIcon: Icon(Icons.auto_awesome_outlined,
                                      color: BorrowBoxUi.amber)),
                              items: _conditions
                                  .map((e) => DropdownMenuItem(
                                      value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _condition = v!)),
                          const SizedBox(height: 14),
                          TextFormField(
                              controller: _description,
                              maxLines: 4,
                              decoration: InputDecoration(
                                  fillColor: inputFill,
                                  labelText: 'Description',
                                  alignLabelWithHint: true),
                              validator: (v) => v == null || v.trim().length < 5
                                  ? 'Add a short description'
                                  : null),
                          const SizedBox(height: 14),
                          TextFormField(
                              controller: _community,
                              decoration: InputDecoration(
                                  fillColor: inputFill,
                                  labelText: 'Community or location',
                                  prefixIcon: Icon(Icons.location_on_outlined,
                                      color: BorrowBoxUi.secondary)),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Enter your community or location'
                                  : null),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    decoration: BoxDecoration(
                      color: _available
                          ? (isDark
                              ? BorrowBoxUi.darkCard
                              : const Color(0xFFEAF7F1))
                          : BorrowBoxUi.cardColor(context),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                          color: _available
                              ? const Color(0xFFA9DFCA)
                              : BorrowBoxUi.line),
                    ),
                    child: SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        secondary: Icon(Icons.event_available_outlined,
                            color: _available
                                ? BorrowBoxUi.primary
                                : BorrowBoxUi.muted),
                        title: const Text('Available to borrow',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(
                            _available
                                ? 'Neighbours can send a request.'
                                : 'Hidden from available listings.',
                            style: const TextStyle(
                                fontSize: 12, color: BorrowBoxUi.muted)),
                        value: _available,
                        onChanged: (v) => setState(() => _available = v)),
                  ),
                  const SizedBox(height: 22),
                  GradientButton(
                    onPressed: _save,
                    busy: _busy,
                    icon: Icons.save_outlined,
                    label: _busy ? 'Saving…' : 'Save listing',
                  ),
                ])),
      ),
    );
  }
}
