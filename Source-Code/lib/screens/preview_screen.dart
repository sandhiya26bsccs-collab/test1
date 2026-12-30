import 'package:material_ui/material_ui.dart';

import '../models/paint_color.dart';
import '../state/home_state.dart';
import '../widgets/color_swatch.dart';
import '../widgets/room_preview.dart';

/// Interactive wall colour preview for a chosen room and lighting condition.
class PreviewScreen extends StatelessWidget {
  const PreviewScreen({
    super.key,
    required this.state,
  });

  final HomeState state;

  void _showSavedMessage(BuildContext context, PaintColor color, RoomKind room) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${color.name} saved to ${room.name}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = state.selectedColor;
    final room = state.room;
    final saved = state.colorForRoom(room.id);
    final showCompare = state.compare && saved != null && saved.hex != color.hex;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wall Preview'),
        actions: [
          IconButton(
            tooltip: state.isFavourite(color.id)
                ? 'Remove from favourites'
                : 'Add to favourites',
            onPressed: () => state.toggleFavourite(color.id),
            icon: Icon(
              state.isFavourite(color.id)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: state.isFavourite(color.id)
                  ? const Color(0xFFC97B5D)
                  : null,
            ),
          ),
        ],
      ),
      body: ListView(
        key: const Key('preview-scroll'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (showCompare)
            _CompareView(
              room: room,
              saved: saved,
              next: color,
              lighting: state.lighting,
              showTrim: state.showTrim,
            )
          else _PreviewCard(
            room: room,
            color: color,
            lighting: state.lighting,
            showTrim: state.showTrim,
          ),
          const SizedBox(height: 16),

          // Colour details
          Row(
            children: [
              ColorDot(color: color.color, size: 44, selected: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      color.name,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${color.hex}  •  ${color.finish}  •  LRV ${color.lrv}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (saved != null && saved.hex != color.hex)
                OutlinedButton.icon(
                  onPressed: state.toggleCompare,
                  icon: const Icon(Icons.compare_arrows, size: 18),
                  label: const Text('Compare'),
                ),
            ],
          ),
          if (showCompare)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Comparing your saved wall colour with the new choice.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 18),

          // Room picker
          _SectionLabel('Room'),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kRooms.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final candidate = kRooms[index];
                return ChoiceChip(
                  avatar: Icon(candidate.icon, size: 16),
                  label: Text(candidate.name),
                  selected: candidate.id == room.id,
                  showCheckmark: false,
                  onSelected: (_) => state.selectRoom(candidate),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Lighting + trim
          _SectionLabel('Lighting'),
          Row(
            children: [
              Expanded(
                child: SegmentedButton<Lighting>(
                  segments: Lighting.values
                      .map(
                        (mode) => ButtonSegment<Lighting>(
                          value: mode,
                          label: Text(mode.label),
                          icon: Icon(mode.icon, size: 16),
                        ),
                      )
                      .toList(),
                  selected: {state.lighting},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      state.setLighting(selection.first);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Wall moulding'),
            subtitle: const Text('Add decorative panel trim'),
            value: state.showTrim,
            onChanged: (_) => state.toggleTrim(),
          ),
          const SizedBox(height: 8),

          // Quick colour strip
          _SectionLabel('Try a colour'),
          SizedBox(
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.allColors.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final candidate = state.allColors[index];
                return GestureDetector(
                  onTap: () => state.selectColor(candidate),
                  child: Column(
                    children: [
                      ColorDot(
                        color: candidate.color,
                        size: 38,
                        selected: candidate.id == color.id,
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: 48,
                        child: Text(
                          candidate.name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: candidate.id == color.id
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          FilledButton.icon(
            key: const Key('save-room-color'),
            onPressed: () {
              state.assignColorToRoom(room, color);
              _showSavedMessage(context, color, room);
            },
            icon: const Icon(Icons.check),
            label: Text('Save ${color.name} to ${room.name}'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.room,
    required this.color,
    required this.lighting,
    required this.showTrim,
  });

  final RoomKind room;
  final PaintColor color;
  final Lighting lighting;
  final bool showTrim;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RoomPreview(
          room: room,
          color: color,
          lighting: lighting,
          showTrim: showTrim,
          height: 250,
        ),
        Positioned(
          top: 12,
          left: 12,
          child: _Badge(label: room.name),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: _Badge(label: lighting.label),
        ),
      ],
    );
  }
}

class _CompareView extends StatelessWidget {
  const _CompareView({
    required this.room,
    required this.saved,
    required this.next,
    required this.lighting,
    required this.showTrim,
  });

  final RoomKind room;
  final PaintColor saved;
  final PaintColor next;
  final Lighting lighting;
  final bool showTrim;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6, left: 2),
                child: Text('Saved · ${saved.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium),
              ),
              RoomPreview(
                room: room,
                color: saved,
                lighting: lighting,
                showTrim: showTrim,
                height: 210,
                compact: true,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6, left: 2),
                child: Text('New · ${next.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium),
              ),
              RoomPreview(
                room: room,
                color: next,
                lighting: lighting,
                showTrim: showTrim,
                height: 210,
                compact: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
            color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
