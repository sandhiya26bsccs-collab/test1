import 'package:material_ui/material_ui.dart';

/// A wall paint colour in the PaintPicker catalogue or created by the user.
@immutable
class PaintColor {
  const PaintColor({
    required this.id,
    required this.name,
    required this.family,
    required this.hex,
    required this.finish,
    required this.lrv,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String family;
  final String hex;
  final String finish;
  /// Light Reflectance Value (approximate percentage, 0 = black, 100 = white).
  final int lrv;
  final bool isCustom;

  Color get color => colorFromHex(hex);

  static Color colorFromHex(String value) {
    final cleaned = value.replaceAll('#', '');
    final hex = cleaned.length == 3
        ? cleaned.split('').map((c) => c + c).join()
        : cleaned.padRight(6, '0');
    return Color(int.parse('FF$hex', radix: 16));
  }

  static String toHex(Color color) =>
      '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

  bool get isLight => color.computeLuminance() > 0.42;

  PaintColor copyWith({
    String? name,
    String? hex,
    String? finish,
    int? lrv,
  }) {
    return PaintColor(
      id: id,
      name: name ?? this.name,
      family: family,
      hex: hex ?? this.hex,
      finish: finish ?? this.finish,
      lrv: lrv ?? this.lrv,
      isCustom: isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'family': family,
        'hex': hex,
        'finish': finish,
        'lrv': lrv,
        'isCustom': isCustom,
      };

  factory PaintColor.fromJson(Map<String, dynamic> json) => PaintColor(
        id: json['id'] as String,
        name: json['name'] as String,
        family: json['family'] as String,
        hex: json['hex'] as String,
        finish: json['finish'] as String? ?? 'Matte',
        lrv: json['lrv'] as int? ?? 50,
        isCustom: json['isCustom'] as bool? ?? false,
      );
}

/// The room types that can be visualised.
@immutable
class RoomKind {
  const RoomKind({
    required this.id,
    required this.name,
    required this.icon,
    required this.floorColor,
    required this.furnitureColor,
    required this.accentColor,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color floorColor;
  final Color furnitureColor;
  final Color accentColor;
}

const List<RoomKind> kRooms = [
  RoomKind(
    id: 'living',
    name: 'Living Room',
    icon: Icons.weekend_outlined,
    floorColor: Color(0xFFC9A780),
    furnitureColor: Color(0xFFE9E1D6),
    accentColor: Color(0xFFC97B5D),
  ),
  RoomKind(
    id: 'bedroom',
    name: 'Bedroom',
    icon: Icons.bed_outlined,
    floorColor: Color(0xFFB99570),
    furnitureColor: Color(0xFFF1EAE0),
    accentColor: Color(0xFF8AA79A),
  ),
  RoomKind(
    id: 'kitchen',
    name: 'Kitchen',
    icon: Icons.kitchen_outlined,
    floorColor: Color(0xFFD3C9BC),
    furnitureColor: Color(0xFFE5DED3),
    accentColor: Color(0xFF5C7485),
  ),
  RoomKind(
    id: 'office',
    name: 'Home Office',
    icon: Icons.desk_outlined,
    floorColor: Color(0xFFBC9B78),
    furnitureColor: Color(0xFF8C6D54),
    accentColor: Color(0xFFD9A441),
  ),
  RoomKind(
    id: 'kids',
    name: 'Kids Room',
    icon: Icons.child_care_outlined,
    floorColor: Color(0xFFD8B894),
    furnitureColor: Color(0xFFF4E9D8),
    accentColor: Color(0xFFE3B23C),
  ),
  RoomKind(
    id: 'hallway',
    name: 'Hallway',
    icon: Icons.sensor_door_outlined,
    floorColor: Color(0xFFC4A17C),
    furnitureColor: Color(0xFF7A6355),
    accentColor: Color(0xFF2F6A6A),
  ),
];

enum Lighting { day, evening, night }

extension LightingLabel on Lighting {
  String get label => switch (this) {
        Lighting.day => 'Daylight',
        Lighting.evening => 'Evening',
        Lighting.night => 'Night',
      };

  IconData get icon => switch (this) {
        Lighting.day => Icons.wb_sunny_outlined,
        Lighting.evening => Icons.wb_twilight_outlined,
        Lighting.night => Icons.nights_stay_outlined,
      };
}
