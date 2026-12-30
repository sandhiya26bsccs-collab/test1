import 'package:material_ui/material_ui.dart';

import '../data/paint_catalog.dart';
import '../models/paint_color.dart';
import '../state/home_state.dart';
import '../widgets/color_swatch.dart';
import '../widgets/custom_color_dialog.dart';

/// Browse the paint catalogue, filter by family and pick a colour to try.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.state,
    required this.onOpenPreview,
  });

  final HomeState state;
  final VoidCallback onOpenPreview;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _family = 'All';
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(
      () => setState(() => _query = _searchController.text.trim().toLowerCase()),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PaintColor> get _visibleColors {
    return widget.state.allColors.where((color) {
      final familyMatch = _family == 'All' || color.family == _family;
      final queryMatch = _query.isEmpty ||
          color.name.toLowerCase().contains(_query) ||
          color.hex.toLowerCase().contains(_query) ||
          color.family.toLowerCase().contains(_query);
      return familyMatch && queryMatch;
    }).toList();
  }

  Future<void> _createCustomColor() async {
    final result = await showDialog<PaintColor>(
      context: context,
      builder: (_) => const CustomColorDialog(),
    );
    if (result == null || !context.mounted) return;
    widget.state.addCustomColor(
      name: result.name,
      hex: result.hex,
      finish: result.finish,
    );
    widget.onOpenPreview();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _visibleColors;
    final families = [
      ...kColorFamilies,
      if (widget.state.customColors.isNotEmpty) 'Custom',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore colours'),
        actions: [
          IconButton(
            tooltip: 'Create custom colour',
            onPressed: _createCustomColor,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search colours or hex codes',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: theme.colorScheme.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: families.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final family = families[index];
                final selected = family == _family;
                return ChoiceChip(
                  label: Text(family),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _family = family),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: colors.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.color_lens_outlined, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          'No colours match "$_query"',
                          style: theme.textTheme.titleMedium,
                        ),
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _family = 'All');
                          },
                          child: const Text('Clear filters'),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: colors.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.82,
                    ),
                    itemBuilder: (context, index) {
                      final color = colors[index];
                      return ColorSwatchTile(
                        color: color,
                        selected: widget.state.selectedColor.id == color.id,
                        favourite: widget.state.isFavourite(color.id),
                        onTap: () {
                          widget.state.selectColor(color);
                          widget.onOpenPreview();
                        },
                        onFavourite: () =>
                            widget.state.toggleFavourite(color.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
