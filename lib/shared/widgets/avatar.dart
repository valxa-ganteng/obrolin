import 'package:material_ui/material_ui.dart';

import '../../core/extensions/string_extensions.dart';

/// Foto bulat; fallback inisial dengan warna yang tetap untuk nama yang sama.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.photoUrl, this.size = 52});

  final String name;
  final String? photoUrl;
  final double size;

  static const _palette = [
    Color(0xFF00695C),
    Color(0xFF1565C0),
    Color(0xFF6A1B9A),
    Color(0xFFAD1457),
    Color(0xFFC62828),
    Color(0xFF4E342E),
  ];

  // Tidak memakai hashCode karena tidak dijamin sama antar sesi.
  static Color colorFor(String name) =>
      _palette[name.codeUnits.fold(0, (a, b) => a + b) % _palette.length];

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    final fallback = ColoredBox(
      color: colorFor(name),
      child: Center(
        child: name.trim().isEmpty
            ? Icon(Icons.person, color: Colors.white, size: size * 0.6)
            : Text(
                name.initials,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * 0.36,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: url == null
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
