import 'package:material_ui/material_ui.dart';

import '../models/paint_color.dart';

/// Lets the user mix a custom wall colour and give it a name.
class CustomColorDialog extends StatefulWidget {
  const CustomColorDialog({super.key});

  @override
  State<CustomColorDialog> createState() => _CustomColorDialogState();
}

class _CustomColorDialogState extends State<CustomColorDialog> {
  HSVColor _hsv = HSVColor.fromColor(const Color(0xFFB9C7B5));
  final _nameController = TextEditingController();
  final _hexController = TextEditingController(text: '#B9C7B5');
  String _finish = 'Matte';
  String? _hexError;

  @override
  void initState() {
    super.initState();
    _nameController.text = 'My Wall Colour';
    _hexController.addListener(_syncFromHex);
  }

  void _syncFromHex() {
    final text = _hexController.text.trim().replaceAll('#', '');
    final ok = RegExp(r'^([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$').hasMatch(text);
    if (ok) {
      setState(() {
        _hexError = null;
        _hsv = HSVColor.fromColor(PaintColor.colorFromHex(text));
      });
    } else {
      setState(() => _hexError = 'Enter a 3- or 6-digit hex code');
    }
  }

  void _updateHsv(HSVColor value) {
    setState(() {
      _hsv = value;
      _hexError = null;
      _hexController.text = PaintColor.toHex(value.toColor());
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hexController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _hsv.toColor();
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Create a colour'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 96,
              width: double.infinity,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black12),
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    PaintColor.toHex(color),
                    style: TextStyle(
                      color: color.computeLuminance() > 0.45
                          ? Colors.black87
                          : Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _SliderRow(
              label: 'Hue',
              value: _hsv.hue,
              max: 360,
              onChanged: (v) => _updateHsv(_hsv.withHue(v)),
            ),
            _SliderRow(
              label: 'Saturation',
              value: _hsv.saturation,
              max: 1,
              onChanged: (v) => _updateHsv(_hsv.withSaturation(v)),
            ),
            _SliderRow(
              label: 'Brightness',
              value: _hsv.value,
              max: 1,
              onChanged: (v) => _updateHsv(_hsv.withValue(v)),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('custom-color-name'),
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Colour name',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('custom-color-hex'),
              controller: _hexController,
              decoration: InputDecoration(
                labelText: 'Hex code',
                border: const OutlineInputBorder(),
                isDense: true,
                errorText: _hexError,
                prefixText: '#',
                prefixStyle: theme.textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormString(
              value: _finish,
              items: const ['Matte', 'Eggshell', 'Satin', 'Gloss'],
              onChanged: (v) => setState(() => _finish = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _hexError != null
              ? null
              : () => Navigator.pop(
                    context,
                    PaintColor(
                      id: 'preview-custom',
                      name: _nameController.text,
                      family: 'Custom',
                      hex: PaintColor.toHex(color),
                      finish: _finish,
                      lrv: (color.computeLuminance() * 100).round().clamp(1, 99),
                      isCustom: true,
                    ),
                  ),
          child: const Text('Use colour'),
        ),
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 84,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(0, max),
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

/// Small helper dropdown for paint finish selection.
class DropdownButtonFormString extends StatelessWidget {
  const DropdownButtonFormString({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isDense: true,
      decoration: const InputDecoration(
        labelText: 'Finish',
        border: OutlineInputBorder(),
      ),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
