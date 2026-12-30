import 'package:material_ui/material_ui.dart';

import '../models/paint_color.dart';
import '../state/home_state.dart';
import '../widgets/color_swatch.dart';

/// Overview of the colours assigned to rooms, plus favourites and custom mixes.
class MyHomeScreen extends StatelessWidget {
  const MyHomeScreen({
    super.key,
    required this.state,
    required this.onOpenPreview,
  });

  final HomeState state;
  final VoidCallback onOpenPreview;

  void _previewColor(PaintColor color, {RoomKind? room}) {
    state.selectColor(color);
    if (room != null) state.selectRoom(room);
    onOpenPreview();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favourites = state.favouriteColors;

    return Scaffold(
      appBar: AppBar(title: const Text('My Home')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: _Stat(
                      value: '${state.paintedRoomCount}/${kRooms.length}',
                      label: 'Rooms painted',
                    ),
                  ),
                  VerticalDivider(color: theme.dividerColor, indent: 8, endIndent: 8),
                  Expanded(
                    child: _Stat(
                      value: '${favourites.length}',
                      label: 'Favourites',
                    ),
                  ),
                  VerticalDivider(color: theme.dividerColor, indent: 8, endIndent: 8),
                  Expanded(
                    child: _Stat(
                      value: '${state.customColors.length}',
                      label: 'Custom mixes',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          Text('Rooms',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < kRooms.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                  _RoomRow(
                    room: kRooms[i],
                    color: state.colorForRoom(kRooms[i].id),
                    onPreview: () {
                      final saved = state.colorForRoom(kRooms[i].id);
                      if (saved != null) {
                        _previewColor(saved, room: kRooms[i]);
                      } else {
                        state.selectRoom(kRooms[i]);
                        onOpenPreview();
                      }
                    },
                    onClear: state.colorForRoom(kRooms[i].id) == null
                        ? null
                        : () => state.clearRoom(kRooms[i].id),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),

          Text('Favourites',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (favourites.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Icon(Icons.favorite_border,
                        color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tap the heart on any colour to keep it here.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in favourites)
                InputChip(
                  avatar: ColorDot(color: color.color, size: 20),
                  label: Text(color.name),
                  onPressed: () => _previewColor(color),
                  onDeleted: () => state.toggleFavourite(color.id),
                ),
            ],
          ),

          if (state.customColors.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text('Custom mixes',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < state.customColors.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: ColorDot(
                          color: state.customColors[i].color, size: 32),
                      title: Text(state.customColors[i].name),
                      subtitle: Text(
                          '${state.customColors[i].hex} · ${state.customColors[i].finish}'),
                      onTap: () => _previewColor(state.customColors[i]),
                      trailing: IconButton(
                        tooltip: 'Delete colour',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            state.deleteCustomColor(state.customColors[i].id),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            )),
      ],
    );
  }
}

class _RoomRow extends StatelessWidget {
  const _RoomRow({
    required this.room,
    required this.color,
    required this.onPreview,
    required this.onClear,
  });

  final RoomKind room;
  final PaintColor? color;
  final VoidCallback onPreview;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paint = color;
    return ListTile(
      leading: paint == null
          ? Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: theme.dividerColor, width: 1.5),
              ),
              child: Icon(room.icon, size: 16,
                  color: theme.colorScheme.onSurfaceVariant),
            )
          : ColorDot(color: paint.color, size: 34),
      title: Text(room.name),
      subtitle: Text(
        paint == null ? 'Not painted yet' : '${paint.name} · ${paint.hex}',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Preview ${room.name}',
            onPressed: onPreview,
            icon: const Icon(Icons.visibility_outlined),
          ),
          if (onClear != null)
            IconButton(
              tooltip: 'Clear room colour',
              onPressed: onClear,
              icon: const Icon(Icons.close),
            ),
        ],
      ),
    );
  }
}
