import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/paint_catalog.dart';
import '../models/paint_color.dart';

/// Holds the user's paint selection, preview settings and saved home palette.
class HomeState extends ChangeNotifier {
  static const _keyFavourites = 'paint_picker.favourites';
  static const _keyRooms = 'paint_picker.rooms';
  static const _keyCustom = 'paint_picker.custom';
  static const _keySettings = 'paint_picker.settings';

  PaintColor _selectedColor = kPaintCatalog.first;
  RoomKind _room = kRooms.first;
  Lighting _lighting = Lighting.day;
  bool _showTrim = true;
  bool _compare = false;

  List<String> _favourites = [];
  final Map<String, PaintColor> _roomColors = {};
  final List<PaintColor> _customColors = [];

  PaintColor get selectedColor => _selectedColor;
  RoomKind get room => _room;
  Lighting get lighting => _lighting;
  bool get showTrim => _showTrim;
  bool get compare => _compare;
  List<String> get favourites => List.unmodifiable(_favourites);
  Map<String, PaintColor> get roomColors => Map.unmodifiable(_roomColors);
  List<PaintColor> get customColors => List.unmodifiable(_customColors);

  List<PaintColor> get allColors => [..._customColors, ...kPaintCatalog];

  List<PaintColor> get favouriteColors => _favourites
      .map((id) => colorById(id))
      .whereType<PaintColor>()
      .toList();

  int get paintedRoomCount => _roomColors.length;

  PaintColor? colorById(String id) {
    for (final color in allColors) {
      if (color.id == id) return color;
    }
    return null;
  }

  PaintColor? colorForRoom(String roomId) => _roomColors[roomId];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    _favourites = prefs.getStringList(_keyFavourites) ?? [];

    final customJson = prefs.getStringList(_keyCustom) ?? [];
    _customColors
      ..clear()
      ..addAll(customJson
          .map((s) => _tryDecodeColor(s))
          .whereType<PaintColor>());

    final roomJson = prefs.getString(_keyRooms);
    _roomColors.clear();
    if (roomJson != null && roomJson.isNotEmpty) {
      try {
        final decoded = Map<String, dynamic>.from(
          jsonDecode(roomJson) as Map,
        );
        decoded.forEach((key, value) {
          if (value is Map<String, dynamic>) {
            _roomColors[key] = PaintColor.fromJson(value);
          }
        });
      } catch (_) {
        // Ignore malformed saved data and start with a clean home plan.
      }
    }

    final settings = prefs.getString(_keySettings);
    if (settings != null && settings.isNotEmpty) {
      try {
        final map = Map<String, dynamic>.from(
          jsonDecode(settings) as Map,
        );
        final saved = _tryDecodeColor(map['selected'] as String?);
        if (saved != null) _selectedColor = saved;
        final roomId = map['room'] as String?;
        final match = kRooms.where((r) => r.id == roomId);
        if (match.isNotEmpty) _room = match.first;
        _lighting = Lighting.values.asNameMap()[map['lighting']] ?? Lighting.day;
        _showTrim = map['showTrim'] as bool? ?? true;
      } catch (_) {
        // Ignore malformed settings.
      }
    }

    notifyListeners();
  }

  void selectColor(PaintColor color) {
    _selectedColor = color;
    notifyListeners();
    _persist();
  }

  void selectRoom(RoomKind room) {
    _room = room;
    notifyListeners();
    _persist();
  }

  void setLighting(Lighting lighting) {
    _lighting = lighting;
    notifyListeners();
    _persist();
  }

  void toggleTrim() {
    _showTrim = !_showTrim;
    notifyListeners();
    _persist();
  }

  void toggleCompare() {
    _compare = !_compare;
    notifyListeners();
  }

  void toggleFavourite(String colorId) {
    if (_favourites.contains(colorId)) {
      _favourites.remove(colorId);
    } else {
      _favourites.add(colorId);
    }
    notifyListeners();
    _persist();
  }

  bool isFavourite(String colorId) => _favourites.contains(colorId);

  void assignColorToRoom(RoomKind room, PaintColor color) {
    _roomColors[room.id] = color;
    _selectedColor = color;
    _room = room;
    notifyListeners();
    _persist();
  }

  void clearRoom(String roomId) {
    _roomColors.remove(roomId);
    notifyListeners();
    _persist();
  }

  /// Creates (or reuses) a custom colour from a hex string and selects it.
  PaintColor addCustomColor({
    required String name,
    required String hex,
    String finish = 'Matte',
  }) {
    final normalized = PaintColor.toHex(PaintColor.colorFromHex(hex));
    final existing = _customColors.where((c) => c.hex == normalized);
    if (existing.isNotEmpty) {
      selectColor(existing.first);
      return existing.first;
    }

    final luminance = PaintColor.colorFromHex(normalized).computeLuminance();
    final color = PaintColor(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'My Colour' : name.trim(),
      family: 'Custom',
      hex: normalized,
      finish: finish,
      lrv: (luminance * 100).round().clamp(1, 99),
      isCustom: true,
    );
    _customColors.insert(0, color);
    _selectedColor = color;
    notifyListeners();
    _persist();
    return color;
  }

  void deleteCustomColor(String id) {
    _customColors.removeWhere((c) => c.id == id);
    _favourites.remove(id);
    if (_selectedColor.id == id) _selectedColor = kPaintCatalog.first;
    _roomColors.removeWhere((_, value) => value.id == id);
    notifyListeners();
    _persist();
  }

  PaintColor? _tryDecodeColor(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return PaintColor.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyFavourites, _favourites);
      await prefs.setStringList(
        _keyCustom,
        _customColors.map((c) => jsonEncode(c.toJson())).toList(),
      );
      await prefs.setString(
        _keyRooms,
        jsonEncode(
          _roomColors.map((key, value) => MapEntry(key, value.toJson())),
        ),
      );
      await prefs.setString(
        _keySettings,
        jsonEncode({
          'selected': _selectedColor.toJson(),
          'room': _room.id,
          'lighting': _lighting.name,
          'showTrim': _showTrim,
        }),
      );
    } catch (_) {
      // Storage may be unavailable in some environments; keep working in memory.
    }
  }
}
